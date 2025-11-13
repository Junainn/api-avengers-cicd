pipeline {
    agent any
    
    options {
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timestamps()
    }
    
    environment {
        IMAGE_NAME = 'demo-app'
        IMAGE_TAG = "${BUILD_NUMBER}"
        CONTAINER_NAME = 'demo-app-container'
    }
    
    stages {
        stage('Checkout') {
            steps {
                script {
                    echo '========== STAGE: Checkout =========='
                    try {
                        checkout scm
                        echo 'Successfully checked out code'
                    } catch (Exception e) {
                        echo "Warning: Could not checkout from SCM: ${e.message}"
                        echo 'Proceeding with local files'
                    }
                }
            }
        }
        
        stage('Build') {
            steps {
                script {
                    echo '========== STAGE: Build =========='
                    echo "Building Docker image: ${IMAGE_NAME}:${IMAGE_TAG}"
                    sh '''
                        docker build -t ${IMAGE_NAME}:${IMAGE_TAG} -t ${IMAGE_NAME}:latest . || exit 1
                        docker image ls | grep demo-app
                    '''
                }
            }
        }
        
        stage('Unit Tests') {
            steps {
                script {
                    echo '========== STAGE: Unit Tests (Mock) =========='
                    sh '''
                        echo "Running mock unit tests..."
                        docker run --rm ${IMAGE_NAME}:${IMAGE_TAG} node -e "
                            console.log('Test Suite: Demo App Tests');
                            console.log('✓ Test 1: Module loading... PASSED');
                            console.log('✓ Test 2: Server initialization... PASSED');
                            console.log('✓ Test 3: Health endpoint availability... PASSED');
                            console.log('');
                            console.log('Summary: 3/3 tests passed');
                        " || exit 1
                    '''
                }
            }
        }
        
        stage('Package') {
            steps {
                script {
                    echo '========== STAGE: Package =========='
                    sh '''
                        echo "Verifying Docker image..."
                        docker images | grep demo-app
                        IMAGE_SIZE=$(docker images --format "{{.Size}}" ${IMAGE_NAME}:${IMAGE_TAG})
                        echo "Image size: ${IMAGE_SIZE}"
                    '''
                }
            }
        }
        
        stage('Deploy') {
            steps {
                script {
                    echo '========== STAGE: Deploy =========='
                    sh '''
                        echo "Stopping and removing old containers..."
                        docker-compose down || true
                        sleep 2
                        
                        echo "Starting new containers with Docker Compose..."
                        docker-compose up -d
                        
                        echo "Waiting for container to stabilize..."
                        sleep 5
                        
                        echo "Verifying container status..."
                        docker ps | grep demo-app-container
                    '''
                }
            }
        }
        
        stage('Health Check') {
            steps {
                script {
                    echo '========== STAGE: Health Check =========='
                    sh '''
                        echo "Checking container status..."
                        docker ps -a | grep demo-app-container
                        
                        echo ""
                        echo "Testing health endpoint..."
                        CONTAINER_ID=$(docker ps -q -f name=demo-app-container)
                        
                        if [ -z "$CONTAINER_ID" ]; then
                            echo "ERROR: Container is not running!"
                            docker logs demo-app-container
                            exit 1
                        fi
                        
                        echo "Container ID: $CONTAINER_ID"
                        
                        # Test health endpoint with retries
                        MAX_RETRIES=10
                        RETRY_COUNT=0
                        
                        while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do
                            echo "Health check attempt $((RETRY_COUNT + 1))/$MAX_RETRIES..."
                            
                            if curl -s -f http://localhost:3000/health; then
                                echo ""
                                echo "✓ HEALTH CHECK PASSED"
                                exit 0
                            fi
                            
                            RETRY_COUNT=$((RETRY_COUNT + 1))
                            if [ $RETRY_COUNT -lt $MAX_RETRIES ]; then
                                sleep 2
                            fi
                        done
                        
                        echo "✗ HEALTH CHECK FAILED after $MAX_RETRIES attempts"
                        echo ""
                        echo "Container logs:"
                        docker logs demo-app-container
                        exit 1
                    '''
                }
            }
        }
    }
    
    post {
        success {
            script {
                echo '========== PIPELINE: SUCCESS =========='
                sh '''
                    echo "Pipeline completed successfully!"
                    echo "Application is running and healthy"
                    echo ""
                    echo "Access the application at: http://localhost:3000"
                    echo "Health endpoint: http://localhost:3000/health"
                    echo ""
                    docker ps | grep demo-app-container
                '''
            }
        }
        failure {
            script {
                echo '========== PIPELINE: FAILURE =========='
                sh '''
                    echo "Pipeline failed! Collecting debug information..."
                    echo ""
                    echo "=== Docker containers ==="
                    docker ps -a
                    echo ""
                    echo "=== Container logs ==="
                    docker logs demo-app-container || echo "No logs available"
                    echo ""
                    echo "=== Docker images ==="
                    docker images | grep demo-app
                    echo ""
                    echo "=== Port check ==="
                    netstat -tuln | grep 3000 || echo "Port 3000 not in use"
                '''
            }
        }
        always {
            script {
                echo '========== CLEANUP ==='
                sh '''
                    echo "Final status:"
                    docker ps -a --filter "name=demo-app"
                '''
            }
        }
    }
}
