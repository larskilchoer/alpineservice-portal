FROM ghcr.io/nginx/nginx-unprivileged:1.30.4-alpine

LABEL org.opencontainers.image.title="AlpineService Portal"
LABEL org.opencontainers.image.version="1.0.0"

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY html/ /usr/share/nginx/html/

EXPOSE 8080
