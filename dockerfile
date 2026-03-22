FROM nginx:latest

# Copia arquivos de configuração personalizados (opcional)
#COPY nginx.conf /etc/nginx/nginx.conf

# Copia arquivos de conteúdo da web
COPY index.html /usr/share/nginx/html/index.html

# Expõe a porta padrão do Nginx
EXPOSE 80