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
                sh '''
                pip3 install -r requirements.txt
                '''
            }
        }

        stage('Run Tests') {
            steps {
                script {
                    // Manually get BrowserStack credentials
                    withCredentials([[
                        $class: 'BrowserStackCredentialsBinding',
                        credentialsId: 'browserstack-creds-android',
                        usernameVariable: 'BS_USERNAME',
                        accesskeyVariable: 'BS_ACCESS_KEY'
                    ]]) {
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
                                "sessionName": "${env.TEST_SESSION_NAME_PREFIX} (${env.BUILD_ID})"
                            ]
                        ]

                        // Write capabilities to file
                        writeJSON file: 'capabilities.json', json: ANDROID_CAPABILITIES

                        // Execute tests with debug logging
                        sh '''
                        echo "Starting test execution with BrowserStack..."
                        echo "Using credentials for user: ${BS_USERNAME}"
                        echo "Using app: ${BROWSERSTACK_APP_ID_ANDROID}"

                        browserstack-sdk robot \
                            --variablefile capabilities.json \
                            --outputdir test-results \
                            --exclude mnemonic \
                            --exclude ExcludeFromCI \
                            --loglevel DEBUG \
                            Tests/

                        echo "Test execution completed. Results:"
                        ls -la test-results/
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

                // Debug output
                sh """
                echo "Checking for test results..."
                ls -la ${testResultsDir} || echo "Test results directory not found"
                """

                // Check if results exist
                if (fileExists(outputFile)) {
                    echo "Publishing test results"
                    robot outputPath: outputFile
                    archiveArtifacts artifacts: "${testResultsDir}/**/*", fingerprint: true
                } else {
                    echo "WARNING: No test results found"
                    // Archive any available logs
                    archiveArtifacts artifacts: '**/*.log,**/*.html,capabilities.json', allowEmptyArchive: true
                }

                // Cleanup
                sh 'rm -f capabilities.json || true'
            }
        }
    }
}