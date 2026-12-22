# Elite Exam Prep - DevOps Final Lab Exam (CSC418)

3-tier cloud-native application: **Frontend (Nginx) -> Backend (Node.js Express API) -> Database (PostgreSQL)**

## No Docker on your computer?
Use the browser-only cloud path:

**`START-HERE-NO-DOCKER-MAC.md`**

It runs Docker Compose in GitHub Codespaces, CI/CD + Selenium + Docker Hub
push + kind Kubernetes deployment in GitHub Actions, and Kubernetes again in
Codespaces through NodePort 30080. Nothing is installed on the local Mac.

## Structure
```
frontend/     index.html, styles.css, app.js, nginx.conf, Dockerfile
backend/      server.js, package.json, test/api.test.js, Dockerfile
database/     init.sql (schema + seed), Dockerfile
docker-compose.yml          Section A - multi-service setup
.devcontainer/              GitHub Codespaces Docker-in-Docker setup
cloud/                      Browser-only helper scripts + kind config
.github/workflows/ci-cd.yml Section B - GitHub Actions pipeline
Jenkinsfile                 Section B - alternative Jenkins pipeline
k8s/                        Section C - Kubernetes manifests
selenium/                   Section D - Selenium tests (5 cases)
report/                     Section E - lab report (Word + PDF)
screenshots/                Put your screenshots here
START-HERE-NO-DOCKER-MAC.md Browser-only step-by-step run instructions
START-HERE-RUN-GUIDE.md     Local Docker Desktop instructions (optional)
VIVA-PREP.md                Viva questions + answers
```

## Quick run in Codespaces
```bash
bash cloud/run-compose.sh
# Codespaces PORTS tab -> open 8080 in browser

bash cloud/run-kubernetes.sh YOUR_DOCKERHUB_USERNAME
# Codespaces PORTS tab -> open 30080 in browser
```

## Quick run with local Docker (optional)
```bash
docker compose up --build
# open http://localhost:8080
```
Kubernetes: `kubectl apply -f k8s/` then open http://localhost:30080
Selenium: `pip install selenium && python selenium/test_app.py`
Demo login: student@elite.edu / exam123
