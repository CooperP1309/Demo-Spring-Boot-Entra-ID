#!/usr/bin/env bash
# Writes src/main/resources/application.yaml with your Entra ID app registration values.
set -euo pipefail

cd "$(dirname "$0")"
CONFIG="src/main/resources/application.yaml"
GUID_RE='^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$'

# prompt <label> [-s] [default]   (-s hides the input; default is used on empty input)
prompt() {
    local label="$1" silent="${2:-}" default="${3:-}" value=""
    while [ -z "$value" ]; do
        if [ "$silent" = "-s" ]; then
            read -r -s -p "$label: " value
            echo >&2
        elif [ -n "$default" ]; then
            read -r -p "$label [$default]: " value
        else
            read -r -p "$label: " value
        fi
        value="$(printf '%s' "$value" | tr -d '[:space:]')"
        [ -z "$value" ] && value="$default"
    done
    printf '%s' "$value"
}

echo "Entra ID setup"
echo "--------------"
CLIENT_ID="$(prompt "Application (client) ID")"
CLIENT_SECRET="$(prompt "Client secret value (input hidden)" -s)"

TENANT_ID=""
until [[ "$TENANT_ID" =~ $GUID_RE ]]; do
    [ -n "$TENANT_ID" ] && echo "Tenant ID must be a GUID." >&2
    TENANT_ID="$(prompt "Directory (tenant) ID")"
done

ISSUER="$(prompt "Issuer URI" "" "https://login.microsoftonline.com/$TENANT_ID/v2.0")"
AUTHORIZATION_URI="https://$TENANT_ID.ciamlogin.com/$TENANT_ID/oauth2/v2.0/authorize"
TOKEN_URI="https://$TENANT_ID.ciamlogin.com/$TENANT_ID/oauth2/v2.0/token"

# Single-quote the secret for YAML (escape ' as '').
q="'"
CLIENT_SECRET_YAML="$q${CLIENT_SECRET//$q/$q$q}$q"

cat > "$CONFIG" <<EOF
spring:
  application:
    name: demo
  security:
    oauth2:
      client:
        registration:
          entra:
            client-id: $CLIENT_ID
            client-secret: $CLIENT_SECRET_YAML
            scope: openid, profile
        provider:
          entra:
            issuer-uri: $ISSUER
            authorization-uri: $AUTHORIZATION_URI
            token-uri: $TOKEN_URI
EOF

echo
echo "Wrote $CONFIG"
echo "  client-id:         $CLIENT_ID"
echo "  client-secret:     (hidden)"
echo "  issuer-uri:        $ISSUER"
echo "  authorization-uri: $AUTHORIZATION_URI"
echo "  token-uri:         $TOKEN_URI"
