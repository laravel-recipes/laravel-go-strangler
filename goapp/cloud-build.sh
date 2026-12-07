#!/usr/bin/env bash
# Laravel Cloud's build command. Cloud's Go image has no PHP and ships only
# this directory to the instances, so this builds ./app with PHP linked in
# (build.sh), installs the PHP app's Composer dependencies with that PHP's CLI,
# and copies the PHP app next to the binary as .classic, where it looks.
set -euo pipefail
cd "$(dirname "$0")"

./build.sh

[ -f .php/composer.phar ] || curl -fsSL -o .php/composer.phar https://getcomposer.org/download/latest-stable/composer.phar
(cd ../app && ../goapp/.php/bin/php ../goapp/.php/composer.phar install \
	--no-dev --optimize-autoloader --no-interaction --prefer-dist --no-progress)

rm -rf .classic && cp -a ../app .classic && rm -rf .classic/node_modules .classic/.git

# PHP is inside ./app now; the libraries and headers would only weigh down the deploy.
rm -rf .php/lib .php/include
