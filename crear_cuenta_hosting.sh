#!/bin/bash
# Script FINAL: Pastel + Letra Grande + URL Visible + Final Correcto

# 1. Validar usuario
if [ -z "$1" ]; then
    echo "Uso correcto: $0 <nombre_usuario>"
    exit 1
fi

USERNAME="$1"
PASSWORD=$(openssl rand -base64 12)
USER_HOME="/home/$USERNAME"
SITE_DIR="$USER_HOME/site"
SITE_DOMAIN="${USERNAME}.local"
PORT_EXTERNAL="8027" 
DB_NAME="${USERNAME}_db"
DB_USER="${USERNAME}"

echo ">>> Creando usuario $USERNAME..."
sudo useradd -m -s /bin/bash "$USERNAME"
echo "$USERNAME:$PASSWORD" | sudo chpasswd

# 2. Directorios y permisos
sudo mkdir -p "$SITE_DIR"
sudo chown -R "$USERNAME:$USERNAME" "$USER_HOME"
sudo chmod 755 "$USER_HOME"
sudo chmod 755 "$SITE_DIR"

# 3. Base de Datos
echo ">>> Configurando BD..."
sudo mysql -u root <<EOF
CREATE DATABASE IF NOT EXISTS $DB_NAME;
CREATE USER IF NOT EXISTS '$DB_USER'@'localhost' IDENTIFIED BY '$PASSWORD';
GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'localhost';
FLUSH PRIVILEGES;
EOF

