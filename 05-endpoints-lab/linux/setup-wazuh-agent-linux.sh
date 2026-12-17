#!/usr/bin/env bash
set -euo pipefail

# Uso:
#   WAZUH_MANAGER_IP="<IP_WAZUH_MANAGER>" sudo ./setup-wazuh-agent-linux.sh
# o bien:
#   sudo ./setup-wazuh-agent-linux.sh <IP_WAZUH_MANAGER>

WAZUH_MANAGER_IP="${1:-${WAZUH_MANAGER_IP:-}}"
WAZUH_AGENT_VERSION="${WAZUH_AGENT_VERSION:-4.14.11}"
OSSEC_CONF="/var/ossec/etc/ossec.conf"

if [[ -z "${WAZUH_MANAGER_IP}" ]]; then
  echo "Error: debes proporcionar <IP_WAZUH_MANAGER> por argumento o variable WAZUH_MANAGER_IP." >&2
  exit 1
fi

# Instalar dependencias básicas y repositorio oficial de Wazuh
apt-get update
apt-get install -y curl gnupg apt-transport-https

curl -s https://packages.wazuh.com/key/GPG-KEY-WAZUH | gpg --dearmor -o /usr/share/keyrings/wazuh-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/wazuh-keyring.gpg] https://packages.wazuh.com/4.x/apt/ stable main" \
  > /etc/apt/sources.list.d/wazuh.list

apt-get update
WAZUH_MANAGER="${WAZUH_MANAGER_IP}" apt-get install -y "wazuh-agent=${WAZUH_AGENT_VERSION}-*"

# Asegurar que <address> apunte a la variable configurada sin dejar IPs fijas en el script
if [[ -f "${OSSEC_CONF}" ]]; then
  cp "${OSSEC_CONF}" "${OSSEC_CONF}.bak.$(date +%F-%H%M%S)"
  python3 - "${OSSEC_CONF}" "${WAZUH_MANAGER_IP}" <<'PY'
import sys, xml.etree.ElementTree as ET

path, ip = sys.argv[1], sys.argv[2]
tree = ET.parse(path)
root = tree.getroot()
updated = False
for addr in root.findall(".//client/server/address"):
    addr.text = ip
    updated = True
if updated:
    tree.write(path, encoding="utf-8", xml_declaration=True)
PY
fi

systemctl daemon-reload
systemctl enable wazuh-agent
systemctl restart wazuh-agent
systemctl status wazuh-agent --no-pager
