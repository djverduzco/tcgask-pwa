FROM nginx:1.27-alpine

# LISTEN: dirección:puerto donde escucha nginx. API_UPSTREAM: gateway de TCGask.
ENV LISTEN=80 \
    API_UPSTREAM=http://127.0.0.1:8240

COPY nginx/default.conf.template /etc/nginx/templates/default.conf.template
COPY public /usr/share/nginx/html

HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD wget -q -O /dev/null "http://$(echo ${LISTEN} | sed 's/^[0-9]*$/127.0.0.1:&/')/manifest.json" || exit 1
