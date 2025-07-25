pipeline {
    agent any

    environment {
        // BrowserStack Configuration
        BROWSERSTACK_APP_ID_ANDROID = "bs://022fbabc7c692f2ccd73287a7402925d431e988b"
        PROJECT_NAME = "Pera Algo Wallet Android"
        BUILD_NAME = "Automation Build ${BUILD_NUMBER}"
        TEST_SESSION_NAME = "Android Tests ${BUILD_ID}"
        PYTHON_PATH = "/Users/anshoo/Library/Python/3.9/bin" // Adjust if needed
    }

    stages {
        stage('Checkout Code') {
            steps {
                checkout([
                    $class: 'GitSCM',
                    branches: [[name: '*/main']],
                    extensions: [],
                    userRemoteConfigs: [[
                        credentialsId: 'github-token',
                        url: 'git@github.com:perawallet/pera-android-test.git'
                    ]]
                ])
            }
        }

        stage('Setup Environment') {
            steps {
                script {
                    sh """
                    echo "Installing dependencies..."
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
                        // Prepare capabilities with proper credential structure
                        def capabilities = [
                            "platformName": "android",
                            "deviceName": "Samsung Galaxy S24 Ultra",
                            "platformVersion": "14.0",
                            "app": env.BROWSERSTACK_APP_ID_ANDROID,
                            "automationName": "UiAutomator2",
                            "autoGrantPermissions": true,

                            // Critical: BrowserStack credentials must be at root level
                            "browserstack.user": "${env.BS_USERNAME}",
                            "browserstack.key": "${env.BS_ACCESS_KEY}",

                            "bstack:options": [
                                "projectName": env.PROJECT_NAME,
                                "buildName": env.BUILD_NAME,
                                "sessionName": env.TEST_SESSION_NAME,
                                "debug": true,
                                "networkLogs": true,
                                "appiumLogs": true
                            ]
                        ]

                        // Write capabilities to file with proper permissions
                        writeJSON file: 'capabilities.json', json: capabilities
                        sh 'chmod 644 capabilities.json'

                        // Execute tests with proper error handling
                        sh """
                        echo "Starting test execution with BrowserStack..."
                        echo "Using BrowserStack username: ${env.BS_USERNAME}"

                        mkdir -p test-results
                        export PATH=\$PATH:${env.PYTHON_PATH}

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
                def testResultsDir = 'test-results'

                sh """
                echo "Collecting test artifacts..."
                ls -la ${testResultsDir} || echo "No test results directory found"
                """

                // Publish Robot Framework results if they exist
                if (fileExists("${testResultsDir}/output.xml")) {
                    robot outputPath: "${testResultsDir}/output.xml"
                    archiveArtifacts artifacts: "${testResultsDir}/**/*"
                } else {
                    echo "WARNING: No test results found at ${testResultsDir}/output.xml"
                    archiveArtifacts artifacts: '**/*.log,**/*.html,capabilities.json', allowEmptyArchive: true
                }

                // Cleanup
                sh 'rm -f capabilities.json || true'
            }
        }
    }
}