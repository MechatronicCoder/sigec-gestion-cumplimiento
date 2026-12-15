#!/bin/bash
# Arranca PHP-FPM y Nginx. Si uno de los dos se cae, el contenedor termina
# para que la plataforma lo reinicie.
set -e

php artisan optimize

php-fpm -F &
nginx -e /dev/stderr -g 'daemon off;' &
trap 'kill $(jobs -p)' TERM INT

wait -n
