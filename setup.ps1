# Writes src/main/resources/application.yaml with your Entra ID app registration values.
$ErrorActionPreference = 'Stop'

Set-Location $PSScriptRoot
$Config = 'src/main/resources/application.yaml'
$GuidRe = '^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$'

function Read-Required([string]$Label, [string]$Default = '') {
    do {
        $prompt = if ($Default) { "$Label [$Default]" } else { $Label }
        $value = (Read-Host $prompt).Trim()
        if (-not $value) { $value = $Default }
    } while (-not $value)
    return $value
}

function Read-Secret([string]$Label) {
    do {
        $secure = Read-Host $Label -AsSecureString
        $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
        try { $value = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr).Trim() }
        finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
    } while (-not $value)
    return $value
}

Write-Host 'Entra ID setup'
Write-Host '--------------'
$ClientId     = Read-Required 'Application (client) ID'
$ClientSecret = Read-Secret 'Client secret value (input hidden)'

do {
    $TenantId = Read-Required 'Directory (tenant) ID'
    $valid = $TenantId -match $GuidRe
    if (-not $valid) { Write-Host 'Tenant ID must be a GUID.' }
} while (-not $valid)

$Issuer           = Read-Required 'Issuer URI' "https://login.microsoftonline.com/$TenantId/v2.0"
$AuthorizationUri = "https://$TenantId.ciamlogin.com/$TenantId/oauth2/v2.0/authorize"
$TokenUri         = "https://$TenantId.ciamlogin.com/$TenantId/oauth2/v2.0/token"

# Single-quote the secret for YAML (escape ' as '').
$ClientSecretYaml = "'" + $ClientSecret.Replace("'", "''") + "'"

$yaml = @"
spring:
  application:
    name: demo
  security:
    oauth2:
      client:
        registration:
          entra:
            client-id: $ClientId
            client-secret: $ClientSecretYaml
            scope: openid, profile
        provider:
          entra:
            issuer-uri: $Issuer
            authorization-uri: $AuthorizationUri
            token-uri: $TokenUri
"@

# Write UTF-8 without BOM and LF line endings so Spring and git are both happy.
$fullPath = Join-Path $PSScriptRoot $Config
[System.IO.File]::WriteAllText($fullPath, ($yaml -replace "`r`n", "`n") + "`n", (New-Object System.Text.UTF8Encoding $false))

Write-Host ''
Write-Host "Wrote $Config"
Write-Host "  client-id:         $ClientId"
Write-Host '  client-secret:     (hidden)'
Write-Host "  issuer-uri:        $Issuer"
Write-Host "  authorization-uri: $AuthorizationUri"
Write-Host "  token-uri:         $TokenUri"
