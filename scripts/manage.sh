#!/bin/bash

GREEN="\e[32m"
RED="\e[31m"
RESET="\e[0m"

COMMAND=$1

setup() {

    echo -e "${GREEN}Checking Docker...${RESET}"
    docker --version

    echo -e "${GREEN}Checking Git...${RESET}"
    git --version

    mkdir -p temp

    docker pull python:3.11-alpine
    docker pull node:20-alpine
}

build() {

    COMMIT=$(git rev-parse --short HEAD)

    docker build -t python-runner:$COMMIT ./containers/python

    docker build -t node-runner:$COMMIT ./containers/nodejs

    docker build \
    -t polyglot-api:$COMMIT \
    -f containers/api/Dockerfile .
}

test() {

    docker compose up -d

    sleep 5

    echo "Testing Python"

    curl -X POST http://localhost:3000/execute \
    -H "Content-Type: application/json" \
    -d '{"language":"python","code":"print(\"hello python\")"}'

    echo ""

    echo "Testing Node"

    curl -X POST http://localhost:3000/execute \
    -H "Content-Type: application/json" \
    -d '{"language":"node","code":"console.log(\"hello node\")"}'
}

clean() {

    docker compose down -v

    docker system prune -f

    rm -rf temp/*
}

logs() {

    docker compose logs -f | while read line
    do
        if echo "$line" | grep -E "ERROR|CRITICAL"
        then
            echo -e "${RED}$line${RESET}"
        else
            echo "$line"
        fi
    done
}

case "$COMMAND" in

    setup)
        setup
        ;;

    build)
        build
        ;;

    test)
        test
        ;;

    clean)
        clean
        ;;

    logs)
        logs
        ;;

    *)
        echo "Usage: ./manage.sh {setup|build|test|clean|logs}"
        ;;
esac