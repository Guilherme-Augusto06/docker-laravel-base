#!/bin/bash
set -e

# Cria e usa o builder BuildKit, só se não existir
docker buildx inspect mybuilder >/dev/null 2>&1 || docker buildx create --name mybuilder --use
docker buildx use mybuilder

# Build da imagem com BuildKit
docker buildx build \
    --platform linux/amd64 \
    -t soketi-app:latest \
    --load \
    .
