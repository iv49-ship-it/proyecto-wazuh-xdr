<#
.SYNOPSIS
    Instala, reconfigura, reinstala o remueve el agente Wazuh en Windows sin IPs fijas ni secretos.
.EXAMPLE
    .\Setup-WazuhAgent-Windows.ps1 -Action Install -ManagerIp "<IP_WAZUH_MANAGER>" -InstallerPath "C:\Ruta\wazuh-agent.msi"
.EXAMPLE
    .\Setup-WazuhAgent-Windows.ps1 -Action Status
#>
[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateSet("Install", "Reinstall", "Remove", "Status")]
    [string]$Action = "Install",

    [Parameter(Mandatory = $false)]
    [string]$ManagerIp = "",

    [Parameter(Mandatory = $false)]
    [string]$InstallerPath = ""
)

$ErrorActionPreference = "Stop"
$OssecDir = "C:\Program Files (x86)\ossec-agent"
$OssecConf = Join-Path -Path $OssecDir -ChildPath "ossec.conf"

function Update-ManagerAddress {
    param ([string]$TargetIp)
    if ([string]::IsNullOrWhiteSpace($TargetIp)) {
        throw "Debes indicar -ManagerIp con la dirección IP del Wazuh Manager."
    }
    if (-not (Test-Path -Path $OssecConf)) {
        throw "No se encontró ossec.conf en: $OssecConf"
    }

    # Se guarda copia de respaldo antes de modificar ossec.conf para facilitar reversión rápida.
    Copy-Item -Path $OssecConf -Destination "$OssecConf.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')" -Force
    [xml]$xml = Get-Content -Path $OssecConf
    $addressNodes = $xml.SelectNodes("//ossec_config/client/server/address")
    foreach ($node in $addressNodes) {
        $node.InnerText = $TargetIp
    }
    $xml.Save($OssecConf)
}

function Install-WazuhMsi {
    param (
        [string]$MsiPath,
        [string]$TargetIp
    )
    # El parámetro MSI es opcional para permitir reconfigurar un agente ya instalado sin repetir el instalador.
    if (-not [string]::IsNullOrWhiteSpace($MsiPath)) {
        if (-not (Test-Path -Path $MsiPath)) {
            throw "No se encontró el instalador MSI en: $MsiPath"
        }
        $args = @("/i", "`"$MsiPath`"", "/q")
        if (-not [string]::IsNullOrWhiteSpace($TargetIp)) {
            $args += "WAZUH_MANAGER=`"$TargetIp`""
        }
        Start-Process -FilePath "msiexec.exe" -ArgumentList $args -Wait -NoNewWindow
    }
}

function Remove-WazuhAgent {
    # Se detiene WazuhSvc primero para liberar archivos bloqueados antes de desinstalar o reinstalar.
    if (Get-Service -Name "WazuhSvc" -ErrorAction SilentlyContinue) {
        Stop-Service -Name "WazuhSvc" -Force -ErrorAction SilentlyContinue
    }
    if (-not [string]::IsNullOrWhiteSpace($InstallerPath) -and (Test-Path -Path $InstallerPath)) {
        Start-Process -FilePath "msiexec.exe" -ArgumentList @("/x", "`"$InstallerPath`"", "/q") -Wait -NoNewWindow
    }
}

switch ($Action) {
    "Install" {
        Install-WazuhMsi -MsiPath $InstallerPath -TargetIp $ManagerIp
        if (-not [string]::IsNullOrWhiteSpace($ManagerIp)) {
            Update-ManagerAddress -TargetIp $ManagerIp
        }
        # Se reinicia WazuhSvc para aplicar la configuración y verificar reconexión persistente.
        Restart-Service -Name "WazuhSvc"
        Get-Service -Name "WazuhSvc" | Select-Object Name, Status, StartType
    }
    "Reinstall" {
        Remove-WazuhAgent
        Install-WazuhMsi -MsiPath $InstallerPath -TargetIp $ManagerIp
        if (-not [string]::IsNullOrWhiteSpace($ManagerIp)) {
            Update-ManagerAddress -TargetIp $ManagerIp
        }
        Restart-Service -Name "WazuhSvc"
        Get-Service -Name "WazuhSvc" | Select-Object Name, Status, StartType
    }
    "Remove" {
        Remove-WazuhAgent
        Write-Output "Proceso de detención/remoción de WazuhSvc ejecutado."
    }
    "Status" {
        if (Get-Service -Name "WazuhSvc" -ErrorAction SilentlyContinue) {
            Get-Service -Name "WazuhSvc" | Select-Object Name, Status, StartType
        } else {
            Write-Output "El servicio WazuhSvc no está instalado o no se encuentra registrado."
        }
    }
}
