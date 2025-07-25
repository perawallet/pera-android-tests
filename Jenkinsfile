pipeline {
    agent any

    environment {
        BROWSERSTACK_APP_ID_ANDROID = "bs://022fbabc7c692f2ccd73287a7402925d431e988b"
        PROJECT_NAME = "Pera Algo Wallet Android"
        BUILD_NAME = "Build ${BUILD_NUMBER}"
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

        stage('Install Dependencies') {
            steps {
                sh 'pip3 install -r requirements.txt'
            }
        }

        stage('Run Tests') {
            steps {
                script {
                    // Solution 1: Use BrowserStack credentials directly (preferred if you have the plugin)
                    // withCredentials([browserStackCredentials(accessKeyVariable: 'BS_ACCESS_KEY', usernameVariable: 'BS_USERNAME')]) {
                    // OR
                    // Solution 2: Convert to Standard Username/Password credentials in Jenkins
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

                        // Create test-results directory
                        sh 'mkdir -p test-results'

                        // Execute tests with proper error handling
                        try {
                            sh '''
                            echo "Starting test execution..."
                            echo "BrowserStack User: ${BS_USERNAME}"
                            echo "App ID: ${BROWSERSTACK_APP_ID_ANDROID}"

                            browserstack-sdk robot \
                                --variablefile capabilities.json \
                                --outputdir test-results \
                                --exclude mnemonic \
                                --exclude ExcludeFromCI \
                                --loglevel TRACE \
                                Tests/
                            '''
                        } catch (Exception e) {
                            echo "Test execution failed: ${e.toString()}"
                            // Continue to archive results even if tests fail
                        }
                    }
                }
            }
        }
    }

    post {
        always {
            script {
                // Archive results regardless of build status
                sh '''
                echo "Test results:"
                ls -la test-results/ || echo "No test results found"
                '''

                // Publish Robot Framework results if they exist
                robot outputPath: 'test-results/output.xml',
                    disableArchiveOutput: false,
                    passThreshold: 80,
                    unstableThreshold: 60

                // Archive all test artifacts
                archiveArtifacts artifacts: 'test-results/**/*,capabilities.json', allowEmptyArchive: true

                // Cleanup
                sh 'rm -f capabilities.json || true'
            }
        }
    }
}