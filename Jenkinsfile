// Define a Declarative Pipeline
pipeline {
    agent any

    environment {
        // Your BrowserStack App ID (already uploaded)
        BROWSERSTACK_APP_ID_ANDROID = "bs://022fbabc7c692f2ccd73287a74029255d431e988b" // Ensure this is correct and updated if you re-upload
        PROJECT_NAME = "Pera Algo Wallet Android"
        BUILD_NAME = "Automation Build ${BUILD_NUMBER}" // Jenkins provides BUILD_NUMBER
        TEST_SESSION_NAME = "Android Tests ${BUILD_ID}"   // Jenkins provides BUILD_ID
        // PYTHON_PATH is better managed by ensuring it's in the PATH for sh commands,
        // or by using Jenkins's Python Tool configuration.
        // Removed PYTHON_PATH from here as it's not directly used as an env var in sh commands.
    }

    stages {
        stage('Checkout Code') {
            steps {
                // Using 'checkout scm' is generally cleaner and relies on your job configuration
                // for the Git repository details and credentials.
                // If you need explicit control, use the full 'checkout' block as discussed previously,
                // ensuring the 'credentialsId' matches a 'Username with password' type in Jenkins.
                checkout scm
            }
        }

        stage('Setup Environment') {
            steps {
                script {
                    sh """
                    echo "Setting up Python environment..."
                    # Use --break-system-packages or --user if you're on a system Python
                    # and don't want to use a virtual environment.
                    # --user installs packages to the user's home directory.
                    python3 -m pip install --user -r requirements.txt
                    python3 -m pip install --user --upgrade browserstack-sdk

                    echo "Verifying installation..."
                    # Add user's Python bin directory to PATH for the current shell session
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
                    // FIX 1: Use 'usernamePassword' credential type.
                    // You MUST ensure that 'browserstack-creds-android' is a Jenkins credential
                    // of type "Username with password".
                    // The Username field should contain your BrowserStack Username.
                    // The Password field should contain your BrowserStack Access Key.
                    withCredentials([usernamePassword(
                        credentialsId: 'browserstack-creds-android',
                        usernameVariable: 'BS_USERNAME', // This variable will hold the username
                        passwordVariable: 'BS_ACCESS_KEY' // This variable will hold the access key
                    )]) {
                        // FIX 2: Correct the capabilities.json structure for browserstack-sdk
                        // browserstack.user and browserstack.key should be top-level.
                        // bstack:options is also a top-level key.
                        sh """
                        cat > capabilities.json <<EOL
{
    "platformName": "android",
    "deviceName": "Samsung Galaxy S24 Ultra",
    "platformVersion": "14.0",
    "app": "${env.BROWSERSTACK_APP_ID_ANDROID}",
    "automationName": "UiAutomator2",
    "autoGrantPermissions": true,
    "browserstack.user": "${env.BS_USERNAME}",  // Corrected placement
    "browserstack.key": "${env.BS_ACCESS_KEY}", // Corrected placement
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
                        // Using 'set -ex' will make the script exit immediately on any command failure
                        // and echo commands before executing them, which is great for debugging.
                        sh """
                        set -ex # Exit immediately if a command exits with a non-zero status. Echo commands.

                        echo "Starting test execution with BrowserStack..."
                        echo "Current directory: \$(pwd)"
                        echo "Files in directory:"
                        ls -la
                        echo "Contents of capabilities.json:"
                        cat capabilities.json

                        # Ensure the user's Python bin directory is in PATH for browserstack-sdk
                        export PATH=\$PATH:\$(python3 -m site --user-base)/bin

                        mkdir -p test-results || true # Ensure directory exists, don't fail if it does

                        # Run the BrowserStack SDK command
                        browserstack-sdk robot \\
                            --variablefile capabilities.json \\
                            --outputdir test-results \\
                            --exclude mnemonic \\
                            --exclude ExcludeFromCI \\
                            --loglevel TRACE \\
                            Tests/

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

                // FIX 3: Conditionally publish Robot Framework results.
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