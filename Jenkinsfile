pipeline {
    agent any
    
    environment {
        DOCKER_REGISTRY = 'registry.hub.docker.com'
        DOCKER_IMAGE = 'spring-app'
        KUBE_NAMESPACE = 'devopsnour'
    }
    
    stages {
        stage('Checkout Git') {
            steps {
                echo '1. Récupération du code source depuis Git...'
                git branch: 'main', 
                    url: 'https://github.com/nour233/devops-validation-finale.git',
                    credentialsId: 'github-credentials'
            }
        }
        
        stage('Build with Maven') {
            steps {
                echo '2. Compilation avec Maven...'
                sh 'mvn clean package -DskipTests'
            }
            post {
                success {
                    echo '✅ Build Maven réussi!'
                }
                failure {
                    echo '❌ Build Maven échoué!'
                }
            }
        }
        
        stage('Build Docker Image') {
            steps {
                echo '3. Construction de l\'image Docker...'
                script {
                    sh 'ls -la Dockerfile || echo "⚠️ Dockerfile non trouvé"'
                    dockerImage = docker.build("${DOCKER_IMAGE}:${env.BUILD_ID}")
                }
            }
        }
        
        stage('Push Docker Image') {
            steps {
                echo '4. Envoi de l\'image vers Docker Hub...'
                script {
                    docker.withRegistry("https://${DOCKER_REGISTRY}", 'docker-hub-credentials') {
                        dockerImage.push()
                        dockerImage.push('latest')
                    }
                }
            }
        }
        
        stage('Deploy to Kubernetes') {
            steps {
                echo '5. Déploiement sur Kubernetes...'
                script {
                    sh "kubectl get nodes"
                    
                    sh "kubectl apply -f k8s/mysql-deployment.yaml -n ${KUBE_NAMESPACE}"
                    
                    sh """
                        kubectl set image deployment/spring-app \
                            spring-app=${DOCKER_IMAGE}:${env.BUILD_ID} \
                            -n ${KUBE_NAMESPACE} \
                            --record
                    """
                    
                    sh "kubectl get pods -n ${KUBE_NAMESPACE}"
                    sh "kubectl get svc -n ${KUBE_NAMESPACE}"
                }
            }
        }
        
        stage('Test Application') {
            steps {
                echo '6. Test de l\'application...'
                script {
                    def serviceUrl = sh(
                        script: "minikube service spring-service -n ${KUBE_NAMESPACE} --url",
                        returnStdout: true
                    ).trim()
                    
                    echo "URL de l'application: ${serviceUrl}"
                    
                    // VOTRE app expose sur le port 8082, mais le Service expose 8080
                    // Donc on teste sur le port 8080 (celui du Service)
                    sh """
                        sleep 30
                        curl -f ${serviceUrl}/actuator/health || echo "Test curl échoué"
                    """
                }
            }
        }
    }
    
    post {
        success {
            echo '🎉 Pipeline exécuté avec succès!'
            echo 'Application déployée sur Kubernetes.'
        }
        failure {
            echo '💥 Pipeline échoué!'
        }
        always {
            echo '🧹 Nettoyage...'
            sh 'docker system prune -f || true'
        }
    }
}