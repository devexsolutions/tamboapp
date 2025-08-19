#!/bin/bash

# Script para hacer commits automáticos
# Uso: ./commit.sh "mensaje del commit"

# Verificar que se proporcione un mensaje
if [ $# -eq 0 ]; then
    echo "Error: Debes proporcionar un mensaje para el commit"
    echo "Uso: ./commit.sh \"mensaje del commit\""
    exit 1
fi

# Obtener el mensaje del commit del primer parámetro
COMMIT_MESSAGE="$1"

# Mostrar el estado actual
echo "📊 Estado actual del repositorio:"
git status --short

# Agregar todos los archivos modificados
echo "\n📁 Agregando archivos al staging area..."
git add .

# Mostrar qué archivos se van a commitear
echo "\n📋 Archivos que se van a commitear:"
git diff --cached --name-only

# Hacer el commit
echo "\n💾 Haciendo commit con mensaje: '$COMMIT_MESSAGE'"
git commit -m "$COMMIT_MESSAGE"

# Verificar si el commit fue exitoso
if [ $? -eq 0 ]; then
    echo "\n✅ Commit realizado exitosamente"
    echo "\n📤 ¿Quieres hacer push? (y/n)"
    read -r response
    if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
        echo "\n🚀 Haciendo push..."
        git push
        if [ $? -eq 0 ]; then
            echo "✅ Push realizado exitosamente"
        else
            echo "❌ Error al hacer push"
        fi
    fi
else
    echo "\n❌ Error al hacer commit"
    exit 1
fi