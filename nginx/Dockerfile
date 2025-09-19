FROM nginx:1.25-alpine

# Atualiza todos os pacotes do Alpine
RUN apk update && apk upgrade --no-cache && apk add --no-cache gettext

# Copia template e entrypoint
COPY site.conf.template /etc/nginx/templates/site.conf.template
COPY docker-entrypoint.sh /docker-entrypoint.sh
RUN chmod +x /docker-entrypoint.sh

ENTRYPOINT ["/docker-entrypoint.sh"]
