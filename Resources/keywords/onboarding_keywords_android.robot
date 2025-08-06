*** Settings ***
Library    AppiumLibrary
Resource    ../locators/onboarding_locators_android.robot
Library    OperatingSystem
Library    Process
Library    RequestsLibrary
Variables   ../utils_and_variables/variables.py
Library    ../utils_and_variables/variables.py    WITH NAME    VarsUtil
Resource   ../utils_and_variables/common_vars.robot


*** Keywords ***
Validate splash screen with Welcome to Pera Wallet & Create a new account texts
    Wait Until Keyword Succeeds    3x    15s    Page Should Contain Element    ${CREATE_WALLET_BUTTON}
    Capture Page Screenshot
    ${source}=    Get Source
    Log    ${source}

Validate the creation of a new account in the Pera app
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=30s
    Click Element    ${CREATE_WALLET_BUTTON}
    Wait Until Element Is Visible    ${ACCOUNT_NAME_FIELD}    timeout=15s
    Input Text    ${ACCOUNT_NAME_FIELD}    ${TEST_ACCOUNT_NAME}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}

Add Another Account with Predefined/random account name
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=30s
    Click Element    ${CREATE_WALLET_BUTTON}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}

Recover an account via passphrase
    Wait Until Page Contains Element    ${Import_Account_Android}    timeout=30s
    Click Element    ${Import_Account_Android}
    Wait Until Page Contains Element    ${Recover_Wallet_Android}    timeout=30s
    Click Element    ${Recover_Wallet_Android}
    Wait Until Page Contains Element    ${Recover_ALGO25_Android}    timeout=30s
    Click Element    ${Recover_ALGO25_Android}
    Wait Until Page Contains Element    ${Recover_Algorand_Wallet_Android}    timeout=30s
    Click Element    ${Recover_Algorand_Wallet_Android}


    Enter 25 recovery passphrase for normal import

    Wait Until Page Contains Element    ${Recover_Button_After_Passphare_Android}    timeout=30s
    Click Element    ${Recover_Button_After_Passphare_Android}
    Capture Page Screenshot
    Wait Until Keyword Succeeds    60s    2s    Element Should Be Enabled   ${FINISH_BUTTON}
    Click Element    ${FINISH_BUTTON}
    Capture Page Screenshot

Enter 25 recovery passphrase for normal import
    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_Android}    timeout=30s
    Input Text    ${Enter_Recovery_Passphrase1_Android}    ${25RECOVERY_ANDROID}

    # Enter recovery passphrase 1 to 9
    # Input Text    ${Enter_Recovery_Passphrase1_Android}    
    # Input Text    ${Enter_Recovery_Passphrase2_Android}    
    # Input Text    ${Enter_Recovery_Passphrase3_Android}    
    # Input Text    ${Enter_Recovery_Passphrase4_Android}    
    # Input Text    ${Enter_Recovery_Passphrase5_Android}    
    # Input Text    ${Enter_Recovery_Passphrase6_Android}    
    # Input Text    ${Enter_Recovery_Passphrase7_Android}    
    # Input Text    ${Enter_Recovery_Passphrase8_Android}    
    # Input Text    ${Enter_Recovery_Passphrase9_Android}    
    # # Enter recovery passphrase 14 to 15
    # Input Text    ${Enter_Recovery_Passphrase14_Android}   
    # Input Text    ${Enter_Recovery_Passphrase15_Android}   
    
    # Scroll    ${Enter_Recovery_Passphrase9_Android}    ${Enter_Recovery_Passphrase21_Android}
    # # Enter recovery passphrase 10
    # Input Text    ${Enter_Recovery_Passphrase10_Android}   

    # Scroll    ${Enter_Recovery_Passphrase10_Android}    ${Enter_Recovery_Passphrase21_Android}
    # # Enter recovery passphrase 11 to 12
    # Input Text    ${Enter_Recovery_Passphrase11_Android}   
    # Input Text    ${Enter_Recovery_Passphrase12_Android}   

    # Scroll    ${Enter_Recovery_Passphrase25_Android}    ${Enter_Recovery_Passphrase21_Android}
    # # Enter recovery passphrase 13
    # Input Text    ${Enter_Recovery_Passphrase11_Android}   
    # # Enter recovery passphrase 16 to 25
    # Input Text    ${Enter_Recovery_Passphrase14_Android}   
    # Input Text    ${Enter_Recovery_Passphrase15_Android}   
    # Input Text    ${Enter_Recovery_Passphrase16_Android}   
    # Input Text    ${Enter_Recovery_Passphrase17_Android}   
    # Input Text    ${Enter_Recovery_Passphrase18_Android}   
    # Input Text    ${Enter_Recovery_Passphrase19_Android}   
    # Input Text    ${Enter_Recovery_Passphrase20_Android}   
    # Input Text    ${Enter_Recovery_Passphrase21_Android}   
    # Input Text    ${Enter_Recovery_Passphrase22_Android}   
    # Input Text    ${Enter_Recovery_Passphrase23_Android}   
    # # Wait Until Page Contains Element    ${Enter_Recovery_Passphrase23_Android}    timeout=30s
    # # Click Element    ${Enter_Recovery_Passphrase23_Android}
    # # Input Text    ${Enter_Recovery_Passphrase17_Android}   

