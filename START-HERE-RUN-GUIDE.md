# START HERE - DevOps Final Lab Exam, Step by Step

> **Administrator-locked Mac / cannot install Docker?**
> Use **`START-HERE-NO-DOCKER-MAC.md`** instead. That browser-only guide runs
> everything in GitHub Codespaces + GitHub Actions and needs no local install.
> The guide below is only for a computer where Docker Desktop can be installed.

Project: **Elite Exam Prep** (3-tier: Frontend + Backend/API + PostgreSQL)
You do NOT need a coding IDE. For this local version you need: **Docker Desktop** (with Kubernetes enabled), a **terminal**, a **GitHub account**, a **Docker Hub account**, and **Python** (for Selenium).

---

## STEP 0 - Before anything (2 minutes)
1. Unzip this folder on your laptop.
2. Rename the final submission zip to your **Reg. No** (e.g. `FA23-BSE-093.zip`) before submitting.
3. In `k8s/database.yaml`, `k8s/backend.yaml`, `k8s/frontend.yaml` replace `YOUR_DOCKERHUB_USERNAME` with your Docker Hub username. (Open with Notepad/TextEdit, Find & Replace All.)

## STEP 1 - Section A: Docker Compose (10 marks)
Open terminal inside this folder and run:
```
docker compose up --build
```
Wait until you see backend connected to PostgreSQL. Then open **http://localhost:8080**
📸 Screenshot 1: the running app in browser.
Open a second terminal:
```
docker ps
```
📸 Screenshot 2: all 3 containers running (elite-frontend, elite-backend, elite-database).
Save both in the `screenshots/` folder. Stop with `Ctrl+C`, then `docker compose down`.

## STEP 2 - Push images to Docker Hub (needed for Section C)
```
docker login
docker build -t YOUR_USERNAME/elite-frontend:latest ./frontend
docker build -t YOUR_USERNAME/elite-backend:latest ./backend
docker build -t YOUR_USERNAME/elite-database:latest ./database
docker push YOUR_USERNAME/elite-frontend:latest
docker push YOUR_USERNAME/elite-backend:latest
docker push YOUR_USERNAME/elite-database:latest
```
📸 Screenshot 3: Docker Hub page showing your 3 images.

## STEP 3 - Section B: CI/CD GitHub Actions (10 marks)
1. Create a new GitHub repo, upload ALL files of this folder (keep `.github/workflows/ci-cd.yml` path exactly).
2. Repo → Settings → Secrets and variables → Actions → add:
   - `DOCKERHUB_USERNAME` = your Docker Hub username
   - `DOCKERHUB_TOKEN` = Docker Hub → Account Settings → Personal access tokens → Generate (Read & Write)
   - No `KUBECONFIG` secret is needed; the workflow creates a kind Kubernetes cluster in the GitHub Actions runner for the deploy job.
3. Push any small change → repo **Actions** tab → pipeline runs automatically (trigger: push + pull request).
📸 Screenshot 4: Actions run with all stages/jobs completed (green ticks).

## STEP 4 - Section C: Kubernetes (10 marks)
1. Docker Desktop → Settings → Kubernetes → **Enable Kubernetes** → Apply & Restart. Wait until green.
2. In terminal:
```
kubectl apply -f k8s/
kubectl get pods -n elite-exam-prep
kubectl get svc -n elite-exam-prep
```
Wait until all pods show **Running** (database 1, backend 2, frontend 2).
📸 Screenshot 5: `kubectl get pods` (all Running)
📸 Screenshot 6: `kubectl get svc`
3. Open **http://localhost:30080**  ← reachable link (NodePort). On LAN: `http://YOUR-LOCAL-IP:30080`
📸 Screenshot 7: app running from Kubernetes (papers table loaded = frontend→backend→DB all connected).

## STEP 5 - Section D: Selenium (5 marks)
With the app running (Step 1 or Step 4):
```
pip install -r selenium/requirements.txt
python selenium/test_app.py
```
If app is on Kubernetes port: `APP_URL=http://localhost:30080 python test_app.py` (Mac/Linux) or set it in terminal on Windows.
📸 Screenshot 8: terminal showing 5 tests PASS. The script also saves `selenium-result.png`.

## STEP 6 - Section E: Report + Submission (15 marks)
1. Open `report/DevOps-Final-Lab-Report.docx` (or PDF), fill your Name / Reg. No / Section on page 1.
2. Paste your 8 screenshots where the report says **[INSERT SCREENSHOT]**.
3. Zip the WHOLE folder. Name the zip your **Reg. No**.
4. Viva is **23 December 2026** - read `VIVA-PREP.md` (23 likely questions with short answers).

## Troubleshooting
- Port busy: change `8080:80` in docker-compose.yml to `8081:80`.
- Pods `ImagePullBackOff`: username in k8s files not replaced, or images not pushed (Step 2).
- Pods `Pending`: Kubernetes still starting in Docker Desktop, wait 2-3 min.
- Backend can't reach DB: check `docker compose logs backend`; DB healthcheck must pass first (already configured).
- Selenium driver error: update Chrome; Selenium 4 downloads the driver automatically.
