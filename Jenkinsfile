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
                    usernameVariable: 'BROWSERSTACK_USERNAME',
                    passwordVariable: 'BROWSERSTACK_ACCESS_KEY'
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
                                "userName": env.BROWSERSTACK_USERNAME,
                                "accessKey": env.BROWSERSTACK_ACCESS_KEY,
                                "projectName": env.PROJECT_NAME,
                                "buildName": env.BUILD_NAME,
                                "sessionName": "${env.TEST_SESSION_NAME_PREFIX} (${env.BUILD_ID})"
                            ]
                        ]

                        // Write capabilities to file
                        writeJSON file: 'capabilities.json', json: ANDROID_CAPABILITIES

                        // Execute tests
                        sh '''
                        browserstack-sdk robot \
                            --variablefile capabilities.json \
                            --outputdir test-results \
                            --exclude mnemonic \
                            --exclude ExcludeFromCI \
                            Tests/
                        '''
                    }
                }
            }
        }
    }

    post {
        always {
            // Use the implicit agent context instead of node{}
            script {
                // Publish test results
                robot outputPath: 'test-results/output.xml'

                // Cleanup
                sh 'rm -f capabilities.json'

                // Optional: Archive artifacts
                archiveArtifacts artifacts: 'test-results/**/*'
            }
        }
    }
}