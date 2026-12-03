#!/usr/bin/env bash
set -euo pipefail

/opt/mssql/bin/sqlservr &
SQL_PID=$!

trap 'kill -TERM "$SQL_PID" 2>/dev/null || true; wait "$SQL_PID" 2>/dev/null || true' TERM INT

if [ -x /opt/mssql-tools18/bin/sqlcmd ]; then
  SQLCMD="/opt/mssql-tools18/bin/sqlcmd"
  SQLCMD_FLAGS="-C"
elif [ -x /opt/mssql-tools/bin/sqlcmd ]; then
  SQLCMD="/opt/mssql-tools/bin/sqlcmd"
  SQLCMD_FLAGS=""
else
  echo "ERROR: sqlcmd no encontrado en el contenedor." >&2
  kill -TERM "$SQL_PID" || true
  exit 1
fi

echo "Esperando a que SQL Server acepte conexiones..."
READY=0
for i in $(seq 1 60); do
  if "$SQLCMD" -S localhost -U sa -P "$MSSQL_SA_PASSWORD" $SQLCMD_FLAGS -Q "SELECT 1" >/dev/null 2>&1; then
    READY=1
    break
  fi
  sleep 2
done

if [ "$READY" -ne 1 ]; then
  echo "ERROR: SQL Server no respondió a tiempo." >&2
  kill -TERM "$SQL_PID" || true
  exit 1
fi

if [ -f /docker-entrypoint-initdb.d/schema.sql ]; then
  echo "Ejecutando script de inicialización schema.sql..."
  "$SQLCMD" -S localhost -U sa -P "$MSSQL_SA_PASSWORD" $SQLCMD_FLAGS -i /docker-entrypoint-initdb.d/schema.sql
  echo "Inicialización de base de datos completada."
fi

wait "$SQL_PID"
