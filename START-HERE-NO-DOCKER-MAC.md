# START HERE - No Docker on Your Mac (Browser-Only Exam Run)

Your Mac is administrator-locked, so do **not** install Docker Desktop.
Everything runs in your browser under your own accounts:

- **GitHub Codespaces** = cloud Linux computer with Docker-in-Docker, kubectl and kind.
- **GitHub Actions** = CI/CD pipeline that also runs Compose, Selenium, Docker Hub push and a kind Kubernetes deployment.
- **Docker Hub** = registry for the 3 images.
- **kind** = Kubernetes in Docker, with NodePort **30080** forwarded to your browser.

You need only: a **GitHub account**, a **Docker Hub account**, and this zip:
`devops-final-lab-exam-cloud.zip`.

> Security: never send your Docker Hub password/token in chat, never put it in
> code, and never include it in the report or final zip. It goes only into
> GitHub Secrets and, if needed, the Docker login prompt inside Codespaces.

---

## Step 1 - Docker Hub account + token (5 minutes)

1. Create/sign in at Docker Hub.
2. Note your **Docker Hub username** exactly. This is not your email.
3. Avatar -> **Account settings** -> **Personal access tokens** -> **Generate new token**.
4. Name it `github-actions-devops-exam`, give it **Read & Write** permission, generate it, and copy it.
5. Keep the token private. You will paste it once into GitHub Secrets in Step 3.

If Docker Hub shows a different menu name, search its settings for
"Personal access tokens".

## Step 2 - Create the GitHub repository (3 minutes)

1. Go to GitHub -> **New repository**.
2. Repository name: `elite-exam-prep-devops`
3. Choose **Public** if your teacher may open the link. Choose Private only if
   screenshots are enough evidence.
4. Tick **Add a README file** so the `main` branch exists.
5. Create the repository. Do not upload the project yet; add secrets first so
   the first pipeline run can push to Docker Hub.

## Step 3 - Add Docker Hub secrets BEFORE pushing code (3 minutes)

In the new repository:

1. **Settings** -> **Secrets and variables** -> **Actions**.
2. **New repository secret**:
   - Name: `DOCKERHUB_USERNAME`
   - Secret: your Docker Hub username
3. **New repository secret**:
   - Name: `DOCKERHUB_TOKEN`
   - Secret: the Read & Write token from Step 1

No `KUBECONFIG` secret is needed in this cloud version. The workflow creates
its own kind Kubernetes cluster in GitHub Actions.

## Step 4 - Upload the project through a Codespace (10 minutes)

This method preserves hidden folders such as `.github` and `.devcontainer`.

1. Download `devops-final-lab-exam-cloud.zip` on your Mac. Do not unzip it yet.
2. In your GitHub repository, click green **Code** -> **Codespaces** ->
   **Create codespace on main**. If GitHub offers machine options, choose
   **4-core** if available.
3. Wait for the browser editor to open.
4. Drag `devops-final-lab-exam-cloud.zip` from Finder into the Codespaces
   Explorer panel on the left.
5. Open the terminal in Codespaces: **Terminal** -> **New Terminal**.
6. Paste these commands one block at a time. Replace
   `YOUR_DOCKERHUB_USERNAME` with your real Docker Hub username:

```bash
unzip -o devops-final-lab-exam-cloud.zip
cp -a devops-final-lab-exam/. .
rm -rf devops-final-lab-exam devops-final-lab-exam-cloud.zip
bash cloud/set-dockerhub-username.sh YOUR_DOCKERHUB_USERNAME
git add -A
git commit -m "Add Elite Exam Prep DevOps exam project"
git push
```

7. Go back to the repository in another browser tab and open **Actions**.
   A run named **Elite Exam Prep CI/CD** should start automatically.

### What the pipeline does

1. **Build + Automated Tests** - Node build checks + 7 API tests.
2. **Docker Compose + Selenium Tests** - starts all 3 containers, checks the
   papers API, runs 5 Selenium tests, uploads the Selenium screenshot as an artifact.
3. **Docker Image Build + Push** - pushes frontend/backend/database images to Docker Hub.
4. **Deploy to Kubernetes (kind)** - creates a kind cluster, pulls your Docker
   Hub images through the manifests, applies `k8s/`, waits for rollouts,
   prints pods/services, and checks `http://localhost:30080`.

📸 **Screenshot:** Actions run with all jobs green. Also open the
Docker Compose + Selenium job and screenshot the 5 PASS lines if you want
extra Selenium evidence. Download the `selenium-result` artifact from the run
summary if needed.

If the Docker Hub job is red, check the two secret names are exact and the
token has Read & Write permission. Fix the secret, then in Actions open the
failed run -> **Re-run all jobs**. Send Bob a screenshot of the red step if it
still fails; do not send the token.

## Step 5 - Rebuild the Codespace so Docker starts (5 minutes)

The first Codespace was created before `.devcontainer/devcontainer.json`
existed in the repository. Rebuild it once:

1. Return to the Codespace browser tab.
2. Press **Cmd + Shift + P**.
3. Type `Rebuild Container`.
4. Select **Codespaces: Rebuild Container**.
5. Wait until setup finishes. It installs kubectl/kind inside the Codespace
   and starts Docker-in-Docker.
6. In the terminal run:

```bash
docker ps
kubectl version --client
kind version
```

