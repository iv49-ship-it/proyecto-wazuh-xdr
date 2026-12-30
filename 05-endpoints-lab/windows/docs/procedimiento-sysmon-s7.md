# Instalar y configurar Sysmon en Windows (S7)

> **Estado:** Borrador en local / pendiente de volcado a `Wiki › Procedimientos`.

- **Destino:** Endpoint Windows (`<IP_WINDOWS_ENDPOINT>`)
- **Versión instalada:** Sysmon v15.31 (`sysmon64` / `SysmonDrv` activos)
- **Configuración de referencia:** SwiftOnSecurity `sysmonconfig-export.xml` (esquema `4.50`, SHA-256 `055FEBC600E6D7448CDF3812307275912927A62B1F94D0D933B64B294BC87162`)
- **Estado actual:** Sysmon instalado y operativo; pendiente enrolar agente Wazuh 5.0.0 y agregar los 4 canales en `ossec.conf` al recuperar acceso al laboratorio.

## Comandos aplicados

```powershell
Invoke-WebRequest -Uri "[https://raw.githubusercontent.com/SwiftOnSecurity/sysmon-config/master/sysmonconfig-export.xml](https://raw.githubusercontent.com/SwiftOnSecurity/sysmon-config/master/sysmonconfig-export.xml)" -OutFile "C:\Users\cdc\Downloads\Sysmon\sysmonconfig-export.xml"
.\Sysmon64.exe -accepteula -i .\sysmonconfig-export.xml
