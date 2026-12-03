# Despliegue Escenario 2 — Tres Máquinas Virtuales Independientes (VirtualBox + PostgreSQL)

Configuración utilizada para el despliegue distribuido en 3 máquinas virtuales independientes sobre la red Host-Only de VirtualBox (`192.168.56.0/24`):

| Máquina Virtual | IP Fija | Recursos | Servicio y Puerto | Firewall (`ufw`) |
| :--- | :--- | :--- | :--- | :--- |
| `VM-Frontend` | `192.168.56.10` | 512 MB / 1 vCPU | Apache HTTP Server (`:80`) | `22/tcp`, `80/tcp` |
| `VM-Backend` | `192.168.56.12` | 1024 MB / 2 vCPU | Apache Tomcat 11 + JRE 25 (`:9494`) | `22/tcp`, `9494/tcp` |
| `VM-BD` | `192.168.56.11` | 512 MB / 1 vCPU | PostgreSQL 16 (`:5432`) | `22/tcp`, `5432/tcp` desde `192.168.56.12` |

## 1. Base de Datos (`VM-BD` — `192.168.56.11`)
- Motor: PostgreSQL 16 (`lovelychickendb`).
- Script de inicialización: [`docs/db/schema-postgres.sql`](../db/schema-postgres.sql).
- `pg_hba.conf`: habilitado `scram-sha-256` únicamente para `192.168.56.12/32` (y anfitrión `192.168.56.1/32`).

## 2. Backend (`VM-Backend` — `192.168.56.12`)
- Artefacto: `ROOT.war` compilado con `<packaging>war</packaging>` y driver `org.postgresql:postgresql`.
- Variables de entorno externas en `/opt/tomcat11/bin/setenv.sh`:

```bash
#!/usr/bin/env bash
export JAVA_HOME=/opt/java25
export JRE_HOME=/opt/java25
export SPRING_DATASOURCE_URL="jdbc:postgresql://192.168.56.11:5432/lovelychickendb"
export SPRING_DATASOURCE_USERNAME="lovelyuser"
export SPRING_DATASOURCE_PASSWORD="<PASSWORD_BD>"
export SPRING_DATASOURCE_DRIVER_CLASS_NAME="org.postgresql.Driver"
export SPRING_JPA_HIBERNATE_DDL_AUTO="update"
export SPRING_JPA_SHOW_SQL="false"
export JWT_SECRET="<CLAVE_BASE64_HMAC_SHA256>"
export JWT_EXPIRATION="86400000"
export CORS_ALLOWED_ORIGINS="http://192.168.56.10"
```

- Servicio `systemd` (`/etc/systemd/system/tomcat11.service`) para arranque automático al encender la VM.

## 3. Frontend (`VM-Frontend` — `192.168.56.10`)
- Compilación Angular 22 con `frontend/src/environments/environment.prod.ts` apuntando a `http://192.168.56.12:9494/api`.
- VirtualHost de Apache HTTP Server (`/etc/apache2/sites-available/000-default.conf`) con `FallbackResource /index.html` para rutas SPA.
