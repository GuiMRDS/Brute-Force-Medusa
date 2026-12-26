#!/usr/bin/env bash
#
# setup_ufw.sh
# -----------------------------------------------------------------------------
# Exemplo de hardening de firewall com UFW para reduzir a superfície de ataque
# de força bruta contra SSH, FTP e HTTP.
#
# ⚠️  Revise cada regra antes de aplicar. Executar remotamente pode te
#     desconectar do servidor se a porta de administração não for liberada.
# -----------------------------------------------------------------------------
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
    echo "[!] Execute como root (sudo)."
    exit 1
fi

# Rede de administração confiável (ajuste para a sua).
ADMIN_NET="${1:-192.168.56.0/24}"

echo "[*] Política padrão: negar entrada, permitir saída."
ufw default deny incoming
ufw default allow outgoing

# --- SSH: restringe o acesso à rede de administração + rate limiting --------
# "limit" bloqueia IPs com 6+ conexões em 30s — defesa nativa contra brute force.
echo "[*] Liberando SSH apenas para ${ADMIN_NET} com rate limiting."
ufw allow from "${ADMIN_NET}" to any port 22 proto tcp
ufw limit 22/tcp comment 'SSH rate limit'

# --- HTTP/HTTPS: expostos, mas atrás de rate limiting na aplicação ----------
echo "[*] Liberando HTTP/HTTPS."
ufw allow 80/tcp  comment 'HTTP'
ufw allow 443/tcp comment 'HTTPS'

# --- FTP: idealmente desabilitado em favor de SFTP; se necessário, restrito -
echo "[*] Liberando FTP apenas para ${ADMIN_NET} (prefira SFTP)."
ufw allow from "${ADMIN_NET}" to any port 21 proto tcp

echo "[*] Habilitando UFW..."
ufw --force enable

echo
echo "[*] Regras ativas:"
ufw status verbose