Enter 25 recovery passphrase for rekeyed account import
    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_Android}    timeout=30s
    Input Text    ${Enter_Recovery_Passphrase1_Android}    ${REKEYED_MNEMONIC_25_WORD}

    # # Enter recovery passphrase 1 to 9
    # Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_Android}    timeout=30s
    # Input Text    ${Enter_Recovery_Passphrase1_Android}    
    # Input Text    ${Enter_Recovery_Passphrase2_Android}    
    # Input Text    ${Enter_Recovery_Passphrase3_Android}    
    # Input Text    ${Enter_Recovery_Passphrase4_Android}    
    # Input Text    ${Enter_Recovery_Passphrase5_Android}    
    # Input Text    ${Enter_Recovery_Passphrase6_Android}    
    # Input Text    ${Enter_Recovery_Passphrase7_Android}    
    # Input Text    ${Enter_Recovery_Passphrase8_Android}    
    # Input Text    ${Enter_Recovery_Passphrase9_Android}    
    # # Enter recovery passphrase 14 to 15
    # Input Text    ${Enter_Recovery_Passphrase14_Android}   
    # Input Text    ${Enter_Recovery_Passphrase15_Android}   
    # # Enter recovery passphrase 16 to 22
    # Input Text    ${Enter_Recovery_Passphrase16_Android}   
    # Input Text    ${Enter_Recovery_Passphrase17_Android}   
    # Input Text    ${Enter_Recovery_Passphrase18_Android}   
    # Input Text    ${Enter_Recovery_Passphrase19_Android}   
    # Input Text    ${Enter_Recovery_Passphrase20_Android}   
    # Input Text    ${Enter_Recovery_Passphrase21_Android}   
    # Input Text    ${Enter_Recovery_Passphrase22_Android}   

    # Execute Script    mobile: scroll    strategy=-android uiautomator    selector=new UiSelector().resourceId("com.algorand.android:id/passphraseInputEditText").instance(20)
    # # Enter recovery passphrase 10 to 13
    # Input Text    ${Enter_Recovery_Passphrase8_Android}   
    # Input Text    ${Enter_Recovery_Passphrase9_Android}   
    # Input Text    ${Enter_Recovery_Passphrase10_Android}   
    # Input Text    ${Enter_Recovery_Passphrase11_Android}   
    # # Enter recovery passphrase 23 to 25
    # Input Text    ${Enter_Recovery_Passphrase21_Android}   
    # Input Text    ${Enter_Recovery_Passphrase22_Android}   
    # Input Text    ${Enter_Recovery_Passphrase23_Android}   

