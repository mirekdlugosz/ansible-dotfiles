oc_login() {
    if [[ $# -ne 2 || -z $1 || -z $2 ]]; then
        printf 'Usage: oc_login <context_name> <token>\n' >&2
        return 2
    fi

    local target=$1 token=$2 contexts current exists=0
    contexts=$(oc config get-contexts -o name) || return
    if [[ $'\n'${contexts}$'\n' == *$'\n'"${target}"$'\n'* ]]; then
        exists=1
        oc config use-context "${target}" || return
    fi

    oc login --token="${token}" || return
    current=$(oc config current-context) || return
    if [[ ${current} == "${target}" ]]; then
        return 0
    fi

    if (( exists )); then
        oc config delete-context "${target}" || return
    fi
    oc config rename-context "${current}" "${target}"
}

_oc_login_complete() {
    COMPREPLY=()
    (( COMP_CWORD == 1 )) || return 0
    local context
    while IFS= read -r context; do
        [[ ${context} == "${COMP_WORDS[COMP_CWORD]}"* ]] && COMPREPLY+=("${context}")
    done < <(oc config get-contexts -o name 2>/dev/null || true)
    return 0
}
complete -F _oc_login_complete oc_login
