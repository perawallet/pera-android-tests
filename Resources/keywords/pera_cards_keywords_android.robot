*** Settings ***
Library    AppiumLibrary
Library    CSVLibrary
Library    OperatingSystem
Library    String
Resource    ../../locators/android/onboarding_locators_android.robot
Resource    ../../locators/android/pera_cards_locators_android.robot
Resource    onboarding_keywords_android.robot

*** Variables ***



*** Keywords ***

Import an account on Android
    [Documentation]    Import an existing wallet via either 24 or 25 secure passphrases in the Pera Android
    [Arguments]    ${ACCOUNT_MNEMONIC}
    
    ${mnemonic_words}=    Split String    ${ACCOUNT_MNEMONIC}
    ${word_count}=    Get Length    ${mnemonic_words}
    # Log To Console    Mnemonic words: ${mnemonic_words}
    Log To Console    Word count: ${word_count}

    ${IMPORT_ACCOUNT_BUTTON_ON_APP_LAUNCH_ANDROID}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${Import_Account_Android}    timeout=90s
    ${IMPORT_WALLET_BUTTON_AFTER_PLUS_ICON_FROM_HOME_ANDROID}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${IMPORT_A_WALLET_BUTTON_ANDROID}    timeout=60s
    IF    ${IMPORT_ACCOUNT_BUTTON_ON_APP_LAUNCH_ANDROID}
        Click Element    ${Import_Account_Android}
    ELSE IF    ${IMPORT_WALLET_BUTTON_AFTER_PLUS_ICON_FROM_HOME_ANDROID}
        Click Element    ${IMPORT_A_WALLET_BUTTON_ANDROID}
    ELSE
        Fail    Neither Import Account nor Import Wallet button found on the page.
        
    END
    
    Wait Until Element Is Visible    ${Recover_Wallet_Android}    timeout=60s
    Click Element    ${Recover_Wallet_Android}

    Run Keyword If    ${word_count} == 24    Recover/Import 24 Words Universal Wallet Android    @{mnemonic_words}
    ...    ELSE IF    ${word_count} == 25    Recover/Import 25 Words ALGO25 Wallet Android    @{mnemonic_words}
    ...    ELSE    Fail    Invalid account mnemonic length. Expected 24 or 25 words, got: ${word_count}

    Wait Until Element Is Visible    ${Recover_Button_After_Passphare_Android}    timeout=60
    Click Element    ${Recover_Button_After_Passphare_Android}

    ${SELECT_ACCOUNT_ANDROID}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${SELECT_ALL_CHECK_BOX_ANDROID}    timeout=180s
    ${FINISH_ACCOUNT_ANDROID}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${FINISH_ACCOUNT_CREATION_BUTTON_AFTER_IMPORT_ANDROID}    timeout=90s
    IF    ${SELECT_ACCOUNT_ANDROID}
        Click Element    ${SELECT_ALL_CHECK_BOX_ANDROID}
        Wait Until Element Is Visible    ${CONTINUE_BUTTON_ANDROID}    timeout=60s
        Click Element    ${CONTINUE_BUTTON_ANDROID}
        Wait Until Element Is Visible    ${FINISH_ACCOUNT_BUTTON_ANDROID}    timeout=60s
        Click Element    ${FINISH_ACCOUNT_BUTTON_ANDROID}

        ${ALLOW_NOTIFICATION}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${ALLOW_NOTIFICATION_BUTTON_ANDROID}    timeout=90s
        ${NO_NOTIIFICATION_POP_UP}=    Run Keyword And Return Status     Page Should Not Contain Element    ${ALLOW_NOTIFICATION_BUTTON_ANDROID}    timeout=60s
        IF    ${ALLOW_NOTIFICATION}
            Click Element    ${ALLOW_NOTIFICATION_BUTTON_ANDROID}
            Log    Import Success
        ELSE IF    ${NO_NOTIIFICATION_POP_UP}
            Log    Wallet/Account Imported
        ELSE
            Fail    Notification pop up error  
        END

    ELSE IF    ${FINISH_ACCOUNT_ANDROID}
        Click Element    ${FINISH_ACCOUNT_CREATION_BUTTON_AFTER_IMPORT_ANDROID}
        
        ${ALLOW_NOTIFICATION}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${ALLOW_NOTIFICATION_BUTTON_ANDROID}    timeout=90s
        ${NO_NOTIIFICATION_POP_UP}=    Run Keyword And Return Status     Page Should Not Contain Element    ${ALLOW_NOTIFICATION_BUTTON_ANDROID}    timeout=60s
        IF    ${ALLOW_NOTIFICATION}
            Click Element    ${ALLOW_NOTIFICATION_BUTTON_ANDROID}
            Log    Import Success
        ELSE IF    ${NO_NOTIIFICATION_POP_UP}
            Log    Wallet/Account Imported
        ELSE
            Fail    Notification pop up error  
        END

    ELSE
        Fail    Neither Finish Account nor any other account to select fount after filling passphrases and clicking recover.
    END


