#!/bin/bash
if [ $# -eq 0 ]; then
    echo "Uso: ./quick-commit.sh \"mensaje del commit\""
    exit 1
fi

git add .
git commit -m "$1"

# Verificar si el commit fue exitoso antes de hacer push
if [ $? -eq 0 ]; then
    echo "✅ Commit realizado: $1"
    echo "🚀 Haciendo push..."
    git push
    if [ $? -eq 0 ]; then
        echo "✅ Push realizado exitosamente"
    else
        echo "❌ Error al hacer push"
    fi
else
    echo "❌ Error al hacer commit"
    exit 1
fi