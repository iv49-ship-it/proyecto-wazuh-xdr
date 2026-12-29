## Avance S6 (Oleada 1 — Windows) — 2026-12-28
- **Agente:** `DESKTOP-E5UB0T1` sobre red Host-only (`192.168.56.x/24`), servicio `WazuhSvc` en estado `Running` (PID `2880`).
- **Módulos verificados:** `rootcheck` finalizado, `syscollector` finalizado, `FIM` escaneo inicial completado (`6009`) y monitoreo en tiempo real iniciado (`6012`).
- **Paso 7 (Medición base):** `wazuh-agent` (PID `2880`) en `217,41 s` de CPU acumulada y `33.202.176` bytes (~31,7 MB) de `WorkingSet64`.
- **Hallazgo SCA (pendiente S6/S7):** la política `cis_win10_enterprise.yml` finalizó en `250` s, pero falla el checksum de integración con el manager en 3 reintentos consecutivos (`23:14:00`, `23:17:16` y `23:19:42`, último backoff de `290` s).
- **Próximo paso (mañana):** validar estado `Active` en el dashboard de `wazub-lab`, revisar sincronización SCA, ejecutar prueba FIM controlada + reversión (Paso 8) y cerrar definitivamente S6.
