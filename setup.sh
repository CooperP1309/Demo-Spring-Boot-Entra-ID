#!/usr/bin/env bash
# Writes src/main/resources/application.yaml with your Entra ID app registration values.
set -euo pipefail

cd "$(dirname "$0")"
CONFIG="src/main/resources/application.yaml"

prompt() {
    local label="$1" value=""
    while [ -z "$value" ]; do
        read -r -p "$label: " value
        value="$(printf '%s' "$value" | tr -d '[:space:]')"
    done
    printf '%s' "$value"
}

echo "Entra ID setup"
echo "--------------"
CLIENT_ID="$(prompt "Application (client) ID")"
ISSUER="$(prompt "Issuer URI (or just the Directory/tenant ID)")"

# A bare tenant GUID is expanded to the v2.0 issuer URI.
if [[ "$ISSUER" =~ ^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$ ]]; then
    ISSUER="https://login.microsoftonline.com/$ISSUER/v2.0"
fi

if [ -f "$CONFIG" ]; then
    cp "$CONFIG" "$CONFIG.bak"
    echo "Backed up existing config to $CONFIG.bak"
fi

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
            client-secret: \${ENTRA_CLIENT_SECRET}
            scope: openid, profile
        provider:
          entra:
            issuer-uri: $ISSUER
EOF

echo
echo "Wrote $CONFIG"
echo "  client-id:  $CLIENT_ID"
echo "  issuer-uri: $ISSUER"
echo
echo "Set the client secret before running the app:"
echo "  export ENTRA_CLIENT_SECRET='<your-secret>'"
