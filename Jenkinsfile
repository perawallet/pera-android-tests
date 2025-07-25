// Define a Declarative Pipeline
pipeline {
    agent any

    environment {
        // Your BrowserStack App ID (already uploaded)
        BROWSERSTACK_APP_ID_ANDROID = "bs://022fbabc7c692f2ccd73287a74029255d431e988b" // Ensure this is correct and updated if you re-upload
        PROJECT_NAME = "Pera Algo Wallet Android"
        BUILD_NAME = "Automation Build ${BUILD_NUMBER}" // Jenkins provides BUILD_NUMBER
        TEST_SESSION_NAME = "Android Tests ${BUILD_ID}"   // Jenkins provides BUILD_ID
        // PYTHON_PATH is handled within the script block now for better scope management
    }

    stages {
        stage('Checkout Code') {
            steps {
                // Using 'checkout scm' is generally cleaner and relies on your job configuration
                // for the Git repository details and credentials.
                checkout scm
            }
        }

        stage('Setup Environment') {
            steps {
                script {
                    sh """
                    echo "Setting up Python environment..."
                    # Install dependencies from requirements.txt
                    # Using --user for user-specific installation, which is common on shared Jenkins agents.
                    python3 -m pip install --user -r requirements.txt
                    # Upgrade browserstack-sdk to ensure you have the latest version
                    python3 -m pip install --user --upgrade browserstack-sdk

                    echo "Verifying installation..."
                    # Add user's Python bin directory to PATH for the current shell session
                    # This is crucial for 'browserstack-sdk' command to be found.
                    export PATH=\$PATH:\$(python3 -m site --user-base)/bin

                    # Verify browserstack-sdk is in PATH and executable
                    which browserstack-sdk || { echo "BrowserStack SDK installation failed or not found in PATH!"; exit 1; }
                    browserstack-sdk --version || { echo "BrowserStack SDK verification failed!"; exit 1; }
                    """
                }
            }
        }

        stage('Run Tests') {
            steps {
                script {
                    // FIX: Retrieve credentials using temporary variable names (BS_USER, BS_KEY)
                    // This avoids the "insecure Groovy string interpolation" warning.
                    // You MUST ensure 'browserstack-creds-android' is a Jenkins credential
                    // of type "Username with password".
                    // Username field should contain your BrowserStack Username.
                    // Password field should contain your BrowserStack Access Key.
                    withCredentials([usernamePassword(
                        credentialsId: 'browserstack-creds-android',
                        usernameVariable: 'BS_USER', // Temporary variable for username
                        passwordVariable: 'BS_KEY'    // Temporary variable for access key
                    )]) {
                        // Create the capabilities.json file.
                        // browserstack.user and browserstack.key are NOT included here,
                        // as the SDK expects them as environment variables.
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

                        // Execute tests with proper environment
                        // 'set -ex' will make the script exit immediately on any command failure
                        // and echo commands before executing them, which is great for debugging.
                        // We pass the credentials as environment variables directly to this 'sh' command.
                        sh(script: """
                            set -ex # Exit immediately if a command exits with a non-zero status. Echo commands.

                            echo "Starting test execution with BrowserStack..."
                            echo "Current directory: \$(pwd)"
                            echo "Files in directory:"
                            ls -la
                            echo "Contents of capabilities.json:"
                            cat capabilities.json

                            # Ensure the user's Python bin directory is in PATH for browserstack-sdk
                            export PATH=\$PATH:\$(python3 -m site --user-base)/bin

                            # Print environment variables to confirm they are set for the shell
                            echo "--- Environment Variables for BrowserStack SDK ---"
                            env | grep BROWSERSTACK_ || true # Print BS env vars, don't fail if none
                            echo "------------------------------------------------"

                            mkdir -p test-results || true # Ensure directory exists, don't fail if it does

                            # Run the BrowserStack SDK command.
                            # The SDK will now automatically pick up BROWSERSTACK_USERNAME and BROWSERSTACK_ACCESS_KEY
                            # from the environment variables explicitly set for this 'sh' step.
                            browserstack-sdk robot \\
                                --variablefile capabilities.json \\
                                --outputdir test-results \\
                                --exclude mnemonic \\
                                --exclude ExcludeFromCI \\
                                --loglevel TRACE \\
                                Tests/ # Ensure this path 'Tests/' is correct for your Robot Framework test suite

                            echo "Test execution completed."
                        """, env: [
                            "BROWSERSTACK_USERNAME=${BS_USER}", // Pass the secret username to the shell's environment
                            "BROWSERSTACK_ACCESS_KEY=${BS_KEY}"  // Pass the secret access key to the shell's environment
                        ])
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
                // The 'robot' step will fail if output.xml doesn't exist.
                // Only run it if the file is present.
                if (fileExists("test-results/output.xml")) {
                    echo "Publishing Robot Framework reports..."
                    robot outputPath: "test-results/output.xml"
                } else {
                    echo "WARNING: test-results/output.xml was not found. Robot Framework reports will not be published."
                }

                // Archive all relevant test artifacts (logs, capabilities.json, etc.)
                // Use allowEmptyArchive: true to prevent build failure if some patterns don't match
                archiveArtifacts artifacts: 'test-results/**/*', allowEmptyArchive: true
                archiveArtifacts artifacts: 'capabilities.json', allowEmptyArchive: true


                // Cleanup
                sh 'rm -f capabilities.json || true'
            }
        }
    }
}