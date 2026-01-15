# OS base image
FROM alpine:3.16

# Build arg'lar (docker-compose build → args)
ARG DB_NAME
ARG DB_USER
ARG DB_PASS
ARG DB_ROOT

# MariaDB + client
RUN apk update && apk add --no-cache mariadb mariadb-client

# Soket klasörü ve izinler
RUN mkdir -p /var/run/mysqld && chown mysql:mysql /var/run/mysqld

# Basit server config
RUN mkdir -p /etc/my.cnf.d && echo '[mysqld]\nskip-host-cache\nskip-name-resolve\nbind-address=0.0.0.0' > /etc/my.cnf.d/docker.cnf

# TCP erişimi engelleyen ayarı yorum satırı yap
RUN sed -i 's/^skip-networking/#skip-networking/' /etc/my.cnf.d/mariadb-server.cnf || true

# Veri dizinini ilk kez hazırlama
RUN mysql_install_db --user=mysql --datadir=/var/lib/mysql

# Port bilgisi (belirtimsel)
EXPOSE 3306

# İlk DB ve kullanıcıyı oluşturacak script'i kopyala ve çalıştır
COPY conf/db.sh .
RUN sh db.sh

# mysqld mysql kullanıcısı ile çalışsın
USER mysql

# Sunucuyu başlat
CMD ["/usr/bin/mysqld", "--skip-log-error"]
