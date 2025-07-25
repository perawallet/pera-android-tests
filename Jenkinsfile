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
                    // Get BrowserStack credentials from Jenkins
                    def browserstackCreds = credentials('browserstack-creds-android')

                    // Prepare Android capabilities
                    def ANDROID_CAPABILITIES = [
                        "platformName": "android",
                        "deviceName": "Samsung Galaxy S24 Ultra",
                        "platformVersion": "14.0",
                        "app": env.BROWSERSTACK_APP_ID_ANDROID,
                        "automationName": "UiAutomator2",
                        "autoGrantPermissions": true,
                        "bstack:options": [
                            "userName": browserstackCreds.username,
                            "accessKey": browserstackCreds.password,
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
                    echo "Using device: Samsung Galaxy S24 Ultra"
                    browserstack-sdk robot \
                        --variablefile capabilities.json \
                        --outputdir test-results \
                        --exclude mnemonic \
                        --exclude ExcludeFromCI \
                        --loglevel DEBUG \
                        Tests/
                    echo "Test execution completed"
                    '''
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
                    echo "Publishing test results from ${outputFile}"
                    robot outputPath: outputFile
                    archiveArtifacts artifacts: "${testResultsDir}/**/*", fingerprint: true
                } else {
                    echo "WARNING: No test results found at ${outputFile}"
                    // Archive any other potentially useful files
                    archiveArtifacts artifacts: '**/log.html,**/report.html,**/capabilities.json', allowEmptyArchive: true
                }

                // Cleanup
                sh 'rm -f capabilities.json || true'
            }
        }
    }
}