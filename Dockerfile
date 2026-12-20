FROM php:8.3-apache

# Pasang hanya ekstensi PHP yang diperlukan
RUN docker-php-ext-install mysqli pdo_mysql

# Aktifkan modul Apache rewrite dan headers
RUN a2enmod rewrite headers

# Konfigurasi PHP: sembunyikan versi dan sesuaikan batas upload (dokumen print maks 5MB)
RUN { \
    echo 'expose_php = Off'; \
    echo 'upload_max_filesize = 8M'; \
    echo 'post_max_size = 10M'; \
} > /usr/local/etc/php/conf.d/custom.ini

# Konfigurasi Apache: sembunyikan versi dan aktifkan .htaccess di folder uploads
RUN { \
    echo 'ServerTokens Prod'; \
    echo 'ServerSignature Off'; \
    echo '<Directory /var/www/html/uploads>'; \
    echo '    AllowOverride All'; \
    echo '</Directory>'; \
} > /etc/apache2/conf-available/security-custom.conf \
    && a2enconf security-custom

# Salin project ke DocumentRoot Apache
COPY --chown=www-data:www-data . /var/www/html

# Pastikan folder upload tersedia dan bisa ditulis oleh www-data
RUN mkdir -p /var/www/html/uploads/produk /var/www/html/uploads/tenant /var/www/html/uploads/dokumen \
    && chown -R www-data:www-data /var/www/html/uploads \
    && chmod -R 775 /var/www/html/uploads