Create a new account with random name
    Wait Until Page Contains Element    ${CREATE_ACCOUNT_BUTTON}    timeout=30s
    Click Element    ${CREATE_ACCOUNT_BUTTON}
    Wait Until Page Contains Element    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}

Change node to TestNet
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=30s
    Click Element    ${CREATE_WALLET_BUTTON}
    Wait Until Page Contains Element    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    @{tap_position} =    Create List    100    100
    Tap With Positions    ${tap_position}

#    Wait Until Page Contains Element    ${ALLOW_NOTIFICATION}    timeout=90s
#    Click Element    ${ALLOW_NOTIFICATION}
    Wait Until Page Contains Element    ${Menu_Button_Android}    timeout=30s
    Click Element    ${Menu_Button_Android}
    Wait Until Page Contains Element    ${Setting_Button_Android}    timeout=30s
    Click Element    ${Setting_Button_Android}
#    Use below Scroll for git cicd only
#    Execute Script    mobile: scroll    strategy=-android uiautomator    selector=new UiSelector().text("Get Help")
#    Swipe    start_x=${575}    start_y=${1786}    end_x=${581} end_y=${761}
    # For absolute coordinates
    Swipe    start_x=575    start_y=1786    end_x=581    end_y=761
#    Use below Scroll/swipe for local only
#    Swipe    ${575}    ${1786}    ${581}    ${761}

    Wait Until Page Contains Element    ${Developer_Settings__Android}    timeout=30s
    Click Element    ${Developer_Settings__Android}
    Wait Until Page Contains Element    ${Node_Settings_Android}    timeout=30s
    Click Element    ${Node_Settings_Android}
    Wait Until Page Contains Element    ${TestNet_Radio_Button_Android}    timeout=30s
    Click Element    ${TestNet_Radio_Button_Android}
    Capture Page Screenshot
    Click Element    ${Back_Button_Android}
    Wait Until Page Contains Element    ${Back_Button_Android}    timeout=30s
    Click Element    ${Back_Button_Android}
    Wait Until Page Contains Element    ${Home_Button_Android}    timeout=30s
    Click Element    ${Home_Button_Android}

Change node to TestNet when user at home screen and already imported wallet
    Wait Until Page Contains Element    ${Menu_Button_Android}    timeout=30s
    Click Element    ${Menu_Button_Android}
    Wait Until Page Contains Element    ${Setting_Button_Android}    timeout=30s
    Click Element    ${Setting_Button_Android}
    #Scroll
    Execute Script    mobile: scroll    strategy=-android uiautomator    selector=new UiSelector().text("Get Help")              
    
    Wait Until Page Contains Element    ${Developer_Settings__Android}    timeout=30s
    Click Element    ${Developer_Settings__Android}
    Wait Until Page Contains Element    ${Node_Settings_Android}    timeout=30s
    Click Element    ${Node_Settings_Android}
    Wait Until Page Contains Element    ${TestNet_Radio_Button_Android}    timeout=30s
    Click Element    ${TestNet_Radio_Button_Android}
    Capture Page Screenshot
    Click Element    ${Back_Button_Android}
    Wait Until Page Contains Element    ${Back_Button_Android}    timeout=30s
    Click Element    ${Back_Button_Android}
    Wait Until Page Contains Element    ${Home_Button_Android}    timeout=30s
    Click Element    ${Home_Button_Android}


