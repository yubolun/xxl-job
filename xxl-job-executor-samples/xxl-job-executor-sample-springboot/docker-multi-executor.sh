#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMPOSE_FILE="${SCRIPT_DIR}/docker-compose.multi-executor.yml"

# 兼容脚本位于 sample-springboot 根目录或其 docker-test 子目录。
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
if [[ ! -f "${PROJECT_ROOT}/pom.xml" ]]; then
    PROJECT_ROOT="$(cd "${SCRIPT_DIR}/../../.." && pwd)"
fi

if [[ ! -f "${PROJECT_ROOT}/pom.xml" ]]; then
    echo "无法从Maven项目中找到根目录 ${SCRIPT_DIR}" >&2
    exit 1
fi

cd "${PROJECT_ROOT}"

echo "构建Spring Boot执行器镜像的前提条件..."
mvn -P '!release' -pl xxl-job-executor-samples/xxl-job-executor-sample-springboot -am package -DskipTests

echo "启动三个具有固定容器IP的执行器..."
docker compose -f "${COMPOSE_FILE}" up -d --build

docker compose -f "${COMPOSE_FILE}" ps
