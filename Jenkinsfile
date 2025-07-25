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
                        // Create capabilities file securely
                        sh """
                        echo "Creating capabilities file..."
                        cat > capabilities.json <<EOF
                        {
                            "platformName": "android",
                            "deviceName": "Samsung Galaxy S24 Ultra",
                            "platformVersion": "14.0",
                            "app": "${env.BROWSERSTACK_APP_ID_ANDROID}",
                            "automationName": "UiAutomator2",
                            "autoGrantPermissions": true,
                            "browserstack.user": "${env.BS_USERNAME}",
                            "browserstack.key": "${env.BS_ACCESS_KEY}",
                            "bstack:options": {
                                "projectName": "${env.PROJECT_NAME}",
                                "buildName": "${env.BUILD_NAME}",
                                "sessionName": "${env.TEST_SESSION_NAME}",
                                "debug": true,
                                "networkLogs": true,
                                "appiumLogs": true
                            }
                        }
                        EOF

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