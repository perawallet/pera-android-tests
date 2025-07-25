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
                    // FIRST: Delete your existing BrowserStack credential
                    // THEN: Create new credential as "Username with password" type
                    withCredentials([usernamePassword(
                        credentialsId: 'browserstack-creds-android',
                        usernameVariable: 'BS_USERNAME',
                        passwordVariable: 'BS_ACCESS_KEY'
                    )]) {
                        sh '''
                        echo "Starting tests with BrowserStack..."
                        echo "Username: ${BS_USERNAME}"

                        mkdir -p test-results
                        browserstack-sdk robot \
                            --variablefile capabilities.json \
                            --outputdir test-results \
                            Tests/ || true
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