## Cierre S6 (Oleada 1) — 2026-12-24
- **Agente:** `001` (`endopint-linux-s5`, Ubuntu 26.04.1 LTS, Wazuh v4.14.11) activo sobre `192.168.56.x/24` (`enp0s8`), sin ruta `default` por NAT.
- **Base CU-01 (FIM):** Cerrado — evento `550` (`syscheck_integrity_changed`) en modo `realtime` sobre `/var/www/html/test_s6.php`.
- **Base CU-02 (Web logs):** Cerrado con observación — sin alerta en `alerts.json` para `GET /test_s6.php` (`200`) en esta pasada.
- **Paso 7 (Medición FIM):** Cerrado — `wazuh-syscheckd` (PID `10093`) en `2.6%` CPU / `0.4%` MEM, `94.94%–92.35%` idle (2 CPU).
- **Paso 8 (Reversión):** Cerrado — `test_s6.php` eliminado, solo `root:0`, sin `NOPASSWD`, NAT deshabilitado.
- **Casos pendientes (S7/S8):** `CU-04, CU-05, CU-07, CU-19, CU-20, CU-32` reprogramados.
- **Hallazgos técnicos:** fallback automático a `realtime` por `auditd` inactivo; ventana NAT previa revertida; SCA evaluando `cis_ubuntu22-04.yml` sobre Ubuntu 26.04.1 LTS.
- **Wiki:** Sincronización pendiente por falta de VPN.