# 4. HTML (DISEÑO SOLICITADO)
echo ">>> Generando HTML..."
sudo tee "$SITE_DIR/index.html" > /dev/null <<EOF
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bienvenido a $SITE_DOMAIN</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;500;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        :root {
            --bg-gradient: linear-gradient(-45deg, #ff9a9e, #fad0c4, #a18cd1, #fbc2eb);
            --card-bg: rgba(255, 255, 255, 0.95);
            --text-primary: #4A4A4A;
            --text-secondary: #7a7a7a;
            --accent-color: #a18cd1;
        }
        body {
            font-family: 'Poppins', sans-serif;
            background: var(--bg-gradient);
            background-size: 400% 400%;
            animation: gradientBG 15s ease infinite;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0;
            padding: 20px;
            color: var(--text-primary);
        }
        @keyframes gradientBG {
            0% { background-position: 0% 50%; }
            50% { background-position: 100% 50%; }
            100% { background-position: 0% 50%; }
        }
        .card {
            background: var(--card-bg);
            padding: 40px;
            border-radius: 25px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
            max-width: 550px;
            width: 100%;
            text-align: center;
            border: 1px solid rgba(255,255,255,0.5);
        }
        h1 { color: var(--accent-color); margin-bottom: 5px; font-size: 2.2em; }
        p.subtitle { color: var(--text-secondary); margin-bottom: 25px; }

        .data-container {
            background: #f8f9fa;
            border-radius: 15px;
            padding: 20px;
            text-align: left;
            margin-bottom: 25px;
            border-left: 5px solid var(--accent-color);
        }
        .data-row { margin-bottom: 12px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; }
        .label { font-weight: 700; color: var(--text-primary); font-size: 0.9em; }
        .value { font-family: 'Courier New', monospace; background: #eef1f6; padding: 4px 8px; border-radius: 6px; color: #d63384; font-size: 0.95em; word-break: break-all; }

        .steps-container {
            text-align: left;
            margin-top: 25px;
            padding-top: 20px;
            border-top: 2px dashed rgba(0,0,0,0.05);
        }
        .steps-container h3 { color: var(--text-primary); font-size: 1.1em; margin-bottom: 15px; }
        .steps-container ul { list-style: none; padding: 0; }
        .steps-container li { margin-bottom: 12px; color: var(--text-secondary); font-size: 0.95em; }
        .steps-container i { color: var(--accent-color); margin-right: 10px; width: 20px; text-align: center; }
        .steps-container a { color: var(--accent-color); text-decoration: none; font-weight: bold; }
        
        /* LETRA GRANDE */
        .code-path { 
            background: #eef1f6; 
            padding: 4px 8px;
            border-radius: 4px; 
            color: #d63384; 
            font-size: 1.15em; /* Aumentado */
            font-family: monospace; 
            font-weight: bold;
        }
        .status-dot { height: 10px; width: 10px; background-color: #4cd137; border-radius: 50%; display: inline-block; margin-right: 5px; box-shadow: 0 0 5px #4cd137; }
    </style>
</head>
<body>
    <div class="card">
        <h1>¡Hosting Activo! 🎉</h1>
        <p class="subtitle"><span class="status-dot"></span>El sitio <strong>$SITE_DOMAIN</strong> está online.</p>

        <div class="data-container">
            <div class="data-row">
                <span class="label">👤 Usuario:</span>
                <span class="value">$USERNAME</span>
            </div>
            <div class="data-row">
                <span class="label">🔑 Contraseña:</span>
                <span class="value">$PASSWORD</span>
            </div>
            <div class="data-row">
                <span class="label">🗄️ Base de Datos:</span>
                <span class="value">$DB_NAME</span>
            </div>
            <div class="data-row">
                <span class="label">🌐 URL:</span>
                <a href="http://$SITE_DOMAIN:$PORT_EXTERNAL" target="_blank" style="text-decoration:none;">
                    <span class="value">http://$SITE_DOMAIN:$PORT_EXTERNAL</span>
                </a>
            </div>
        </div>

        <div class="steps-container">
            <h3><i class="fas fa-magic"></i> Próximos Pasos</h3>
            <ul>
                <li>
                    <i class="fas fa-file-upload"></i> 
                    <strong>1. Subir Archivos:</strong> Vía FTP a <br><span class="code-path">/home/$USERNAME/site</span>
                </li>
                <li>
                    <i class="fas fa-database"></i> 
                    <strong>2. Base de Datos:</strong> <a href="http://$SITE_DOMAIN:$PORT_EXTERNAL/phpmyadmin/" target="_blank">Abrir phpMyAdmin</a>
                </li>
                <li>
                    <i class="fas fa-check-circle"></i> 
                    <strong>3. Estado:</strong> NGINX operativo.
                </li>
            </ul>
        </div>
        <div style="margin-top:20px; font-size:0.8em; color:#aaa;">Proyecto Sistemas Operativos</div>
    </div>
</body>
</html>
EOF
sudo chown "$USERNAME:$USERNAME" "$SITE_DIR/index.html"

# 5. Configurar NGINX (Incluyendo phpMyAdmin)
NGINX_CONF="/etc/nginx/sites-available/$SITE_DOMAIN"
sudo tee "$NGINX_CONF" > /dev/null <<EOF
server {
    listen 80;
    server_name $SITE_DOMAIN;
    root $SITE_DIR;
    index index.html index.php;

    location / { try_files \$uri \$uri/ =404; }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php8.1-fpm.sock; 
    }

    location /phpmyadmin {
        alias /usr/share/phpmyadmin/;
        index index.php;
        location ~ ^/phpmyadmin/(.+\.php)$ {
            alias /usr/share/phpmyadmin/\$1;
            fastcgi_pass unix:/run/php/php8.1-fpm.sock;
            fastcgi_param SCRIPT_FILENAME \$request_filename;
            include fastcgi_params;
        }
    }
}
EOF

# Activar
sudo ln -s "$NGINX_CONF" /etc/nginx/sites-enabled/ 2>/dev/null
sudo nginx -t && sudo systemctl reload nginx
sudo systemctl restart vsftpd

# 6. Guardar credenciales
echo "URL: http://$SITE_DOMAIN:$PORT_EXTERNAL | User: $USERNAME | Pass: $PASSWORD" | sudo tee "$USER_HOME/credenciales.txt" > /dev/null
sudo chmod 600 "$USER_HOME/credenciales.txt"
sudo chown "$USERNAME:$USERNAME" "$USER_HOME/credenciales.txt"

# AQUI ESTÁ TU FINAL EXACTO:
echo "========================================"
echo " ¡INSTALACIÓN COMPLETADA PARA $USERNAME!"
echo " URL WEB: http://$SITE_DOMAIN:$PORT_EXTERNAL"
echo "========================================"
