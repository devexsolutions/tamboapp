#!/bin/bash
if [ $# -eq 0 ]; then
    echo "Uso: ./quick-commit.sh \"mensaje del commit\""
    exit 1
fi

git add .
git commit -m "$1"
echo "Commit realizado: $1"