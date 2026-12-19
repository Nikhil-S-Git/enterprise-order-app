pipeline {
    agent { label 'Agent1' }

    environment {
        DOCKER_REPO = 'nikhildocker2002/order-app'
        IMAGE_TAG   = "${env.BUILD_NUMBER}"
        FULL_IMAGE  = "${DOCKER_REPO}:${IMAGE_TAG}"
    }

    stages {
        stage('SCM Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build & Tag Image') {
            steps {
                sh "docker build -t ${FULL_IMAGE} ."
            }
        }

        stage('Security Scan (Trivy)') {
            steps {
                // Scans for CRITICAL vulnerabilities; --ignore-unfixed skips CVEs with no patch yet
                sh "trivy image --severity CRITICAL --ignore-unfixed --exit-code 0 ${FULL_IMAGE}"
            }
        }

        stage('Login to Docker Hub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-creds',
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS'
                )]) {
                    sh 'echo "$DOCKER_PASS" | docker login -u "$DOCKER_USER" --password-stdin'
                }
            }
        }

        stage('Push to Docker Hub') {
            steps {
                sh "docker push ${FULL_IMAGE}"
            }
        }
    }

    post {
        always {
            sh "docker rmi ${FULL_IMAGE} || true"
            sh 'docker logout || true'
        }
    }
}
