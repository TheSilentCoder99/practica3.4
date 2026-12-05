FROM ubuntu:latest

RUN apt update && apt install -y nginx git

# Limpiar el directorio web de NGINX
RUN rm -f /var/www/html/*

RUN git clone https://github.com/josejuansanchez/2048.git /var/www/html/

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]