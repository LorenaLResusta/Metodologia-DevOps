#!/bin/bash
# Lanzado por webhook cuando Alertmanager avisa de «ApiCaida». Solo actúa si la alerta está activa.
set -euo pipefail
[ "${ESTADO:-}" = "firing" ] || exit 0
case "${ENTORNO:-}" in
  revision)   SERVIDOR=rev ;;
  produccion) SERVIDOR=prod ;;
  *) echo "Entorno desconocido: ${ENTORNO:-}" >&2; exit 1 ;;
esac
cd /opt/mitienda/ansible
ansible-playbook reparar.yml -e "servidor=$SERVIDOR" -e "entorno=$ENTORNO" >> /var/log/mitienda/acciones.log 2>&1
