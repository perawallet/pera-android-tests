pipeline {
    agent any // Can run on Linux/Windows/macOS

    environment {
        BROWSERSTACK_USER = credentials('browserstack-creds-android').username
        BROWSERSTACK_KEY = credentials('browserstack-creds-android').password
        APP_ID = 'bs://022fbabc7c692f2ccd73287a7402925d431e988b'
    }

    stages {
        stage('Checkout Code') {
            steps {
                checkout ([
                    $class: 'GitSCM',
                    branches: [[name: '*/main']],
                    extensions: [],
                    userRemoteConfigs: [[
                        credentialsId: 'github-token', // or your SSH credential ID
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

        stage('Run Robot Framework Tests') {
            steps {
                script {
                    // Generate BrowserStack capabilities for Android
                    writeFile file: 'capabilities.json', text: """
                    {
                        "platformName": "Android",
                        "platformVersion": "14.0",
                        "deviceName": "Samsung Galaxy S24 Ultra",
                        "app": "${APP_ID}",
                        "automationName": "UiAutomator2",
                        "bstack:options": {
                            "userName": "${BROWSERSTACK_USER}",
                            "accessKey": "${BROWSERSTACK_KEY}",
                            "projectName": "Pera Algo Wallet Android",
                            "buildName": "Build ${BUILD_NUMBER}",
                            "sessionName": "Automated Pera Wallet Android Test"
                            "autoGrantPermissions": True
                        }
                    }
                    """

                    // Run tests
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

    post {
        always {
            // Publish Robot Framework reports
            robot outputPath: 'test-results/output.xml'

            // Clean up
            sh 'rm -f capabilities.json'
        }
    }
}