#!/usr/bin/env bash
# instala wazuh todo en uno y ollama con los dos modelos que comparo. lo lanza
# user_data en el primer arranque. toda la salida va a un log que solo lee root
# para que la contrasena de wazuh no aparezca en la consola de la instancia
set -euo pipefail

readonly WAZUH_VERSION="4.14"
readonly MODELS=("tinyllama" "llama3.2:3b")
readonly WORKDIR="/root/tfc"
readonly LOG="/var/log/tfc-install.log"
readonly DONE="${WORKDIR}/.instalado"

export HOME="/root"
export DEBIAN_FRONTEND="noninteractive"

install -d -m 700 "${WORKDIR}"
[[ -f "${LOG}" ]] || install -m 600 /dev/null "${LOG}"
exec >>"${LOG}" 2>&1
trap 'echo "fallo en la linea ${LINENO}"' ERR

if [[ -f "${DONE}" ]]; then
  echo "ya estaba instalado"
  exit 0
fi

apt_get() {
  apt-get -o DPkg::Lock::Timeout=600 "$@"
}

# el sg solo deja salir por 443, asi que paso los repos de ubuntu a https
sed -i 's|http://|https://|g' /etc/apt/sources.list.d/ubuntu.sources
apt_get update
apt_get install -y curl zstd

cd "${WORKDIR}"

curl -fsSo wazuh-install.sh "https://packages.wazuh.com/${WAZUH_VERSION}/wazuh-install.sh"
bash wazuh-install.sh -a
# el log del instalador de wazuh tambien lleva la contrasena
chmod 600 /var/log/wazuh-install.log

# recomendacion de wazuh: quitar su repo para que un apt upgrade no lo actualice
sed -i 's/^deb /#deb /' /etc/apt/sources.list.d/wazuh.list
apt_get update

curl -fsSLo ollama-install.sh https://ollama.com/install.sh
sh ollama-install.sh
# durante el arranque systemd esta en starting y el instalador no activa el servicio
systemctl daemon-reload
systemctl enable --now ollama

# ollama escucha solo en 127.0.0.1:11434, los datos no salen de la maquina
for _ in $(seq 1 30); do
  curl -fsS http://127.0.0.1:11434/api/version >/dev/null 2>&1 && break
  sleep 2
done
curl -fsS http://127.0.0.1:11434/api/version >/dev/null

for model in "${MODELS[@]}"; do
  ollama pull "${model}"
done

touch "${DONE}"
echo "instalacion terminada"