Recover/Import 24 Words Universal Wallet Android
    [Arguments]    @{MNEMONIC_WORDS}

    Wait Until Element Is Visible    ${Universal_Account_Android}    timeout=60s
    Click Element    ${Universal_Account_Android}
    Wait Until Element Is Visible    ${Recover_Algorand_Wallet_Android}    timeout=60s
    Click Element    ${Recover_Algorand_Wallet_Android}
    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_Android}    timeout=30
    Input Text    ${Enter_Recovery_Passphrase1_Android}    ${MNEMONIC_WORDS}

Recover/Import 25 Words ALGO25 Wallet Android
    [Arguments]    @{MNEMONIC_WORDS}
    Wait Until Element Is Visible    ${Algo25_Account_Android}    timeout=60s
    Click Element    ${Algo25_Account_Android}
    Wait Until Element Is Visible    ${Recover_Algorand_Wallet_Android}    timeout=60s
    Click Element    ${Recover_Algorand_Wallet_Android}
    Wait Until Element Is Visible    ${Enter_Recovery_Passphrase1_Android}    timeout=30
    Input Text    ${Enter_Recovery_Passphrase1_Android}    ${MNEMONIC_WORDS}



Pera Cards - Validate Pera Cards screen Android
    [Arguments]    ${PERA_CARDS_MNEMONIC}
    
    Import an account on Android    ${PERA_CARDS_MNEMONIC}

    Change node to TestNet when user at home screen and already imported wallet
    
    Wait Until Element Is Visible    ${Menu_Button_ANDROID}    timeout=90s
    Click Element    ${Menu_Button_ANDROID}

    ${ADD_CARD}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${CREATE_PERA_CARD_BUTTON_ANDROID}    timeout=180s
    ${ALREADY_ACTIVATED_ADDED_CARD_}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${GO_TO_PERA_CARD_BUTTON_ANDROID}    timeout=90s
    IF    ${ADD_CARD}
        Click Element    ${CREATE_PERA_CARD_BUTTON_ANDROID}
        Wait Until Page Contains Element    ${NEXT_BUTTON_PERA_CARD_ANDROID}    timeout=90s
        Click Element    ${NEXT_BUTTON_PERA_CARD_ANDROID}
        Wait Until Page Contains Element    ${NEXT_BUTTON_PERA_CARD_ANDROID}    timeout=90s
        Click Element    ${NEXT_BUTTON_PERA_CARD_ANDROID}
        Wait Until Page Contains Element    ${GET_STARTED_PERA_CARD_ANDROID}    timeout=90s
        Click Element    ${GET_STARTED_PERA_CARD_ANDROID}
        
        # Scroll down to point number 9
        Swipe    ${530}    ${1914}    ${557}    ${718}
        Swipe    ${527}    ${1944}    ${541}    ${874}

        # Execute Script    mobile: scroll    strategy=-android uiautomator    selector=${POINT_9_ON_PRIVACY_POLICY_DISCLAIMER_PERA_CARD_ANDROID}            
        # Scroll Element Into View     ${I_AGREE_BUTTON_ON__PRIVACY_POLICY_DISCLAIMER_PERA_CARD_ANDROID}
        # Scroll Down    ${POINT_9_ON_PRIVACY_POLICY_DISCLAIMER_PERA_CARD_ANDROID}
        
        # Tap on the I Agree button
        @{finger} =    Create List    ${538}    ${2034}
        @{positions} =    Create List    ${finger}
        Tap With Positions    ${100}    ${positions}

        # Wait Until Page Contains Element    ${I_AGREE_BUTTON_ON__PRIVACY_POLICY_DISCLAIMER_PERA_CARD_ANDROID}    timeout=90s
        # Click Element    ${I_AGREE_BUTTON_ON__PRIVACY_POLICY_DISCLAIMER_PERA_CARD_ANDROID}
        
        Wait Until Element Is Visible    ${COUNTRY_LIST_DROPDOWN_ON_PERA_CARD_ANDROID}    timeout=90s
        Click Element    ${COUNTRY_LIST_DROPDOWN_ON_PERA_CARD_ANDROID}
        Wait Until Element Is Visible    ${INPUT_TEXT_COUNTRY_ON_PERA_CARD_ANDROID}    timeout=90
        Input Text    ${INPUT_TEXT_COUNTRY_ON_PERA_CARD_ANDROID}    New Zealand  
        
        # When are using the TESTNET network for testing purposes, so there will be preselected country New Zealand by default.
        Wait Until Page Contains Element    ${NEXT_BUTTON_PERA_CARD_ANDROID}    timeout=90s
        Click Element    ${NEXT_BUTTON_PERA_CARD_ANDROID}

        Wait Until Page Contains Element    ${SELECT_WALLET_TO_CONNECT_PERA_CARD_ANDROID}    timeout=90s
        Click Element    ${SELECT_WALLET_TO_CONNECT_PERA_CARD_ANDROID}
        Wait Until Element Is Visible    ${CONNECT_ACCOUNT_BUTTON_ANDROID}    timeout=90s
        Click Element    ${CONNECT_ACCOUNT_BUTTON_ANDROID}

        ${NOT_ENOUGH_ALGO_TO_CREATE_PERACARD}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${START_OVER_WHEN_NOT_ENOUGH_ALGO_TO_CREATE_PERA_CARD_ANDROID}    timeout=180s
        ${PROCEED_TO_CARD}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${PROCEED_BUTTON_PERA_ANDROID}    timeout=90s
        IF    ${NOT_ENOUGH_ALGO_TO_CREATE_PERACARD}
            Log To Console    Not enough ALGO to create Pera Card.
            Click Element    ${START_OVER_WHEN_NOT_ENOUGH_ALGO_TO_CREATE_PERA_CARD_ANDROID}
            Wait Until Page Contains Element    ${CROSS_BUTTON_ANDROID}    timeout=90s
            Click Element    ${CROSS_BUTTON_ANDROID}
            Wait Until Page Contains Element    ${Home_ANDROID}    timeout=90s
            Click Element    ${Home_ANDROID}
            Wait Until Page Contains Element    ${ALGO_ANDROID}    timeout=90s
            ${ALGO_IN_WALLET}    Get Text    ${ALGO_ANDROID}
            Log    Not enough ALGO to create Pera Card. ALGO:${ALGO_IN_WALLET}

        ELSE IF    ${PROCEED_TO_CARD}
            Click Element    ${PROCEED_BUTTON_PERA_ANDROID}
            Wait Until Page Contains Element    ${CONFIRM_BUTTON_PERACARD_REQUEST_ARBITRARY_DATA_ANDROID}    timeout=90s
            Click Element    ${CONFIRM_BUTTON_PERACARD_REQUEST_ARBITRARY_DATA_ANDROID}
            Wait Until Page Contains Element    ${PROCEED_BUTTON_PERA_ANDROID}    timeout=90s
            Click Element    ${PROCEED_BUTTON_PERA_ANDROID}
            Wait Until Page Contains Element    ${CLOSE_BUTTON_TRANSACTION_REQUEST_FAQ_ANDROID}    timeout=90s
            Click Element    ${CLOSE_BUTTON_TRANSACTION_REQUEST_FAQ_ANDROID}
            Wait Until Page Contains Element    ${CONFIRM_ALL_TRANSACTION_REQUEST_PERACARD_ANDROID}    timeout=90s
            Click Element    ${CONFIRM_ALL_TRANSACTION_REQUEST_PERACARD_ANDROID}
            Wait Until Page Contains Element    ${CREATE_PERA_CARD_BUTTON_AFTER_CONFIRMING_1ST_TRANSACTION_REQUEST_ANDROID}    timeout=90s
            Click Element    ${CREATE_PERA_CARD_BUTTON_AFTER_CONFIRMING_1ST_TRANSACTION_REQUEST_ANDROID}
            Wait Until Element Is Visible    ${CONFIRM_ALL_TRANSACTION_REQUEST_PERACARD_ANDROID}    timeout=90s
            Click Element    ${CONFIRM_ALL_TRANSACTION_REQUEST_PERACARD_ANDROID}
            Wait Until Page Contains Element    ${LOADER_ON_CREATING_YOUR_PERA_CARD_ANDROID}    timeout=90s
            Wait Until Page Contains Element    ${ACTIVATE_ACCOUNT_PROCEED_KYC_ANDROID}    timeout=90s
            Click Element    ${ACTIVATE_ACCOUNT_PROCEED_KYC_ANDROID}
            Wait Until Page Contains Element    ${NEXT_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${NEXT_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}
            Wait Until Page Contains Element    ${I_AGREE_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${I_AGREE_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}
            Wait Until Page Contains Element    ${INPUT_EMAIL_FIELD_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            ${Email}    Email Address
            ${Mobile Number}    NZ Mobile Number
            Input Text    ${INPUT_EMAIL_FIELD_IMMERSIVE_WEB_VIEW_ANDROID}    ${Email}
            Input Text    ${INPUT_MOBILE_NUMBER_FIELD_IMMERSIVE_WEB_VIEW_ANDROID}    ${Mobile Number}
            Wait Until Element Is Visible    ${NEXT_BUTTON_AFTER_EMAIL_AND_MOBILE_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${NEXT_BUTTON_AFTER_EMAIL_AND_MOBILE_IMMERSIVE_WEB_VIEW_ANDROID}
            Wait Until Page Contains Element    ${SELECT_ESTIMATED_MONTHLY_SPENDING_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${SELECT_ESTIMATED_MONTHLY_SPENDING_IMMERSIVE_WEB_VIEW_ANDROID}
            Wait Until Page Contains Element    ${RESIDENTIAL_ADDRESS_INPUT_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Input Text    ${RESIDENTIAL_ADDRESS_INPUT_IMMERSIVE_WEB_VIEW_ANDROID}    ${RESIDENTIAL_ADDRESS_IMMERSIVE_WEB_VIEW_ANDROID}
            Wait Until Page Contains Element    ${SELECT_ADDRESS_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${SELECT_ADDRESS_IMMERSIVE_WEB_VIEW_ANDROID}
            Wait Until Page Contains Element    ${NEXT_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${NEXT_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}
            Wait Until Page Contains Element    ${CONTINUE_BUTTON_ACCEPT_TERM_AND_CONDITION_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${CONTINUE_BUTTON_ACCEPT_TERM_AND_CONDITION_IMMERSIVE_WEB_VIEW_ANDROID}
            Scroll Down    ${I_AGREE_BUTTON_ON_PRIVACY_IMMERSIVE_WEB_VIEW_ANDROID}    
            Wait Until Page Contains Element    ${CHECK_BOX_ON_PRIVACY_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${CHECK_BOX_ON_PRIVACY_IMMERSIVE_WEB_VIEW_ANDROID}
            Wait Until Page Contains Element    ${I_AGREE_BUTTON_ON_PRIVACY_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${I_AGREE_BUTTON_ON_PRIVACY_IMMERSIVE_WEB_VIEW_ANDROID}
            Wait Until Page Contains Element    ${CHECK_BOX_1_ON_CONSENT_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Scroll Down    ${CONTINUE_ON_IMMERSIVE_WEB_VIEW_ANDROID}
            Click Element    ${CHECK_BOX_1_ON_CONSENT_IMMERSIVE_WEB_VIEW_ANDROID}
            Click Element    ${CHECK_BOX_2_ON_CONSENT_IMMERSIVE_WEB_VIEW_ANDROID}
            Click Element    ${CONTINUE_ON_IMMERSIVE_WEB_VIEW_ANDROID}
            Wait Until Element Is Visible    ${PASSPORT_UPLOAD_IMMERSIVE_WEB_VIEW_XPATH_ANDROID}    timeout=90s
            Click Element    ${PASSPORT_UPLOAD_IMMERSIVE_WEB_VIEW_XPATH_ANDROID}
            Wait Until Element Is Visible    ${CONTINUE_ON_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${CONTINUE_ON_IMMERSIVE_WEB_VIEW_ANDROID}
            Wait Until Page Contains Element    ${OK_BUTTON_TO_ACCESS_CAMERA_IMMERSIVE_WEB_VIEW_XPATH_ANDROID}    timeout=90s
            Click Element    ${OK_BUTTON_TO_ACCESS_CAMERA_IMMERSIVE_WEB_VIEW_XPATH_ANDROID}
            Wait Until Element Is Visible    ${ALLOW_BUTTON_TO_ACCESS_CAMERA_IMMERSIVE_WEB_VIEW_XPATH_ANDROID}    timeout=90s
            Click Element    ${ALLOW_BUTTON_TO_ACCESS_CAMERA_IMMERSIVE_WEB_VIEW_XPATH_ANDROID}
            Wait Until Element Is Visible    ${CAMERA_CAPTURE_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${CAMERA_CAPTURE_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}
            Wait Until Element Is Visible    ${CONTINUE_ON_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${CONTINUE_ON_IMMERSIVE_WEB_VIEW_ANDROID}
            Page Should Contain Element    ${INSPECTING_LOADER_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Wait Until Element Is Visible    ${CONTINUE_ON_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${CONTINUE_ON_IMMERSIVE_WEB_VIEW_ANDROID}
            Wait Until Page Contains Element    ${CONTINUE_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${CONTINUE_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}
            Wait Until Element Is Visible    ${CAMERA_CAPTURE_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${CAMERA_CAPTURE_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}
            Wait Until Element Is Visible    ${CONTINUE_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${CONTINUE_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}
            Wait Until Page Contains Element    ${RETRIEVING_IDV_RESULT_LOADER_IMMERSIVE_WEB_VIEW_ANDROID}    timeout=90s
            Click Element    ${RETRIEVING_IDV_RESULT_LOADER_IMMERSIVE_WEB_VIEW_ANDROID}
            Capture Page Screenshot
            Log    Pera Card created & activated successfully

        ELSE
            Fail    Pera Card creation operation failed.
        END

    ELSE IF    ${ALREADY_ACTIVATED_ADDED_CARD_}
        Click Element    ${GO_TO_PERA_CARD_BUTTON_ANDROID}

        Wait Until Page Contains Element    ${SIGN_IN_BUTTON_PERA_CARD_ANDROID}    timeout=90s
        Click Element    ${SIGN_IN_BUTTON_PERA_CARD_ANDROID}
        Wait Until Page Contains Element    ${CONFIRM_BUTTON_ON_PERACARD_ANDROID}    timeout=120
        Click Element    ${CONFIRM_BUTTON_ON_PERACARD_ANDROID}

    ELSE
        Fail    Pera Card operation failed.
    END

NZ Mobile Number
    [Documentation]    Generates 9-digit NZ mobile number
    ${prefixes}=    Create List    21    22    27    28    29
    ${prefix}=    Evaluate    random.choice(${prefixes})
    ${suffix}=    Generate Random String    7    [NUMBERS]
    ${mobile}=    Set Variable    ${prefix}${suffix}
    RETURN    ${mobile}

Email Address
    [Documentation]    Generates random email address with common NZ email domains
    ${first_part}=    Generate Random String    8    [LOWER]
    ${domains}=    Create List    gmail.com    xtra.co.nz    vodafone.co.nz    hotmail.com    iinet.net.nz    spark.co.nz
    ${domain}=    Evaluate    random.choice(${domains})
    ${email}=    Set Variable    ${first_part}@${domain}
    RETURN    ${email}






