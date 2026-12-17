#!/usr/bin/env bash
set -euo pipefail

# Uso:
#   WAZUH_MANAGER_IP="<IP_WAZUH_MANAGER>" sudo ./setup-wazuh-agent-linux.sh [install|reinstall|remove|status]
# o bien:
#   sudo ./setup-wazuh-agent-linux.sh <action> <IP_WAZUH_MANAGER>

ACTION="${1:-install}"
if [[ "${ACTION}" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
  WAZUH_MANAGER_IP="${ACTION}"
  ACTION="install"
else
  WAZUH_MANAGER_IP="${2:-${WAZUH_MANAGER_IP:-}}"
fi

WAZUH_AGENT_VERSION="${WAZUH_AGENT_VERSION:-4.14.11}"
OSSEC_CONF="/var/ossec/etc/ossec.conf"

print_usage() {
  cat <<'EOF'
Uso:
  WAZUH_MANAGER_IP="<IP_WAZUH_MANAGER>" sudo ./setup-wazuh-agent-linux.sh [install|reinstall|remove|status]

Acciones:
  install    Instala wazuh-agent, configura <address> con WAZUH_MANAGER_IP e inicia el servicio.
  reinstall  Limpia instalación previa de wazuh-agent y ejecuta una instalación nueva.
  remove     Detiene el servicio y purga wazuh-agent del sistema.
  status     Muestra el estado de systemd y fragmentos de configuración/logs sin exponer secretos.
EOF
}

configure_manager_ip() {
  # Se exige la IP por variable o argumento para no dejar IPs fijas del laboratorio en el repo.
  if [[ -z "${WAZUH_MANAGER_IP}" ]]; then
    echo "Error: debes indicar WAZUH_MANAGER_IP o pasar <IP_WAZUH_MANAGER>." >&2
    exit 1
  fi

  # Se respalda ossec.conf antes de editar para poder revertir si un cambio rompe la conexión.
  if [[ -f "${OSSEC_CONF}" ]]; then
    cp "${OSSEC_CONF}" "${OSSEC_CONF}.bak.$(date +%F-%H%M%S)"
    python3 - "${OSSEC_CONF}" "${WAZUH_MANAGER_IP}" <<'PY'
import sys
import xml.etree.ElementTree as ET

conf_path, manager_ip = sys.argv[1], sys.argv[2]
tree = ET.parse(conf_path)
root = tree.getroot()
updated = False
for addr in root.findall(".//client/server/address"):
    addr.text = manager_ip
    updated = True
if updated:
    tree.write(conf_path, encoding="utf-8", xml_declaration=True)
PY
  fi
}

install_agent() {
  if [[ -z "${WAZUH_MANAGER_IP}" ]]; then
    echo "Error: debes indicar WAZUH_MANAGER_IP o pasar <IP_WAZUH_MANAGER>." >&2
    exit 1
  fi

  # Se usa el repositorio oficial de Wazuh para fijar la versión del agente y evitar derivas entre VMs.
  apt-get update
  apt-get install -y curl gnupg apt-transport-https

  curl -fsSL https://packages.wazuh.com/key/GPG-KEY-WAZUH | gpg --dearmor -o /usr/share/keyrings/wazuh-keyring.gpg
  echo "deb [signed-by=/usr/share/keyrings/wazuh-keyring.gpg] https://packages.wazuh.com/4.x/apt/ stable main" \
    > /etc/apt/sources.list.d/wazuh.list

  apt-get update
  WAZUH_MANAGER="${WAZUH_MANAGER_IP}" apt-get install -y "wazuh-agent=${WAZUH_AGENT_VERSION}-*"

  configure_manager_ip

  # Se reinicia el servicio tras ajustar el destino para que el agente tome la IP configurada.
  systemctl daemon-reload
  systemctl enable wazuh-agent
  systemctl restart wazuh-agent
  systemctl status wazuh-agent --no-pager
}

remove_agent() {
  # Se purga el paquete en bajas/reinstalaciones para dejar el endpoint limpio antes de probar de nuevo.
  systemctl stop wazuh-agent 2>/dev/null || true
  apt-get purge -y wazuh-agent || true
  apt-get autoremove -y || true
}

case "${ACTION}" in
  install)
    install_agent
    ;;
  reinstall)
    remove_agent
    install_agent
    ;;
  remove)
    remove_agent
    ;;
  status)
    systemctl status wazuh-agent --no-pager || true
    ;;
  -h|--help|help)
    print_usage
    ;;
  *)
    print_usage
    exit 1
    ;;
esac
