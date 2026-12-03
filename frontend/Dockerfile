# Etapa 1: Compilación de producción Angular 22
FROM node:24-alpine AS builder
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .

ARG API_URL=http://192.168.100.50:9494/api
RUN printf "export const environment = {\n  production: true,\n  apiUrl: '%s',\n};\n" "$API_URL" > src/environments/environment.prod.ts

RUN npm run build

# Etapa 2: Servidor web Apache HTTP Server con soporte SPA
FROM httpd:2.4-alpine

COPY --from=builder /app/dist/lovely-chicken-frontend/browser/ /usr/local/apache2/htdocs/
COPY apache/lovely-spa.conf /usr/local/apache2/conf/extra/lovely-spa.conf
RUN echo "Include conf/extra/lovely-spa.conf" >> /usr/local/apache2/conf/httpd.conf

EXPOSE 80
