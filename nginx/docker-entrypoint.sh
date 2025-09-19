#!/bin/sh
set -e

# Debug: mostra variáveis de ambiente
echo "NGINX_ROOT=$NGINX_ROOT"
echo "PHP_FPM_HOST=$PHP_FPM_HOST"

# Gera o default.conf a partir do template
envsubst '${NGINX_ROOT} ${PHP_FPM_HOST}' \
  < /etc/nginx/templates/site.conf.template \
  > /etc/nginx/conf.d/default.conf

echo "=== Arquivo final de nginx ==="
cat /etc/nginx/conf.d/default.conf
echo "================================"

# Executa nginx
exec nginx -g 'daemon off;'
