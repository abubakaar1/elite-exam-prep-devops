# Viva Prep - 23 December 2026 (read this, 10 minutes)

Say this first if asked "explain your project":
> "Elite Exam Prep is a 3-tier web app. Frontend is HTML/CSS/JS served by Nginx, backend is a Node.js Express REST API, database is PostgreSQL. All three are containerized with separate Dockerfiles, run together with Docker Compose on a common network with a volume for DB persistence, CI/CD is GitHub Actions triggered on push, deployment is Kubernetes with Deployments, Services and a NodePort, and Selenium tests verify the UI end to end."

1. **What is a Docker image vs container?** Image = blueprint/template. Container = running instance of an image.
2. **Why separate Dockerfiles?** Each tier scales, updates and fails independently; smaller, cleaner images.
3. **What does docker-compose do?** Defines and runs multi-container apps from one YAML: services, networks, volumes, ports, env vars, depends_on.
4. **How do services talk in Compose?** By service name as DNS hostname on the common network, e.g. backend connects to `database:5432`.
5. **How is DB data persisted?** Named volume `db-data` mounted at `/var/lib/postgresql/data`; data survives container restart/removal.
6. **What is CI/CD?** CI = automatically build + test on every push. CD = automatically deploy after tests pass.
7. **Your pipeline stages?** Checkout → build frontend+backend → automated API tests (npm test) → Docker image build → push to Docker Hub → deploy to Kubernetes (kubectl apply + rollout status).
8. **Pipeline trigger?** `on: push` and `pull_request` to main branch in the workflow YAML.
9. **Why push images to a registry?** Kubernetes nodes pull images from Docker Hub; registry is the distribution point between CI and deployment.
10. **What is Kubernetes?** Container orchestrator: schedules pods, self-heals, scales, load-balances.
11. **Pod vs Deployment vs Service?** Pod = smallest unit, runs container(s). Deployment = manages replica pods, rolling updates, self-healing. Service = stable network endpoint/load balancer in front of pods.
12. **ClusterIP vs NodePort?** ClusterIP = internal only (backend, database). NodePort = exposes app on every node's IP at a fixed port (frontend, 30080), so it's reachable at localhost:30080.
13. **How does frontend reach backend in K8s?** Nginx proxies `/api/` to `http://backend:5000`; `backend` is the Service DNS name inside the cluster.
14. **What is a PVC?** PersistentVolumeClaim - requests durable storage so PostgreSQL data survives pod restarts.
15. **Readiness vs liveness probe?** Readiness = pod ready to receive traffic. Liveness = container alive, restart it if not.
16. **Why replicas: 2 for frontend/backend?** High availability + load balancing; if one pod dies, other serves traffic.
17. **What does Selenium do?** Automates a real browser to test UI like a user: loads page, clicks, types, asserts results. My 5 tests: homepage, API data load, search filter, login, navigation+add paper.
18. **Monolith vs microservices (your presentation)?** This app is 3-tier containerized; each tier is independently deployable like microservices, vs monolith = one deployable unit.
19. **What if DB container crashes?** Compose/K8s restarts it (restart policy / Deployment), data is safe in volume/PVC, backend retries DB connection on startup.
20. **Secrets handling?** Registry credentials in GitHub Secrets, never in code. DB password in env vars (in production: Kubernetes Secrets).
21. **Why Codespaces/kind instead of Docker Desktop?** My Mac is administrator-locked and cannot install Docker, so I ran the same commands in a GitHub Codespace cloud Linux environment. Docker-in-Docker provides the Docker daemon, and kind runs Kubernetes nodes as Docker containers. The manifests, images and NodePort are the same; Codespaces forwards port 30080 to a browser link.
22. **What is Docker-in-Docker?** A Docker daemon running inside the dev container, so `docker compose` can create child containers inside the Codespace without installing Docker on my Mac.
23. **What is kind?** Kubernetes IN Docker. It creates a real Kubernetes cluster whose node is a Docker container. I mapped containerPort 30080 to hostPort 30080 so the frontend NodePort Service is reachable.
