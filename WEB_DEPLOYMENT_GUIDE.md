# 🌐 Guía de Despliegue Web - Tambo Admin

## 🚀 Despliegue Rápido

### 1. Configurar Variables
Edita el archivo `deploy-vps.sh` con tus datos:

```bash
VPS_USER="tu-usuario"              # Usuario SSH del VPS
VPS_HOST="123.456.789.123"         # IP de tu VPS
VPS_PATH="/var/www/tambo-admin"    # Ruta de instalación
DOMAIN="tu-dominio.com"            # Tu dominio
SERVER_TYPE="nginx"                # nginx o apache
```

### 2. Ejecutar Despliegue
```bash
./deploy-vps.sh
```

## 🔧 Despliegue Manual

### Paso 1: Construir la Aplicación
```bash
./build_web.sh
```

### Paso 2: Subir Archivos
```bash
scp -r build/web/* usuario@servidor:/var/www/tambo-admin/
```

### Paso 3: Configurar Servidor Web

#### Para Nginx:
```bash
sudo cp server-configs/nginx-tambo-admin.conf /etc/nginx/sites-available/
sudo ln -s /etc/nginx/sites-available/nginx-tambo-admin.conf /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx
```

#### Para Apache:
```bash
sudo cp server-configs/apache-tambo-admin.conf /etc/apache2/sites-available/
sudo a2ensite apache-tambo-admin.conf
sudo a2enmod rewrite headers expires deflate
sudo systemctl reload apache2
```

## 🔒 Configurar SSL (Recomendado)

### Con Let's Encrypt:
```bash
# Para Nginx
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d tu-dominio.com

# Para Apache
sudo apt install certbot python3-certbot-apache
sudo certbot --apache -d tu-dominio.com
```

## 🐳 Despliegue con Docker

### Crear Dockerfile:
```dockerfile
FROM nginx:alpine

# Copiar archivos de la aplicación
COPY build/web /usr/share/nginx/html

# Copiar configuración de Nginx
COPY server-configs/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
```

### Construir y ejecutar:
```bash
docker build -t tambo-admin .
docker run -d -p 80:80 --name tambo-admin tambo-admin
```

## 📊 Monitoreo y Logs

### Nginx:
```bash
# Ver logs en tiempo real
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log

# Ver estado del servicio
sudo systemctl status nginx
```

### Apache:
```bash
# Ver logs en tiempo real
sudo tail -f /var/log/apache2/access.log
sudo tail -f /var/log/apache2/error.log

# Ver estado del servicio
sudo systemctl status apache2
```

## 🔧 Solución de Problemas

### Error 404 en rutas de Flutter:
- Verificar que la configuración del servidor incluye el fallback a `index.html`
- Para Nginx: `try_files $uri $uri/ /index.html;`
- Para Apache: Verificar que `.htaccess` tiene las reglas de rewrite

### Problemas de CORS:
Agregar headers en la configuración del servidor:
```
Access-Control-Allow-Origin: *
Access-Control-Allow-Methods: GET, POST, OPTIONS
Access-Control-Allow-Headers: Content-Type
```

### Archivos estáticos no cargan:
- Verificar permisos: `sudo chmod -R 755 /var/www/tambo-admin`
- Verificar propietario: `sudo chown -R www-data:www-data /var/www/tambo-admin`

### Aplicación lenta:
- Habilitar compresión gzip
- Configurar cache para archivos estáticos
- Usar CDN para assets

## 🚀 Optimizaciones de Rendimiento

### 1. Habilitar Compresión:
```nginx
gzip on;
gzip_types text/plain text/css application/javascript application/json;
```

### 2. Configurar Cache:
```nginx
location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
    expires 1y;
    add_header Cache-Control "public, immutable";
}
```

### 3. Usar HTTP/2:
```nginx
listen 443 ssl http2;
```

## 📱 PWA (Progressive Web App)

La aplicación está configurada como PWA y puede:
- Instalarse en dispositivos móviles
- Funcionar offline (parcialmente)
- Recibir notificaciones push (cuando se implemente)

## 🔄 Actualizaciones

Para actualizar la aplicación:
```bash
# Método automático
./deploy-vps.sh

# Método manual
./build_web.sh
scp -r build/web/* usuario@servidor:/var/www/tambo-admin/
```

## 📋 Checklist de Despliegue

- [ ] Configurar variables en `deploy-vps.sh`
- [ ] Verificar conexión SSH al VPS
- [ ] Ejecutar despliegue: `./deploy-vps.sh`
- [ ] Configurar DNS del dominio
- [ ] Instalar certificado SSL
- [ ] Verificar que la aplicación carga correctamente
- [ ] Probar navegación entre rutas
- [ ] Verificar funcionalidades principales
- [ ] Configurar monitoreo y backups

## 🆘 Soporte

Si encuentras problemas:
1. Revisa los logs del servidor web
2. Verifica la configuración DNS
3. Comprueba los permisos de archivos
4. Revisa la configuración del firewall
5. Verifica que el dominio apunta al VPS correcto