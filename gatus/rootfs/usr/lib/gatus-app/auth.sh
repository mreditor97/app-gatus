#!/usr/bin/env bash
# shellcheck shell=bash
# ==============================================================================
# Home Assistant App: Gatus
# Checks the login options for the status page on its own port. Sourced by the
# nginx and oauth2-proxy services, after bashio
# ==============================================================================

# Prints the login method: none, basic or oidc
gatus_app::auth.method() {
    bashio::config 'auth.method' 'none'
}

# Prints what is wrong with the login options, or nothing when they are fine
gatus_app::auth.problem() {
    local external_url
    case "$(gatus_app::auth.method)" in
        none)
            ;;
        basic)
            if ! bashio::config.has_value 'auth.username'; then
                echo "auth.method is basic, but auth.username is empty"
            elif ! bashio::config.has_value 'auth.password'; then
                echo "auth.method is basic, but auth.password is empty"
            elif [[ "$(bashio::config 'auth.username')" == *:* ]]; then
                echo "auth.username can't contain a colon"
            fi
            ;;
        oidc)
            for option in issuer_url client_id client_secret external_url; do
                if ! bashio::config.has_value "auth.${option}"; then
                    echo "auth.method is oidc, but auth.${option} is empty"
                    return
                fi
            done
            external_url="$(bashio::config 'auth.external_url')"
            if [[ ! "${external_url}" =~ ^https?://[^/?#]+/?$ ]]; then
                echo "auth.external_url must be the scheme and host only, like https://status.example.com"
            fi
            ;;
        *)
            echo "auth.method $(gatus_app::auth.method) is not one of none, basic or oidc"
            ;;
    esac
}

# Prints the external URL without a trailing slash
gatus_app::auth.external_url() {
    local external_url
    external_url="$(bashio::config 'auth.external_url')"
    echo "${external_url%/}"
}
