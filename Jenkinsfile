pipeline {
    agent any

    environment {
        BROWSERSTACK_APP_ID_ANDROID = "bs://022fbabc7c692f2ccd73287a7402925d431e988b"
        PROJECT_NAME = "Pera Algo Wallet Android"
        BUILD_NAME = "Build ${BUILD_NUMBER}"
    }

    stages {
        stage('Run Tests') {
            steps {
                script {
                    // Use BrowserStack credential binding
                    withCredentials([browserStackCredentials(
                        credentialsId: 'browserstack-creds-android',
                        accessKeyVariable: 'BS_ACCESS_KEY',
                        usernameVariable: 'BS_USERNAME'
                    )]) {
                        sh '''
                        echo "Starting tests with BrowserStack..."
                        echo "Username: ${BS_USERNAME}"
                        echo "Access Key: ${BS_ACCESS_KEY}"

                        mkdir -p test-results
                        browserstack-sdk robot \
                            --variablefile capabilities.json \
                            --outputdir test-results \
                            Tests/
                        '''
                    }
                }
            }
        }
    }

    post {
        always {
            script {
                if (fileExists('test-results/output.xml')) {
                    robot outputPath: 'test-results/output.xml'
                    archiveArtifacts artifacts: 'test-results/**/*'
                } else {
                    echo "WARNING: No test results found"
                    archiveArtifacts artifacts: '**/*.log', allowEmptyArchive: true
                }
            }
        }
    }
}