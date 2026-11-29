#!/usr/bin/env bash
set -u

if [ "$#" -ne 4 ]; then
    echo "Использование: $0 <образ> <имя_контейнера> <порт> <имя_тома>" >&2
    exit 2
fi

IMAGE="$1"
CONTAINER_NAME="$2"
PORT="$3"
VOLUME_NAME="$4"

docker volume create "$VOLUME_NAME" >/dev/null

docker run -d \
    --name "$CONTAINER_NAME" \
    -p "127.0.0.1:$PORT:8080" \
    -v "$VOLUME_NAME:/data" \
    --memory=256m --cpus=1 \
    "$IMAGE"

echo "Ожидание готовности сервиса..."
for i in {1..30}; do
    if bash scripts/probe.sh "http://127.0.0.1:$PORT/health" >/dev/null 2>&1; then
        echo "Сервис готов."
        exit 0
    fi
    sleep 1
done

echo "Ошибка: сервис не запустился за 30 секунд." >&2
docker logs "$CONTAINER_NAME" >&2
exit 1
