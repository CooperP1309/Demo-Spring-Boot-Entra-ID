# Writes src/main/resources/application.yaml with your Entra ID app registration values.
$ErrorActionPreference = 'Stop'

Set-Location $PSScriptRoot
$Config = 'src/main/resources/application.yaml'

function Read-Required([string]$Label) {
    do { $value = (Read-Host $Label).Trim() } while (-not $value)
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
$ClientId = Read-Required 'Application (client) ID'
$ClientSecret = Read-Secret 'Client secret value (input hidden)'
$Issuer   = Read-Required 'Issuer URI (or just the Directory/tenant ID)'

# A bare tenant GUID is expanded to the v2.0 issuer URI.
if ($Issuer -match '^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$') {
    $Issuer = "https://login.microsoftonline.com/$Issuer/v2.0"
}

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
"@

# Write UTF-8 without BOM and LF line endings so Spring and git are both happy.
$fullPath = Join-Path $PSScriptRoot $Config
[System.IO.File]::WriteAllText($fullPath, ($yaml -replace "`r`n", "`n") + "`n", (New-Object System.Text.UTF8Encoding $false))

Write-Host ''
Write-Host "Wrote $Config"
Write-Host "  client-id:  $ClientId"
Write-Host '  client-secret: (hidden)'
Write-Host "  issuer-uri: $Issuer"
