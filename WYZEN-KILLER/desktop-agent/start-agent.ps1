# WYZEN CYBER OPS loopback launcher for Windows PowerShell.
$ErrorActionPreference = "Stop"
$Agent = Join-Path $PSScriptRoot "wyzen_cyber_agent.py"
if (-not $env:WYZEN_CYBER_TOKEN -or $env:WYZEN_CYBER_TOKEN.Length -lt 32) {
    throw "Set WYZEN_CYBER_TOKEN to a unique random secret of at least 32 characters."
}
$Cert = if ($env:WYZEN_CYBER_CERT) { $env:WYZEN_CYBER_CERT } else { Join-Path $PSScriptRoot "agent-cert.pem" }
$Key = if ($env:WYZEN_CYBER_KEY) { $env:WYZEN_CYBER_KEY } else { Join-Path $PSScriptRoot "agent-key.pem" }
$Root = if ($env:WYZEN_CYBER_ALLOWED_ROOT) { $env:WYZEN_CYBER_ALLOWED_ROOT } else { Join-Path $HOME "WyzenCyberEvidence" }
$Bind = if ($env:WYZEN_CYBER_BIND) { $env:WYZEN_CYBER_BIND } else { "127.0.0.1" }
$BindArgs = @()
if ($Bind -ne "127.0.0.1" -and $Bind -ne "::1") {
    if ($env:WYZEN_CYBER_ACKNOWLEDGE_LAN -ne "1") { throw "Non-loopback bind requires WYZEN_CYBER_ACKNOWLEDGE_LAN=1 and a trusted private/VPN interface." }
    $BindArgs = @("--acknowledge-lan")
}
New-Item -ItemType Directory -Force -Path $Root | Out-Null
if (-not (Test-Path $Cert) -or -not (Test-Path $Key)) { throw "TLS certificate/key not found. Set WYZEN_CYBER_CERT and WYZEN_CYBER_KEY." }
python $Agent serve --bind $Bind --port $(if ($env:WYZEN_CYBER_PORT) { $env:WYZEN_CYBER_PORT } else { "8765" }) --cert $Cert --key $Key --allowed-root $Root @BindArgs
