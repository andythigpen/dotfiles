#!/usr/bin/env bash

TOP=$(dirname "$(readlink -f "$0")")
DOTFILES_ROOT=$(readlink -f "$TOP/..")
source "$DOTFILES_ROOT/common.sh"

if ! type msb &>/dev/null; then
    printf 'msb is required. Install it using the instructions at https://docs.microsandbox.dev/cli/overview.\n' >&2
fi

if [[ ! -e /dev/kvm ]]; then
    printf 'Warning: KVM is required, but /dev/kvm does not exist.\n' >&2
fi

if confirm "Do you want to enter an API key for the sandbox? " "n"; then
    env_var=""
    while [[ -z "$env_var" ]]; do
        ask "Environment variable name (e.g. OPENCODE_API_KEY): " env_var
    done

    domains=""
    while [[ -z "$domains" ]]; do
        ask "Domain(s), comma separated (e.g. example.com,*.example.com): " domains
    done

    value=""
    while [[ -z "$value" ]]; do
        ask "API key value: " value
    done

    domain_list=""
    IFS=',' read -ra domain_parts <<<"$domains"
    for domain in "${domain_parts[@]}"; do
        domain=$(echo "$domain" | xargs) # trim whitespace
        [[ -z "$domain" ]] && continue
        if [[ "$domain" == *"*"* ]]; then
            domain_list+="      - \"$domain\""$'\n'
        else
            domain_list+="      - $domain"$'\n'
        fi
    done

    mkdir -p "$TOP/sandbox/overrides"
    cat <<EOF >"$TOP/sandbox/overrides/50-secrets.yaml"
secrets:
  $env_var:
    allow:
$domain_list    value: "$value"
    substitution:
      headers: true
    require_tls_identity: true
EOF
    success "Wrote $TOP/sandbox/overrides/50-secrets.yaml"
fi
