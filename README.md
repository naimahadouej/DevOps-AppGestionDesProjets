# Spring Boot DevOps – CI/CD avec Jenkins et Docker

## Description
Backend Spring Boot + MySQL, conteneurisé avec Docker et déployé par un pipeline Jenkins.

## Pipeline
Checkout → Build Maven → Test Maven → Docker Build → Docker Push → Deploy MySQL → Deploy Backend → Verify

## Lancer le projet
```bash
docker network create devops-net
docker run -d --name mysql --network devops-net -e MYSQL_ROOT_PASSWORD=root -e MYSQL_DATABASE=test_db mysql:8.0
docker run -d --name backend-app --network devops-net -p 9091:9090 naimahadouej/backend-app:latest
```

## Prérequis
Docker, Jenkins (credential `dockerhub-creds`), JDK 17.

## Captures
![Pipeline](docs/screenshots/pipeline.png)
![docker ps](docs/screenshots/docker-ps.png)
![Logs](docs/screenshots/logs.png)