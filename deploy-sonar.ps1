param(
    [Parameter(Mandatory = $true)]
    [string]$AccessToken
)

$ErrorActionPreference = "Stop"
$env:SUPABASE_ACCESS_TOKEN = $AccessToken

.\supabase.exe functions deploy sonar-dispatch --no-verify-jwt
.\supabase.exe functions deploy sonar-cancel --no-verify-jwt
