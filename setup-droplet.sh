#!/bin/bash

# Script de configuración inicial para Droplet de DigitalOcean
# Instala: Git, Docker y Docker Compose

set -e  # Detener el script si hay algún error

echo "=========================================="
echo "Iniciando configuración del droplet..."
echo "=========================================="

# Actualizar el sistema
echo "📦 Actualizando paquetes del sistema..."
sudo apt-get update
sudo apt-get upgrade -y

# Instalar dependencias básicas
echo "📦 Instalando dependencias básicas..."
sudo apt-get install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    gnupg \
    lsb-release \
    software-properties-common \
    unzip

# Instalar Git
echo "📦 Instalando Git..."
sudo apt-get install -y git
echo "✅ Git instalado: $(git --version)"

# Instalar Docker
echo "🐳 Instalando Docker..."

# Agregar la clave GPG oficial de Docker
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

# Configurar el repositorio de Docker
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Instalar Docker Engine
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Iniciar y habilitar Docker
sudo systemctl start docker
sudo systemctl enable docker

echo "✅ Docker instalado: $(docker --version)"

# Agregar el usuario actual al grupo docker (para usar Docker sin sudo)
echo "👤 Agregando usuario al grupo docker..."
sudo usermod -aG docker $USER

# Instalar Docker Compose (standalone - opcional, ya viene con docker-compose-plugin)
echo "🐳 Docker Compose ya está instalado como plugin"
echo "✅ Docker Compose: $(docker compose version)"

# Verificar instalaciones
echo ""
echo "=========================================="
echo "✅ Instalación completada!"
echo "=========================================="
echo ""
echo "📋 Versiones instaladas:"
echo "   - Git: $(git --version)"
echo "   - Docker: $(docker --version)"
echo "   - Docker Compose: $(docker compose version)"
echo ""
echo "⚠️  IMPORTANTE: Cierra sesión y vuelve a entrar para que los cambios del grupo docker surtan efecto"
echo "    Después podrás usar Docker sin sudo"
echo ""
echo "🧪 Para verificar Docker, ejecuta: docker run hello-world"
echo ""

# Configurar firewall básico (opcional)
read -p "¿Deseas configurar un firewall básico con ufw? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]
then
    echo "🔥 Configurando firewall..."
    sudo apt-get install -y ufw
    sudo ufw default deny incoming
    sudo ufw default allow outgoing
    sudo ufw allow ssh
    sudo ufw allow 80/tcp
    sudo ufw allow 443/tcp
    sudo ufw --force enable
    echo "✅ Firewall configurado"
fi

echo ""
echo "🎉 ¡Todo listo! Tu droplet está configurado."
