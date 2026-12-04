#!/usr/bin/env bash
# =============================================================
# ASGBD · Tema 4 · Copia lógica nocturna de EduGest con Data Pump
# Se ejecuta DENTRO del servidor (contenedor) como usuario oracle.
# Programación con cron (crontab -e del usuario oracle):
#   30 2 * * * /opt/oracle/scripts/copia_edugest.sh >> /opt/oracle/scripts/copia.log 2>&1
# La contraseña NO está en el script: se lee de ~/.edugest_backup (chmod 600),
# que contiene una línea:  CLAVE='...'
# Reutiliza la copia con expdp del tema 6 de GBD.
# =============================================================
set -euo pipefail

SERVICIO="//localhost:1521/FREEPDB1"
USUARIO="dba_edugest"
DIRECTORIO="DATA_PUMP_DIR"          # objeto DIRECTORY de la PDB
RETENCION_DIAS=7
FECHA=$(date +%F_%H%M)

# shellcheck source=/dev/null
source "$HOME/.edugest_backup"
export ORACLE_HOME=${ORACLE_HOME:-/opt/oracle/product/26ai/dbhomeFree}
export PATH="$ORACLE_HOME/bin:$PATH"

echo "[$(date '+%F %T')] Inicio de la copia de EDUGEST"

# 1. Exportar el esquema (si expdp falla, set -e detiene el script)
expdp "${USUARIO}/${CLAVE}@${SERVICIO}" \
      schemas=EDUGEST directory="$DIRECTORIO" \
      dumpfile="edugest_${FECHA}.dmp" logfile="edugest_${FECHA}.log" \
      compression=METADATA_ONLY reuse_dumpfiles=NO

# 2. Localizar la carpeta física del directorio y comprobar el registro
RUTA=$(sqlplus -s "${USUARIO}/${CLAVE}@${SERVICIO}" <<SQL
SET HEADING OFF FEEDBACK OFF PAGESIZE 0
SELECT directory_path FROM all_directories WHERE directory_name = '${DIRECTORIO}';
SQL
)
RUTA=$(echo "$RUTA" | xargs)
if grep -q "successfully completed" "$RUTA/edugest_${FECHA}.log"; then
    echo "[$(date '+%F %T')] Copia correcta: $RUTA/edugest_${FECHA}.dmp"
else
    echo "[$(date '+%F %T')] ERROR: revisa $RUTA/edugest_${FECHA}.log" >&2
    exit 1
fi

# 3. Rotación: borrar copias de más de RETENCION_DIAS días
find "$RUTA" -name 'edugest_*.dmp' -mtime +"$RETENCION_DIAS" -print -delete
find "$RUTA" -name 'edugest_*.log' -mtime +"$RETENCION_DIAS" -delete

echo "[$(date '+%F %T')] Fin"
