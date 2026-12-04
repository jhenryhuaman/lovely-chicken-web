# Despliegue Escenario 5 — Nube (Vercel + Render + Supabase)

Arquitectura distribuida en tres servicios cloud independientes (rama `cloud`):

1. **Base de datos (Supabase PostgreSQL 17 · `us-east-1`)**
   - Proyecto: `lovely-chicken` (`lrfezezrhyifsfkzlmnj`)
   - Host Session Pooler (IPv4): `aws-2-us-east-1.pooler.supabase.com:5432`
   - Esquema inicializado con `product`, `dining_table`, `orders`, `order_detail`, `payment`, índices en llaves foráneas y RLS activo.

2. **Backend (Render · Docker Web Service · Apache Tomcat 11 + JDK 25)**
   - Directorio raíz (`Root Directory`): `backend`
   - Empaqueta `ROOT.war` mediante compilación multi-stage Maven y enlaza dinámicamente al puerto `${PORT:-8080}` inyectado por Render.
   - Credenciales externalizadas en variables de entorno (`SPRING_DATASOURCE_*`, `JWT_SECRET`, `CORS_ALLOWED_ORIGINS`).

3. **Frontend (Vercel · Angular 22 Producción)**
   - Directorio raíz (`Root Directory`): `frontend`
   - `vercel.json` inyecta `API_URL` en `environment.prod.ts` durante el build (`scripts/set-env.mjs`) y configura rewrites SPA (`/(.*) -> /index.html`) devolviendo `HTTP 200 OK` al recargar cualquier ruta interna.
