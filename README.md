# AppGestionDesProjets : DevOps (Spring Boot, Angular, MySQL)

Gestion des entreprises, équipes, projets et détails de projets.

| Dossier / fichier | Contenu |
|---|---|
| `backend/` | API Spring Boot (Java 17), port 9090, Dockerfile |
| `frontend/` | Angular, servi par Nginx (`/api` vers le backend), Dockerfile |
| `Jenkinsfile` | Build, test, SonarQube (optionnel), images, déploiement |
| `k8s/` + `atelier7.sh` | Atelier 7 : Pod de test, voir `docs/ATELIER7.md` |
| `k8s-app/` + `deploy-k8s.sh` | Déploiement complet : namespace, ConfigMaps, Secret, PV/PVC, Services |

## Jenkins
- Script Path du job : `Jenkinsfile`.
- Credential `dockerhub-creds`. Créer le dépôt `frontend-app` sur Docker Hub avant le premier push.
- SonarQube : cocher `RUN_SONAR`, renseigner `SONAR_URL`, créer le credential `sonar-token` (Secret text).
- Application : http://localhost:4200, API : http://localhost:9091.
- Les mots de passe MySQL `root` du pipeline sont réservés à la démonstration.

## Kubernetes
```bash
bash deploy-k8s.sh
kubectl port-forward -n devops svc/frontend-service 4200:80
```

## Développement local
MySQL sur le port 3307, `./mvnw spring-boot:run` dans `backend/`, `npm ci && npm start` dans `frontend/`.

## Captures (pipeline backend)
![Jenkins](docs/screenshots/jenkins.png)
![docker ps et logs](docs/screenshots/docker-logs.png)
![Docker Hub](docs/screenshots/dockerhub.png)
