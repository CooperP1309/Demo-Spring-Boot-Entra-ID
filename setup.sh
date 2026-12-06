#!/usr/bin/env bash
# Writes src/main/resources/application.yaml with your Entra ID app registration values.
set -euo pipefail

cd "$(dirname "$0")"
CONFIG="src/main/resources/application.yaml"

# prompt <label> [-s]   (-s hides the input)
prompt() {
    local label="$1" silent="${2:-}" value=""
    while [ -z "$value" ]; do
        if [ "$silent" = "-s" ]; then
            read -r -s -p "$label: " value
            echo >&2
        else
            read -r -p "$label: " value
        fi
        value="$(printf '%s' "$value" | tr -d '[:space:]')"
    done
    printf '%s' "$value"
}

echo "Entra ID setup"
echo "--------------"
CLIENT_ID="$(prompt "Application (client) ID")"
CLIENT_SECRET="$(prompt "Client secret value (input hidden)" -s)"
ISSUER="$(prompt "Issuer URI (or just the Directory/tenant ID)")"

# A bare tenant GUID is expanded to the v2.0 issuer URI.
if [[ "$ISSUER" =~ ^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$ ]]; then
    ISSUER="https://login.microsoftonline.com/$ISSUER/v2.0"
fi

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
EOF

echo
echo "Wrote $CONFIG"
echo "  client-id:  $CLIENT_ID"
echo "  client-secret: (hidden)"
echo "  issuer-uri: $ISSUER"
