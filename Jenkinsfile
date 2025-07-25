pipeline {
    agent any

    environment {
        BROWSERSTACK_APP_ID_ANDROID = "bs://022fbabc7c692f2ccd73287a7402925d431e988b"
        PROJECT_NAME = "Pera Algo Wallet Android"
        BUILD_NAME = "Automation Build ${BUILD_NUMBER}"
        TEST_SESSION_NAME = "Android Tests ${BUILD_ID}"
        PYTHON_PATH = "/Users/anshoo/Library/Python/3.9/bin"
    }

    stages {
        stage('Checkout Code') {
            steps {
                checkout scm
            }
        }

        stage('Setup Environment') {
            steps {
                script {
                    sh """
                    echo "Setting up Python environment..."
                    python3 -m pip install --user -r requirements.txt
                    python3 -m pip install --user --upgrade browserstack-sdk

                    echo "Verifying installation..."
                    export PATH=\$PATH:${env.PYTHON_PATH}
                    which browserstack-sdk || { echo "BrowserStack SDK installation failed!"; exit 1; }
                    browserstack-sdk --version || { echo "BrowserStack SDK verification failed!"; exit 1; }
                    """
                }
            }
        }

        stage('Run Tests') {
            steps {
                script {
                    withCredentials([usernamePassword(
                        credentialsId: 'browserstack-creds-android',
                        usernameVariable: 'BS_USERNAME',
                        passwordVariable: 'BS_ACCESS_KEY'
                    )]) {
                        // Create capabilities file with direct echo commands to avoid interpolation
                        sh """
                        echo '{' > capabilities.json
                        echo '    "platformName": "android",' >> capabilities.json
                        echo '    "deviceName": "Samsung Galaxy S24 Ultra",' >> capabilities.json
                        echo '    "platformVersion": "14.0",' >> capabilities.json
                        echo '    "app": "${env.BROWSERSTACK_APP_ID_ANDROID}",' >> capabilities.json
                        echo '    "automationName": "UiAutomator2",' >> capabilities.json
                        echo '    "autoGrantPermissions": true,' >> capabilities.json
                        echo '    "browserstack.user": "'"\$BS_USERNAME"'",' >> capabilities.json
                        echo '    "browserstack.key": "'"\$BS_ACCESS_KEY"'",' >> capabilities.json
                        echo '    "bstack:options": {' >> capabilities.json
                        echo '        "projectName": "${env.PROJECT_NAME}",' >> capabilities.json
                        echo '        "buildName": "${env.BUILD_NAME}",' >> capabilities.json
                        echo '        "sessionName": "${env.TEST_SESSION_NAME}",' >> capabilities.json
                        echo '        "debug": true,' >> capabilities.json
                        echo '        "networkLogs": true,' >> capabilities.json
                        echo '        "appiumLogs": true' >> capabilities.json
                        echo '    }' >> capabilities.json
                        echo '}' >> capabilities.json

                        chmod 644 capabilities.json
                        """

                        // Execute tests with proper environment
                        sh """
                        echo "Starting test execution with BrowserStack..."
                        export PATH=\$PATH:${env.PYTHON_PATH}

                        mkdir -p test-results
                        set +e
                        browserstack-sdk robot \\
                            --variablefile capabilities.json \\
                            --outputdir test-results \\
                            --exclude mnemonic \\
                            --exclude ExcludeFromCI \\
                            --loglevel TRACE \\
                            Tests/
                        TEST_EXIT_CODE=\$?
                        set -e

                        echo "Test execution completed with exit code \$TEST_EXIT_CODE"

                        # Fail the build if tests failed
                        if [ \$TEST_EXIT_CODE -ne 0 ]; then
                            echo "Tests failed with exit code \$TEST_EXIT_CODE"
                            exit \$TEST_EXIT_CODE
                        fi
                        """
                    }
                }
            }
        }
    }

    post {
        always {
            script {
                // Archive all test artifacts
                sh """
                echo "Collecting test artifacts..."
                ls -la test-results || echo "No test results directory found"
                """

                // Publish Robot Framework results if they exist
                if (fileExists("test-results/output.xml")) {
                    robot outputPath: "test-results/output.xml"
                    archiveArtifacts artifacts: "test-results/**/*"
                } else {
                    echo "WARNING: No test results found at test-results/output.xml"
                    archiveArtifacts artifacts: '**/*.log,**/*.html,capabilities.json', allowEmptyArchive: true
                }

                // Cleanup
                sh 'rm -f capabilities.json || true'
            }
        }
    }
}