Import Rekeyed Account
    Change node to TestNet
    Wait Until Page Contains Element    ${Plus_button_}    timeout=30s
    Click Element    ${Plus_button_}
    Wait Until Page Contains Element    ${IMPORT_A_WALLET_BUTTON_ANDROID}    timeout=30s
    Click Element    ${IMPORT_A_WALLET_BUTTON_ANDROID}
    Wait Until Page Contains Element    ${Recover_Wallet_Android}    timeout=30s
    Click Element    ${Recover_Wallet_Android}
    Wait Until Page Contains Element    ${Recover_ALGO25_Android}    timeout=30s
    Click Element    ${Recover_ALGO25_Android}
    Wait Until Page Contains Element    ${Recover_Algorand_Wallet_Android}    timeout=30s
    Click Element    ${Recover_Algorand_Wallet_Android}
    
    Enter 25 recovery passphrase for rekeyed account import

    Wait Until Keyword Succeeds    60s    2s    Element Should Be Enabled    ${Recover_Button_After_Passphare_Android}
    Click Element    ${Recover_Button_After_Passphare_Android}
    Wait Until Page Contains Element    ${Select_Button_ReKeyed_Account_Found_Android}    timeout=30s
    Click Element    ${Select_Button_ReKeyed_Account_Found_Android}
    Wait Until Page Contains Element    ${Add_ReKeyed_Account_Android}    timeout=30s
    Click Element    ${Add_ReKeyed_Account_Android}
    Wait Until Page Contains Element    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Capture Page Screenshot   

Scan for rekeyed account
    Change node to TestNet
    
    Wait Until Page Contains Element    ${Plus_button_}    timeout=30s
    Click Element    ${Plus_button_}
    Wait Until Page Contains Element    ${IMPORT_A_WALLET_BUTTON_ANDROID}    timeout=30s
    Click Element    ${IMPORT_A_WALLET_BUTTON_ANDROID}
     Wait Until Page Contains Element    ${Recover_Wallet_Android}    timeout=30s
    Click Element    ${Recover_Wallet_Android}
    Wait Until Page Contains Element    ${Recover_ALGO25_Android}    timeout=30s
    Click Element    ${Recover_ALGO25_Android}
    Wait Until Page Contains Element    ${Recover_Algorand_Wallet_Android}    timeout=30s
    Click Element    ${Recover_Algorand_Wallet_Android}

    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_Android}    timeout=30s
    Input Text    ${Enter_Recovery_Passphrase1_Android}    ${RESCAN_REKEYED_MNEMONIC_25_WORD}

    Wait Until Page Contains Element    ${Recover_Button_After_Passphare_Android}    timeout=30s
    Click Element    ${Recover_Button_After_Passphare_Android}
    Wait Until Keyword Succeeds    60s    2s    Element Should Be Enabled   ${FINISH_BUTTON}
    Click Element    ${FINISH_BUTTON}
    
    Wait Until Page Contains Element    ${Select_2ndAccount_On_Home_Android}    timeout=30s
    Click Element    ${Select_2ndAccount_On_Home_Android}
    Wait Until Page Contains Element    ${More_Button_On_Account_View_Android}    timeout=30s
    Click Element    ${More_Button_On_Account_View_Android}
    
    ${is_present}=    Run Keyword And Return Status    Page Should Contain Element    ${Rescan_Rekeyed_Account_Android}
    IF    '${is_present}' == 'True'
        Click Element    ${Rescan_Rekeyed_Account_Android}
        Wait Until Page Contains Element    ${Countinue_Button_When_No_Rekeyed_Account_Found_Android}    timeout=30s
        Click Element    ${Countinue_Button_When_No_Rekeyed_Account_Found_Android}
        Capture Page Screenshot
    ELSE
        Capture Page Screenshot
        log to console    No Rekeyed Account
        # Fail    Element '${Rescan_Rekeyed_Account_Android}' not found — failing the test.
    END

Recover account through watch an Address
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=30s
    Click Element    ${CREATE_WALLET_BUTTON}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    @{tap_position} =    Create List    100    100
    Tap With Positions    ${tap_position}
    Wait Until Page Contains Element    ${Plus_Button}    timeout=30s
    Click Element    ${Plus_Button}
    Wait Until Page Contains Element    ${Watch_An_Address_Android}    timeout=30s
    Click Element    ${Watch_An_Address_Android}
    Wait Until Page Contains Element    ${Create_Watch_Account_Android}    timeout=30s
    Click Element    ${Create_Watch_Account_Android}
    Wait Until Page Contains Element    ${Input_Field_Create_Watch_Account_Android}    timeout=30s
    Input Text    ${Input_Field_Create_Watch_Account_Android}    ${Value_Watch_Account_Address_Android}
    Wait Until Page Contains Element    ${Confirm_Button_Create_Watch_Account_Android}    timeout=30s
    Click Element    ${Confirm_Button_Create_Watch_Account_Android}
    Wait Until Page Contains Element    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Wait Until Element Is Visible    ${CONTINUE_BUTTON_ANDROID}    timeout=30s
    Click Element    ${CONTINUE_BUTTON_ANDROID}
    Wait Until Element Is Visible    ${Not_Now_Button_Android}    timeout=30s
    Click Element    ${Not_Now_Button_Android}
    Capture Page Screenshot

