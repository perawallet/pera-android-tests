// Define a Declarative Pipeline
pipeline {
    agent any

    environment {
        // Your BrowserStack App ID (already uploaded)
        BROWSERSTACK_APP_ID_ANDROID = "bs://022fbabc7c692f2ccd73287a74029255d431e988b" // Ensure this is correct and updated if you re-upload
        PROJECT_NAME = "Pera Algo Wallet Android"
        BUILD_NAME = "Automation Build ${BUILD_NUMBER}" // Jenkins provides BUILD_NUMBER
        TEST_SESSION_NAME = "Android Tests ${BUILD_ID}"   // Jenkins provides BUILD_ID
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
                    export PATH=\$PATH:\$(python3 -m site --user-base)/bin

                    which browserstack-sdk || { echo "BrowserStack SDK installation failed or not found in PATH!"; exit 1; }
                    browserstack-sdk --version || { echo "BrowserStack SDK verification failed!"; exit 1; }
                    """
                }
            }
        }

        stage('Run Tests') {
            steps {
                script {
                    // Retrieve credentials using temporary variable names (BS_USER, BS_KEY)
                    withCredentials([usernamePassword(
                        credentialsId: 'browserstack-creds-android',
                        usernameVariable: 'BS_USER',
                        passwordVariable: 'BS_KEY'
                    )]) {
                        // Create the capabilities.json file.
                        // browserstack.user and browserstack.key are NOT included here.
                        sh """
                        cat > capabilities.json <<EOL
{
    "platformName": "android",
    "deviceName": "Samsung Galaxy S24 Ultra",
    "platformVersion": "14.0",
    "app": "${env.BROWSERSTACK_APP_ID_ANDROID}",
    "automationName": "UiAutomator2",
    "autoGrantPermissions": true,
    "bstack:options": {
        "projectName": "${env.PROJECT_NAME}",
        "buildName": "${env.BUILD_NAME}",
        "sessionName": "${env.TEST_SESSION_NAME}",
        "debug": true,
        "networkLogs": true,
        "appiumLogs": true
    }
}
EOL
                        chmod 644 capabilities.json
                        """

                        // FIX: Directly export BROWSERSTACK_USERNAME and BROWSERSTACK_ACCESS_KEY
                        // within the shell script. This bypasses the 'env' parameter issue.
                        sh """
                            set -ex # Exit immediately if a command exits with a non-zero status. Echo commands.

                            export BROWSERSTACK_USERNAME="${BS_USER}" # Set env var for this shell
                            export BROWSERSTACK_ACCESS_KEY="${BS_KEY}" # Set env var for this shell

                            echo "Starting test execution with BrowserStack..."
                            echo "Current directory: \$(pwd)"
                            echo "Files in directory:"
                            ls -la
                            echo "Contents of capabilities.json:"
                            cat capabilities.json

                            # Print environment variables to confirm they are set for the shell
                            echo "--- Environment Variables for BrowserStack SDK ---"
                            env | grep BROWSERSTACK_ || true # Print BS env vars, don't fail if none
                            echo "------------------------------------------------"

                            # Ensure the user's Python bin directory is in PATH for browserstack-sdk
                            export PATH=\$PATH:\$(python3 -m site --user-base)/bin

                            mkdir -p test-results || true # Ensure directory exists, don't fail if it does

                            # Run the BrowserStack SDK command.
                            # The SDK will now pick up BROWSERSTACK_USERNAME and BROWSERSTACK_ACCESS_KEY
                            # from the environment variables exported directly in this shell.
                            browserstack-sdk robot \\
                                --variablefile capabilities.json \\
                                --outputdir test-results \\
                                --exclude mnemonic \\
                                --exclude ExcludeFromCI \\
                                --loglevel TRACE \\
                                Tests/ # Ensure this path 'Tests/' is correct for your Robot Framework test suite

                            echo "Test execution completed."
                        """
                    }
                }
            }
        }
    }

    post {
        always {
            script {
                echo "Collecting test artifacts..."
                sh 'ls -la test-results || echo "No test results directory found"'

                // Conditionally publish Robot Framework results.
                if (fileExists("test-results/output.xml")) {
                    echo "Publishing Robot Framework reports..."
                    robot outputPath: "test-results/output.xml"
                } else {
                    echo "WARNING: test-results/output.xml was not found. Robot Framework reports will not be published."
                }

                // Archive all relevant test artifacts (logs, capabilities.json, etc.)
                archiveArtifacts artifacts: 'test-results/**/*', allowEmptyArchive: true
                archiveArtifacts artifacts: 'capabilities.json', allowEmptyArchive: true


                // Cleanup
                sh 'rm -f capabilities.json || true'
            }
        }
    }
}