`docker ps` may show no containers yet. That is correct. It must not say
"Cannot connect to the Docker daemon". If it does, wait one minute and try
again. If it still fails, create a fresh Codespace from the repository
(**Code** -> **Codespaces** -> new codespace on main) and run the same checks.

## Step 6 - Section A: Docker Compose screenshots (10 minutes)

In the Codespace terminal:

```bash
bash cloud/run-compose.sh
docker ps
```

Wait for "Application is ready" and the health check.

📸 **Screenshot 1:** terminal showing `docker ps` with
`elite-frontend`, `elite-backend`, and `elite-database` running.

Then open the app:

1. Click the **PORTS** tab beside Terminal.
2. Find port **8080**.
3. Click the globe / **Open in Browser** icon.
4. The app opens through a GitHub forwarded-port link.
5. Optional demo login: `student@elite.edu` / `exam123`.

📸 **Screenshot 2:** running app with the papers table loaded.

Optional Selenium run inside Codespaces, while Compose is still up:

```bash
APP_URL=http://localhost:8080 python3 selenium/test_app.py
```

GitHub Actions already ran Selenium, so do not let a local Chrome issue block
you. If this optional command fails, use the Actions Selenium log/artifact.

When Compose screenshots are done, free resources before Kubernetes:

```bash
docker compose down
```

## Step 7 - Docker Hub screenshot (2 minutes)

Open Docker Hub in your browser and go to your repositories/profile.

📸 **Screenshot 3:** these 3 repositories/images:

- `elite-frontend`
- `elite-backend`
- `elite-database`

They should have been pushed by GitHub Actions. If Actions could not push and
you need the fallback, run this in Codespaces and paste your Docker Hub token
only at the Docker login prompt:

```bash
bash cloud/push-docker-hub.sh YOUR_DOCKERHUB_USERNAME
```

## Step 8 - Section C: Kubernetes screenshots (10-15 minutes)

In the Codespace terminal:

```bash
bash cloud/run-kubernetes.sh YOUR_DOCKERHUB_USERNAME
kubectl get pods -n elite-exam-prep
kubectl get svc -n elite-exam-prep
```

The script creates a kind cluster, applies the manifests, waits for all
rollouts, prints pods/services, and checks NodePort 30080.

📸 **Screenshot 4:** `kubectl get pods` with database 1 pod, backend 2 pods,
frontend 2 pods, all **Running**.

📸 **Screenshot 5:** `kubectl get svc` showing frontend **NodePort 30080**.

Then open the Kubernetes app:

1. Click **PORTS**.
2. Find port **30080**.
3. Click **Open in Browser**.

📸 **Screenshot 6:** app running from Kubernetes with papers loaded.

Explanation for the report/viva: your Mac could not install Docker because it
is administrator-locked, so the same Docker/Kubernetes commands were run in a
GitHub Codespace. Inside that cloud Linux environment the app is reachable at
`localhost:30080`; Codespaces forwards that port to a browser link. The
Kubernetes Service is still a real NodePort Service on 30080.

If `run-kubernetes.sh` changed the username in `k8s/` and that change is not
committed yet:

```bash
git add k8s
git commit -m "Set Docker Hub username in Kubernetes manifests"
git push
```

Wait for the new Actions run to go green and use the latest green screenshot.

## Step 9 - Report and final zip

1. Put your screenshots in the `screenshots/` folder.
2. Open `report/DevOps-Final-Lab-Report.docx`.
3. Fill **Student Name**, **Reg. No**, and **Section** on page 1.
4. Replace every **[INSERT SCREENSHOT]** placeholder with your real screenshots.
5. Keep the cloud-execution note in the report; it explains why Codespaces/kind
   were used instead of Docker Desktop on the locked Mac.
6. Zip the whole project folder.
7. Rename the zip to your registration number, for example `FA23-BSE-093.zip`.
8. Before submitting, open the zip and confirm it contains source code,
   Dockerfiles, `docker-compose.yml`, `.github/workflows/ci-cd.yml`, `k8s/`,
   `selenium/`, screenshots, and the report.
9. Confirm the zip does **not** contain your Docker Hub token or password.

## Step 10 - Stop cloud resources

After screenshots and submission:

```bash
bash cloud/stop-all.sh
```

Then go to `github.com/codespaces`, open the `...` menu for the Codespace,
and choose **Stop codespace**. Delete it after the exam/viva if you no longer
need it, to save free storage.

## Troubleshooting

- **Actions red at Docker Hub login:** secret names must be exactly
  `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN`; token needs Read & Write.
- **ImagePullBackOff:** username in `k8s/` does not match Docker Hub, images
  were not pushed, or repositories are private. Run
  `bash cloud/set-dockerhub-username.sh YOUR_DOCKERHUB_USERNAME`, commit, push,
  and wait for Actions.
- **Pods Pending:** wait 2-3 minutes, then
  `kubectl describe pods -n elite-exam-prep`. A 4-core Codespace is smoother.
- **Port 8080 or 30080 missing:** PORTS tab -> **Add Port** -> type the port ->
  Enter -> Open in Browser.
- **Docker daemon error after rebuild:** wait one minute, run `docker ps`
  again. If still broken, create a fresh Codespace from the repo; the
  `.devcontainer` config is already committed.
- **Codespaces unavailable/quota finished:** GitHub Actions still proves
  Compose, Selenium, image push and kind deployment in its logs/artifacts.
  Use those screenshots and tell Bob exactly which step is blocked.
