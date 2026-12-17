# Stage 1: test environment (docker build --target test .)
# The build stops on a syntax error, a failed test or line coverage below 70%.
FROM php:8.2-cli AS test
RUN apt-get update && apt-get install -y --no-install-recommends unzip \
  && rm -rf /var/lib/apt/lists/* \
  && pecl install pcov && docker-php-ext-enable pcov
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install --no-interaction --no-progress --prefer-dist --no-autoloader
COPY . .
RUN composer dump-autoload --no-interaction \
  && find src public includes config tests -name '*.php' -print0 | xargs -0 -n1 php -l \
  && mkdir -p build \
  && php -d pcov.directory=. vendor/bin/phpunit --coverage-clover build/clover.xml --log-junit build/junit.xml \
  && php scripts/coverage-gate.php build/clover.xml 70

# Stage 2: the image that runs. It has no tests, no Composer and no root user.
FROM php:8.2-apache AS runtime
RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/* \
  && docker-php-ext-install pdo_mysql \
  && sed -i 's/^Listen 80$/Listen 8080/' /etc/apache2/ports.conf \
  && sed -i 's/:80>/:8080>/; s#/var/www/html#/var/www/html/public#' /etc/apache2/sites-available/000-default.conf
WORKDIR /var/www/html
COPY config ./config
COPY includes ./includes
COPY src ./src
COPY public ./public
USER www-data
EXPOSE 8080
HEALTHCHECK --interval=10s --timeout=5s --start-period=15s --retries=5 \
  CMD ["php", "-r", "exit(@file_get_contents('http://127.0.0.1:8080/health.php') === false ? 1 : 0);"]
