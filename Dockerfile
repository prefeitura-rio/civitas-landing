FROM nginxinc/nginx-unprivileged:alpine

COPY nginx/nginx.conf /etc/nginx/nginx.conf
COPY favicon.ico index.html styles.html programa-civitas-pesquisa.html lgpd.html /usr/share/nginx/html/
COPY css /usr/share/nginx/html/css
COPY fonts /usr/share/nginx/html/fonts
COPY images /usr/share/nginx/html/images
COPY links /usr/share/nginx/html/links
COPY js /usr/share/nginx/html/js

USER 101

EXPOSE 8080
