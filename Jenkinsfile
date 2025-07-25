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
                withCredentials([usernamePassword(
                    credentialsId: 'browserstack-creds-android',
                    usernameVariable: 'BS_USERNAME',
                    passwordVariable: 'BS_ACCESS_KEY'
                )]) {
                    script {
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

                        // Execute tests
                        sh '''
                        echo "Starting BrowserStack test execution..."
                        echo "Using App ID: ${BROWSERSTACK_APP_ID_ANDROID}"
                        browserstack-sdk robot \
                            --variablefile capabilities.json \
                            --outputdir test-results \
                            --exclude mnemonic \
                            --exclude ExcludeFromCI \
                            Tests/
                        echo "Test execution completed"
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
                def testResultsExist = fileExists 'test-results/output.xml'
                echo "Test results exist: ${testResultsExist}"

                if (testResultsExist) {
                    robot outputPath: 'test-results/output.xml'
                    archiveArtifacts artifacts: 'test-results/**/*', fingerprint: true
                } else {
                    error "No test results found at test-results/output.xml"
                }

                // Cleanup
                sh 'rm -f capabilities.json || true'
            }
        }
    }
}