Import Wallet via Algorand Secure Backup


    Wait Until Page Contains Element    ${Import_Account_Android}    timeout=30s
    Click Element    ${Import_Account_Android}
    Wait Until Page Contains Element    ${Algorand_Secure_Backup_Import_Android}    timeout=30s
    Click Element    ${Algorand_Secure_Backup_Import_Android}
    Wait Until Page Contains Element    ${Backup_File_Upload_Button_Android}    timeout=30s
    Click Element    ${Backup_File_Upload_Button_Android}
    Wait Until Page Contains Element    ${Hamburger_Button_In_Mobile_Files_Android}    timeout=30s
    Click Element    ${Hamburger_Button_In_Mobile_Files_Android}
    Wait Until Page Contains Element    ${Download_From_Mobile_Files_Android}    timeout=30s
    Click Element    ${Download_From_Mobile_Files_Android}
    Log    Importing wallet via Algorand Secure Backup
    Capture Page Screenshot
    # Test wallet import via Algorand Secure Backup Android

    


*** Variables ***
${BACKUP_FILE_PATH}    /Users/anshoo/robot-appium-app-browserstack/Resources/test_data/backups_files/2025-06-17_backup
${DEVICE_FILE_PATH}    /sdcard/Download/2025-06-17_backup
${DEVICE_PATH}        /sdcard/Download/2025-06-17_backup

*** Keywords ***
Test wallet import via Algorand Secure Backup Android
    Transfer Backup File To Device
    Import Wallet From Backup
    
Transfer Backup File To Device
    # Method 1: Direct push with error handling
    ${status}    ${error}=    Run Keyword And Ignore Error    Push File Directly
    Run Keyword If    '${status}' == 'FAIL'    Use Alternative Transfer Method

Push File Directly
    ${file_content}=    Get File    ${BACKUP_FILE_PATH}    encoding=ISO-8859-1
    Push File    ${DEVICE_PATH}    ${file_content}
    Verify File Transfer

Use Alternative Transfer Method
    # Method 2: Break into chunks if too large
    ${file_size}=    Get File Size    ${BACKUP_FILE_PATH}
    Run Keyword If    ${file_size} > 1000000    Transfer In Chunks
    ...    ELSE    Fail    File transfer failed after all attempts

Transfer In Chunks
    ${chunk_size}=    Set Variable    500000
    ${file_content}=    Get File    ${BACKUP_FILE_PATH}    encoding=ISO-8859-1
    ${file_size}=    Get File Size    ${BACKUP_FILE_PATH}
    
    FOR    ${i}    IN RANGE    0    ${file_size}    ${chunk_size}
        ${chunk}=    Evaluate    ${file_content}[${i}:${i}+${chunk_size}]
        ${status}=    Run Keyword And Return Status    Push File    ${DEVICE_PATH}    ${chunk}
        Run Keyword Unless    ${status}    Fail    Failed to transfer chunk starting at ${i}
    END
    Verify File Transfer

Verify File Transfer
    ${device_files}=    Execute Script    mobile: shell {"command": "ls", "args": ["/sdcard/Download"]}
    Should Contain    ${device_files}    2025-06-17_backup    msg=Backup file not found on device

Import Wallet From Backup
    Click Element    id=btn_import
    Wait Until Page Contains    Backup File    15s
    Click Element    xpath=//*[@text="2025-06-17_backup"]