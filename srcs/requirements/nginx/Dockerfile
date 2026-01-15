FROM debian:bullseye

RUN apt-get update && apt-get install -y nginx openssl procps && mkdir -p /etc/nginx/ssl

# Konfigürasyonu kopyala
COPY conf/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 443

CMD ["nginx", "-g", "daemon off;"]
