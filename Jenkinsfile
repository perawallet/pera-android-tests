pipeline {
    agent any

    environment {
        // BrowserStack Configuration
        BROWSERSTACK_URL = "https://hub-cloud.browserstack.com/wd/hub"
        BROWSERSTACK_UPLOAD_URL = "https://api-cloud.browserstack.com/app-automate/upload"
        BROWSERSTACK_APP_ID_ANDROID = "bs://022fbabc7c692f2ccd73287a7402925d431e988b"
        PROJECT_NAME = "Pera Algo Wallet Android"
        BUILD_NAME = "Automation Test CI Build #${BUILD_NUMBER}"
        TEST_SESSION_NAME_PREFIX = "Automated Pera Wallet Android Test"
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
                sh '''
                echo "Installing dependencies..."
                pip3 install --user -r requirements.txt
                pip3 install --user browserstack-sdk
                export PATH=$PATH:~/.local/bin
                which browserstack-sdk || echo "BrowserStack SDK not found!"
                '''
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
                        // Prepare Android capabilities
                        def ANDROID_CAPABILITIES = [
                            "platformName": "android",
                            "deviceName": "Samsung Galaxy S24 Ultra",
                            "platformVersion": "14.0",
                            "app": env.BROWSERSTACK_APP_ID_ANDROID,
                            "automationName": "UiAutomator2",
                            "autoGrantPermissions": true,
                            "bstack:options": [
                                "userName": env.BS_USERNAME,
                                "accessKey": env.BS_ACCESS_KEY,
                                "projectName": env.PROJECT_NAME,
                                "buildName": env.BUILD_NAME,
                                "sessionName": "${env.TEST_SESSION_NAME_PREFIX} (${env.BUILD_ID})",
                                "debug": true,
                                "networkLogs": true
                            ]
                        ]

                        // Write capabilities to file
                        writeJSON file: 'capabilities.json', json: ANDROID_CAPABILITIES

                        // Execute tests with error handling
                        sh '''
                        echo "Starting test execution with BrowserStack..."
                        echo "Using device: Samsung Galaxy S24 Ultra"

                        mkdir -p test-results
                        browserstack-sdk robot \
                            --variablefile capabilities.json \
                            --outputdir test-results \
                            --exclude mnemonic \
                            --exclude ExcludeFromCI \
                            --loglevel DEBUG \
                            Tests/ || echo "Tests failed with exit code $?"
                        '''
                    }
                }
            }
        }
    }

    post {
        always {
            script {
                // Verify and publish test results
                def testResultsDir = 'test-results'
                def outputFile = "${testResultsDir}/output.xml"

                sh """
                echo "Test artifacts:"
                ls -la ${testResultsDir} || echo "No test results directory"
                """

                if (fileExists(outputFile)) {
                    echo "Publishing test results"
                    robot outputPath: outputFile
                    archiveArtifacts artifacts: "${testResultsDir}/**/*", fingerprint: true
                } else {
                    echo "WARNING: No test results found"
                    archiveArtifacts artifacts: '**/*.log,**/*.html,capabilities.json', allowEmptyArchive: true
                }

                // Cleanup
                sh 'rm -f capabilities.json || true'
            }
        }
    }
}