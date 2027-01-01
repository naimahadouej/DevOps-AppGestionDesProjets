pipeline {
    agent any

    environment {
        REGISTRY_USER = 'naimahadouej'
        IMAGE         = "${REGISTRY_USER}/backend-app:latest"
        DOCKER_CREDS  = credentials('dockerhub-creds')
        FRONT_IMAGE   = "${REGISTRY_USER}/frontend-app:latest"
        NETWORK       = 'devops-net'
    }

    parameters {
        booleanParam(name: 'RUN_SONAR', defaultValue: false, description: 'Analyse SonarQube (backend + frontend)')
        string(name: 'SONAR_URL', defaultValue: 'http://localhost:9000', description: 'URL du serveur SonarQube')
    }

    triggers { githubPush() }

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

        stage('SonarQube (backend)') {
            when { expression { params.RUN_SONAR } }
            steps {
                dir('backend') {
                    withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
                        sh './mvnw -B org.sonarsource.scanner.maven:sonar-maven-plugin:sonar -Dsonar.host.url="$SONAR_URL" -Dsonar.token="$SONAR_TOKEN"'
                    }
                }
            }
        }

        stage('SonarQube (frontend)') {
            when { expression { params.RUN_SONAR } }
            steps {
                dir('frontend') {
                    withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
                        sh '''
                          docker run --rm --network host \
                            -e SONAR_HOST_URL="$SONAR_URL" \
                            -e SONAR_TOKEN="$SONAR_TOKEN" \
                            -v "$PWD:/usr/src" \
                            sonarsource/sonar-scanner-cli
                        '''
                    }
                }
            }
        }

        stage('Docker Build') {
            steps {
                dir('backend') {
                    sh 'docker build -t backend-app:latest .'
                    sh 'docker tag backend-app:latest $IMAGE'
                }
                sh 'docker build -t $FRONT_IMAGE frontend'
            }
        }

        stage('Docker Push') {
            steps {
                sh 'echo "$DOCKER_CREDS_PSW" | docker login -u "$DOCKER_CREDS_USR" --password-stdin'
                sh 'docker push $IMAGE'
                sh 'docker push $FRONT_IMAGE'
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
                      docker exec mysql mysqladmin ping -h 127.0.0.1 -proot --silent && break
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

        stage('Deploy Frontend') {
            steps {
                sh 'docker rm -f frontend-app || true'
                sh 'docker run -d --name frontend-app --network $NETWORK -p 4200:80 $FRONT_IMAGE'
            }
        }

        stage('Verify') {
            steps {
                sh 'sleep 20'
                sh 'docker ps'
                sh 'docker logs backend-app'
                sh 'for i in $(seq 1 30); do docker exec frontend-app wget -qO- http://127.0.0.1/api/entreprise/all && exit 0; sleep 3; done; exit 1'
            }
        }
    }

    post {
        always { sh 'docker logout || true' }
    }
}
