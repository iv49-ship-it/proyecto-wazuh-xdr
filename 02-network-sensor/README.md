# 02-network-sensor · Suricata e Ingesta hacia Wazuh (S4 / CU-30)

Configuración de referencia saneada para operar **Suricata v8.0.3** como sensor de red (NIDS) en laboratorio y enviar eventos desde `/var/log/suricata/eve.json` hacia **Wazuh** para el caso de uso **CU-30**.

## Parámetros de ejemplo
Ajustar cada marcador al entorno de laboratorio y a la red activa antes de aplicar la configuración (sin incluir secretos ni credenciales reales):
- `<LAB_INTERFACE>`: interfaz de red monitoreada (ejemplo de referencia: `enp0s3`).
- `<LAB_HOME_NET>`: subred o CIDR del segmento de prueba (ejemplo: `172.20.20.0/24`).
- `<SCAN_TARGET>`: host o IP de prueba controlada dentro del laboratorio (ejemplo: `172.20.20.12`).

## Ajustes clave aplicados
1. **Ruleset y validación:** reglas actualizadas con `suricata-update` y validadas con `suricata -T -c /etc/suricata/suricata.yaml` antes de reiniciar el servicio.
2. **Timeout de `systemd`:** al cargar un ruleset amplio, el inicio puede superar el *timeout* por defecto; se documenta `TimeoutStartSec=300` en un *drop-in* de `suricata.service` seguido de `systemctl daemon-reload`.
3. **Ingesta en Wazuh:** lectura de `/var/log/suricata/eve.json` mediante `<localfile>` con `<log_format>json</log_format>`, apoyándose en el decodificador JSON y reglas del grupo `ids,suricata,`.

## Verificación rápida
- Comprobar escritura de alertas en `/var/log/suricata/eve.json`.
- Verificar que `wazuh-logcollector` está leyendo `/var/log/suricata/eve.json`.
- Consultar en Wazuh Dashboard (`Discover` / `Threat Hunting`) filtrando por `rule.groups: "suricata"`.
