*** Settings ***
Library    AppiumLibrary
# Library    OperatingSystem

*** Variables ***

# Android elements
${CREATE_ACCOUNT_BUTTON}    accessibility_id=onboarding_create_wallet_button
${CREATE_WALLET_BUTTON}     accessibility_id=onboarding_create_wallet_button
${ACCOUNT_NAME_FIELD}       accessibility_id=name_account_name_input
${FINISH_BUTTON}           accessibility_id=name_account_finish_button
${TEST_ACCOUNT_NAME}       Ashish
${Plus_Button}        accessibility_id=account_menu_add_account_button
${Import_Account_Android}        accessibility_id=onboarding_import_account_button
${Recover_Account_Android}        xpath=//android.widget.TextView[@text="Recover an account"]
${Recover_Algorand_Wallet_Android}        accessibility_id=import_info_recover_button
${Recover_Wallet_Android}        accessibility_id=import_options_hd_wallet_button
${Recover_Algorand_Account_Android}        xpath=(//android.widget.TextView[@text="Recover an Algorand Account"])[2]
${Recover_ALGO25_Android}       accessibility_id=import_options_algo25_button
${Recover_Algorand_Wallet_Android2}        accessibility_id=import_options_hd_wallet_button
${Universal_Account_Android}        xpath=//android.widget.TextView[@text="Universal"]
${Algo25_Account_Android}        xpath=//android.widget.TextView[@text="Algo25"]
${Recover_Passphrase_Title_Android}        xpath=//android.widget.TextView[@resource-id="com.algorand.android:id/recoverPassphraseTitle"]
${Passphrase_Index13_Android}        xpath=//android.widget.TextView[@resource-id="com.algorand.android:id/passphraseIndexTextView" and @text="13"]

${Enter_Recovery_Passphrase1_Android}        accessibility_id=import_account_word_input_0
${Enter_Recovery_Passphrase2_Android}        accessibility_id=import_account_word_input_1
${Enter_Recovery_Passphrase3_Android}        accessibility_id=import_account_word_input_2
${Enter_Recovery_Passphrase4_Android}        accessibility_id=import_account_word_input_3
${Enter_Recovery_Passphrase5_Android}        accessibility_id=import_account_word_input_4
${Enter_Recovery_Passphrase6_Android}        accessibility_id=import_account_word_input_5
${Enter_Recovery_Passphrase7_Android}        accessibility_id=import_account_word_input_6
${Enter_Recovery_Passphrase8_Android}        accessibility_id=import_account_word_input_7
${Enter_Recovery_Passphrase9_Android}        accessibility_id=import_account_word_input_8

${Enter_Recovery_Passphrase10_Android}        accessibility_id=import_account_word_input_9
${Enter_Recovery_Passphrase11_Android}        accessibility_id=import_account_word_input_10
${Enter_Recovery_Passphrase12_Android}        accessibility_id=import_account_word_input_11
${Enter_Recovery_Passphrase13_Android}        accessibility_id=import_account_word_input_12

${Enter_Recovery_Passphrase14_Android}        accessibility_id=import_account_word_input_13
${Enter_Recovery_Passphrase15_Android}        accessibility_id=import_account_word_input_14
${Enter_Recovery_Passphrase16_Android}        accessibility_id=import_account_word_input_15
${Enter_Recovery_Passphrase17_Android}        accessibility_id=import_account_word_input_16
${Enter_Recovery_Passphrase18_Android}        accessibility_id=import_account_word_input_17
${Enter_Recovery_Passphrase19_Android}        accessibility_id=import_account_word_input_18
${Enter_Recovery_Passphrase20_Android}        accessibility_id=import_account_word_input_19
${Enter_Recovery_Passphrase21_Android}        accessibility_id=import_account_word_input_20
${Enter_Recovery_Passphrase22_Android}        accessibility_id=import_account_word_input_21

${Enter_Recovery_Passphrase23_Android}        accessibility_id=import_account_word_input_22
${Enter_Recovery_Passphrase24_Android}        accessibility_id=import_account_word_input_23
${Enter_Recovery_Passphrase25_Android}        accessibility_id=import_account_word_input_24

${Recover_Button_After_Passphrase_Android}        accessibility_id=import_account_import_button
${Finish_Account_Creation_Button_Android}        xpath=//android.widget.Button[@resource-id="com.algorand.android:id/recoverButton"]
${Menu_Button_Android}    accessibility_id=account_selection_button
${Setting_Button_Android}        accessibility_id=menu_settings_button
${Developer_Settings__Android}        accessibility_id=settings_item_developer_settings
${Node_Settings_Android}        accessibility_id=settings_item_node_settings
${TestNet_Radio_Button_Android}        accessibility_id=node_settings_testnet_radio
${Back_Button_Android}        xpath=//android.widget.ImageButton[@resource-id="com.algorand.android:id/startImageButton"]
${Home_Button_Android}        xpath=(//android.widget.ImageView[@resource-id="com.algorand.android:id/navigation_bar_item_icon_view"])[1]
${Get_Help_Android}        xpath=//android.widget.TextView[@resource-id="com.algorand.android:id/settingTitleTextView" and @text="Get Help"]
${Contacts_Settings_Android}        xpath=//android.widget.TextView[@resource-id="com.algorand.android:id/settingTitleTextView" and @text="Contacts"]
${Theme_Settings_Android}        xpath=//android.widget.TextView[@resource-id="com.algorand.android:id/settingTitleTextView" and @text="Theme"]

${Select_Button_ReKeyed_Account_Found_Android}        accessibility_id=import_rekeyed_addresses_item_checkbox
${Choose_ReKeyed_Account_Android}        accessibility_id=import_rekeyed_addresses_item
${Add_ReKeyed_Account_Android}        accessibility_id=import_rekeyed_addresses_continue_button
${SKIP_REKEYED_ACCOUNT_BUTTON}        accessibility_id=import_rekeyed_addresses_skip_button
${REKEYED_ADDRESS_SCREEN}             accessibility_id=import_rekeyed_addresses_screen
${Select_Account_On_Home_Android}        xpath=//android.view.ViewGroup[@resource-id="com.algorand.android:id/accountItemView"]
${Select_1stAccount_On_Home_Android}        xpath=(//android.view.ViewGroup[@resource-id="com.algorand.android:id/accountItemView"])[1]
${Select_2ndAccount_On_Home_Android}        xpath=(//android.view.ViewGroup[@resource-id="com.algorand.android:id/accountItemView"])[2]

${More_Button_On_Account_View_Android}        accessibility_id=More
${Rescan_Rekeyed_Account_Android}        xpath=//android.widget.TextView[@resource-id="com.algorand.android:id/rescanRekeyedAccountsLabelTextView"]
${Continue_Button_When_No_Rekeyed_Account_Found_Android}        xpath=//android.widget.TextView[@text="Continue"]

${Watch_An_Address_Android}        xpath=//android.widget.TextView[@text="Watch an address"]
${Create_Watch_Account_Android}        xpath=//android.widget.TextView[@text="Create a Watch Account"]
${Input_Field_Create_Watch_Account_Android}        xpath=//android.widget.EditText[@resource-id="com.algorand.android:id/textInputEditText"]
${Value_Watch_Account_Address_Android}        UUZB34HTTJ6GM2XB44YSL333AWASFH7K3HSAK7R2AOJ4POGUXQSZIUM5XM
${Confirm_Button_Create_Watch_Account_Android}        xpath=//android.widget.Button[@resource-id="com.algorand.android:id/confirmationButton"]
${Start_Using_Pera_Wallet_Button_Android}        xpath=//android.widget.TextView[@text="Start Using Pera Wallet"]
${Not_Now_Button_Android}        xpath=//android.widget.TextView[@text="Not now"]

${Algorand_Secure_Backup_Import_Android}        xpath=//android.widget.TextView[@text="Algorand Secure Backup"]
${Backup_File_Upload_Button_Android}        xpath=//android.view.ViewGroup[@resource-id="com.algorand.android:id/fileUploadView"]
${Hamburger_Button_In_Mobile_Files_Android}        xpath=//android.widget.ImageButton[@content-desc="Show roots"]
${Download_From_Mobile_Files_Android}        xpath=//android.widget.TextView[@resource-id="android:id/title" and @text="Downloads"]

${Secure_12Passphrase_Backup_FILE_PATH_Android}    Resources/test_data/backups_files/2025-06-17_backup
${Mobile_DEST_PATH_Android}    /sdcard/Download/2025-06-17_backup

${SELECT_ALL_CHECK_BOX_ANDROID}    accessibility_id=import_select_addresses_select_all_checkbox
${CONTINUE_BUTTON_ANDROID}    accessibility_id=import_select_addresses_continue_button
${FINISH_ACCOUNT_BUTTON_ANDROID}    accessibility_id=import_select_addresses_continue_button
${FINISH_ACCOUNT_CREATION_BUTTON_AFTER_IMPORT_ANDROID}    id=com.algorand.android:id/nextButton
${ALLOW_NOTIFICATION_BUTTON_ANDROID}    id=com.android.permissioncontroller:id/permission_allow_button
${ALLOW_NOTIFICATION_BUTTON}    xpath=//android.widget.Button[@resource-id="com.android.permissioncontroller:id/permission_allow_button"]
${ALLOW_NOTIFICATIONS}    xpath=/hierarchy/android.widget.FrameLayout/android.widget.FrameLayout/android.widget.FrameLayout/android.widget.ScrollView/android.widget.LinearLayout/android.widget.LinearLayout/android.widget.LinearLayout[2]/android.widget.Button[1]
${IMPORT_A_WALLET_BUTTON_ANDROID}    accessibility_id=onboarding_import_account_button
${CONFETTI_ANIMATION}              accessibility_id=confetti_animation
${EXISTING_WALLET_INDICATOR}       accessibility_id=account_selection_button

