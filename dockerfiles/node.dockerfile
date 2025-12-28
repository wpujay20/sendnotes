FROM node:20-alpine

# Instalamos dependencias básicas del sistema
RUN apk add --no-cache bash

# Establecemos el directorio de trabajo
WORKDIR /var/www/html

# En Alpine, el usuario 'node' ya existe con UID 1000
# Ajustamos los permisos de la carpeta para este usuario
RUN chown -R node:node /var/www/html

# Cambiamos al usuario node para evitar problemas de permisos de root
USER node

# Exponemos el puerto que usa Vite para el Hot Reload
EXPOSE 5173

# Comando por defecto: mantiene el contenedor encendido
CMD ["npm", "run", "dev", "--", "--host"]