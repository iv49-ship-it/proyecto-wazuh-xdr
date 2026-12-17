<#
.SYNOPSIS
    Instala o reconfigura el agente Wazuh en Windows sin IPs fijas ni secretos.
.EXAMPLE
    .\Setup-WazuhAgent-Windows.ps1 -ManagerIp "<IP_WAZUH_MANAGER>" -InstallerPath "C:\Ruta\wazuh-agent.msi"
#>
[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [string]$ManagerIp,

    [Parameter(Mandatory = $false)]
    [string]$InstallerPath = ""
)

$ErrorActionPreference = "Stop"
$OssecConf = "C:\Program Files (x86)\ossec-agent\ossec.conf"

if (-not [string]::IsNullOrWhiteSpace($InstallerPath)) {
    if (-not (Test-Path -Path $InstallerPath)) {
        throw "No se encontró el instalador en: $InstallerPath"
    }
    msiexec.exe /i "$InstallerPath" /q WAZUH_MANAGER="$ManagerIp" | Out-Null
}

if (Test-Path -Path $OssecConf) {
    Copy-Item -Path $OssecConf -Destination "$OssecConf.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')" -Force
    [xml]$xml = Get-Content -Path $OssecConf
    $addressNodes = $xml.SelectNodes("//ossec_config/client/server/address")
    foreach ($node in $addressNodes) {
        $node.InnerText = $ManagerIp
    }
    $xml.Save($OssecConf)
}

Restart-Service -Name "WazuhSvc"
Get-Service -Name "WazuhSvc" | Select-Object Name, Status, StartType
