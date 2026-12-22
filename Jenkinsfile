// Alternative CI/CD pipeline (Section B) - Jenkins declarative pipeline
// Trigger: GitHub webhook on push / pull request (Poll SCM also works)
pipeline {
    agent any
    triggers { githubPush() }
    environment {
        DOCKERHUB_USER = credentials('dockerhub-username')
    }
    stages {
        stage('Checkout') {
            steps { checkout scm }
        }
        stage('Build Frontend + Backend') {
            steps {
                sh 'test -f frontend/index.html && echo Frontend build OK'
                sh 'cd backend && npm install'
            }
        }
        stage('Automated Tests') {
            steps { sh 'cd backend && npm test' }
        }
        stage('Docker Image Build') {
            steps {
                sh 'docker build -t $DOCKERHUB_USER/elite-frontend:latest ./frontend'
                sh 'docker build -t $DOCKERHUB_USER/elite-backend:latest ./backend'
                sh 'docker build -t $DOCKERHUB_USER/elite-database:latest ./database'
            }
        }
        stage('Push to Registry') {
            steps {
                withCredentials([string(credentialsId: 'dockerhub-token', variable: 'TOKEN')]) {
                    sh 'echo $TOKEN | docker login -u $DOCKERHUB_USER --password-stdin'
                    sh 'docker push $DOCKERHUB_USER/elite-frontend:latest'
                    sh 'docker push $DOCKERHUB_USER/elite-backend:latest'
                    sh 'docker push $DOCKERHUB_USER/elite-database:latest'
                }
            }
        }
        stage('Deploy to Kubernetes') {
            steps {
                sh 'kubectl apply -f k8s/'
                sh 'kubectl rollout status deployment/frontend -n elite-exam-prep'
                sh 'kubectl get pods -n elite-exam-prep'
                sh 'kubectl get svc -n elite-exam-prep'
            }
        }
    }
    post {
        success { echo 'Pipeline completed successfully' }
        failure { echo 'Pipeline failed - check stage logs' }
    }
}
