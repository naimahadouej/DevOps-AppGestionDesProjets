pipeline {
    agent any

    environment {
        REGISTRY_USER = 'naimahadouej'
        IMAGE         = "${REGISTRY_USER}/backend-app:latest"
        DOCKER_CREDS  = credentials('dockerhub-creds')
        NETWORK       = 'devops-net'
    }

    stages {
        stage('Checkout') {
            steps { checkout scm }
        }

        stage('Build Maven') {
            steps {
                dir('backend') {
                    sh 'chmod +x mvnw'
                    sh './mvnw -B clean package -DskipTests'
                }
            }
        }

        stage('Test Maven') {
            steps {
                dir('backend') {
                    sh './mvnw -B test'
                }
            }
        }

        stage('Docker Build') {
            steps {
                dir('backend') {
                    sh 'docker build -t backend-app:latest .'
                    sh 'docker tag backend-app:latest $IMAGE'
                }
            }
        }

        stage('Docker Push') {
            steps {
                sh 'echo "$DOCKER_CREDS_PSW" | docker login -u "$DOCKER_CREDS_USR" --password-stdin'
                sh 'docker push $IMAGE'
            }
        }

        stage('Deploy MySQL') {
            steps {
                sh 'docker network create $NETWORK || true'
                sh 'docker rm -f mysql || true'
                sh '''
                    docker run -d --name mysql --network $NETWORK \
                      -e MYSQL_ROOT_PASSWORD=root \
                      -e MYSQL_DATABASE=test_db \
                      mysql:8.0
                '''
                sh '''
                    for i in $(seq 1 30); do
                      docker exec mysql mysqladmin ping -h localhost -proot --silent && break
                      sleep 2
                    done
                '''
            }
        }

        stage('Deploy Backend') {
            steps {
                sh 'docker stop backend-app || true'
                sh 'docker rm backend-app || true'
                sh 'docker pull $IMAGE'
                sh '''
                    docker run -d --name backend-app --network $NETWORK -p 9091:9090 \
                      -e SPRING_DATASOURCE_URL="jdbc:mysql://mysql:3306/test_db?createDatabaseIfNotExist=true" \
                      -e SPRING_DATASOURCE_USERNAME=root \
                      -e SPRING_DATASOURCE_PASSWORD=root \
                      $IMAGE
                '''
            }
        }

        stage('Verify') {
            steps {
                sh 'sleep 20'
                sh 'docker ps'
                sh 'docker logs backend-app'
            }
        }
    }

    post {
        always { sh 'docker logout || true' }
    }
}