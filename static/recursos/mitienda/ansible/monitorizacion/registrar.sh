#!/bin/bash
# Guarda cada aviso de Alertmanager para el informe de operación.
echo "$(date -Is) $1" >> /var/log/mitienda/alertas.log
