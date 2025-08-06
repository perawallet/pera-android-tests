*** Settings ***
Library    AppiumLibrary
# Library    OperatingSystem

*** Variables ***

# Android elements
${CREATE_ACCOUNT_BUTTON}    xpath=//android.widget.TextView[@text="Create a new account"]
${CREATE_WALLET_BUTTON}     xpath=//android.widget.TextView[@text="Create a new wallet"]
${ACCOUNT_NAME_FIELD}       xpath=//android.widget.EditText[@resource-id="com.algorand.android:id/textInputEditText"]
${FINISH_BUTTON}           xpath=//android.widget.Button[@resource-id="com.algorand.android:id/nextButton"]
${TEST_ACCOUNT_NAME}       Ashish
${Plus_Button}        xpath=//android.widget.Button[@resource-id="com.algorand.android:id/secondaryButton"]
${Import_Account_Android}        xpath=//android.widget.TextView[@text="Import an account"]
${Recover_Account_Android}        xpath=//android.widget.TextView[@text="Recover an account"]
${Recover_Wallet_Android}        xpath=//android.widget.TextView[@text="Recover a wallet"]
${Recover_Algorand_Account_Android}        xpath=(//android.widget.TextView[@text="Recover an Algorand Account"])[2]
${Recover_ALGO25_Android}       xpath=//android.view.ViewGroup/android.view.View/android.view.View/android.view.View/android.view.View[2]/android.view.View[4]
${Recover_Algorand_Wallet_Android}        xpath=(//android.widget.TextView[@text="Recover an Algorand Wallet"])[2]
${Universal_Account_Android}        xpath=//android.widget.TextView[@text="Universal"]
${Algo25_Account_Android}        xpath=//android.widget.TextView[@text="Algo25"]
${Recover_Passphrase_Title_Android}        xpath=//android.widget.TextView[@resource-id="com.algorand.android:id/recoverPassphraseTitle"]
${Passphrase_Index13_Android}        xpath=//android.widget.TextView[@resource-id="com.algorand.android:id/passphraseIndexTextView" and @text="13"]

${Enter_Recovery_Passphrase1_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[1]
${Enter_Recovery_Passphrase2_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[3]
${Enter_Recovery_Passphrase3_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[5]
${Enter_Recovery_Passphrase4_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[7]
${Enter_Recovery_Passphrase5_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[9]
${Enter_Recovery_Passphrase6_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[11]
${Enter_Recovery_Passphrase7_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[13]
${Enter_Recovery_Passphrase8_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[15]
${Enter_Recovery_Passphrase9_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[17]

${Enter_Recovery_Passphrase10_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[19]
${Enter_Recovery_Passphrase11_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[21]
${Enter_Recovery_Passphrase12_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[23]
${Enter_Recovery_Passphrase13_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[25]

${Enter_Recovery_Passphrase14_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[2]
${Enter_Recovery_Passphrase15_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[4]
${Enter_Recovery_Passphrase16_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[6]
${Enter_Recovery_Passphrase17_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[8]
${Enter_Recovery_Passphrase18_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[10]
${Enter_Recovery_Passphrase19_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[12]
${Enter_Recovery_Passphrase20_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[14]
${Enter_Recovery_Passphrase21_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[16]
${Enter_Recovery_Passphrase22_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[18]

${Enter_Recovery_Passphrase23_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[20]
${Enter_Recovery_Passphrase24_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[22]
${Enter_Recovery_Passphrase25_Android}        xpath=(//android.widget.EditText[@resource-id="com.algorand.android:id/passphraseInputEditText"])[24]

${Recover_Button_After_Passphare_Android}        id=com.algorand.android:id/recoverButton
${Finish_Account_Creation_Button_Android}        xpath=//android.widget.Button[@resource-id="com.algorand.android:id/recoverButton"]
${Menu_Button_Android}    xpath=(//android.widget.ImageView[@resource-id="com.algorand.android:id/navigation_bar_item_icon_view"])[5]
${Setting_Button_Android}        xpath=//androidx.compose.ui.platform.ComposeView/android.view.View/android.view.View/android.view.View[2]
${Developer_Settings__Android}        xpath=//android.widget.TextView[@resource-id="com.algorand.android:id/settingTitleTextView" and @text="Developer Settings"]
${Node_Settings_Android}        xpath=//android.widget.TextView[@resource-id="com.algorand.android:id/settingTitleTextView" and @text="Node Settings"]
${TestNet_Radio_Button_Android}        xpath=//android.widget.TextView[@resource-id="com.algorand.android:id/selectionItemView" and @text="TestNet"]
${Back_Button_Android}        xpath=//android.widget.ImageButton[@resource-id="com.algorand.android:id/startImageButton"]
${Home_Button_Android}        xpath=(//android.widget.ImageView[@resource-id="com.algorand.android:id/navigation_bar_item_icon_view"])[1]
${Get_Help_Android}        xpath=//android.widget.TextView[@resource-id="com.algorand.android:id/settingTitleTextView" and @text="Get Help"]
${Contacts_Settings_Android}        xpath=//android.widget.TextView[@resource-id="com.algorand.android:id/settingTitleTextView" and @text="Contacts"]
${Theme_Settings_Android}        xpath=//android.widget.TextView[@resource-id="com.algorand.android:id/settingTitleTextView" and @text="Theme"]

${Select_Button_ReKeyed_Account_Found_Android}        xpath=//android.widget.Button[@resource-id="com.algorand.android:id/selectionIndicatorButton"]
${Choose_ReKeyed_Account_Android}        xpath=//android.view.ViewGroup[@resource-id="com.algorand.android:id/rekeyedAccountSelectionStatefulAccountView"]
${Add_ReKeyed_Account_Android}        xpath=//android.widget.Button[@resource-id="com.algorand.android:id/primaryActionButton"]
${Rekeyed_25Recovery_Passphrase_Android}        error spell window room kite despair popular arch knife float right saddle chimney large stone venue put leopard ridge prize believe prevent write ability law
${25Recovery_Passphrase_Android}        advice accuse hill ankle inside mixed silver sentence spot mask bicycle what online erosion sunset hero favorite away dance boat oval large excuse able crisp

${25Recover_Pasphrase_To_Rescan_Rekeyed_Account_Android}        senior orient clay ski invest symbol flip skull sting pole vast wine fatigue veteran upon almost camp dilemma combine peanut economy heavy cry able cluster

${Select_Account_On_Home_Android}        xpath=//android.view.ViewGroup[@resource-id="com.algorand.android:id/accountItemView"]
${Select_1stAccount_On_Home_Android}        xpath=(//android.view.ViewGroup[@resource-id="com.algorand.android:id/accountItemView"])[1]
${Select_2ndAccount_On_Home_Android}        xpath=(//android.view.ViewGroup[@resource-id="com.algorand.android:id/accountItemView"])[2]

${More_Button_On_Account_View_Android}        accessibility_id=More
${Rescan_Rekeyed_Account_Android}        xpath=//android.widget.TextView[@resource-id="com.algorand.android:id/rescanRekeyedAccountsLabelTextView"]
${Countinue_Button_When_No_Rekeyed_Account_Found_Android}        xpath=//android.widget.TextView[@text="Continue"]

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

${SELECT_ALL_CHECK_BOX_ANDROID}    xpath=//androidx.compose.ui.platform.ComposeView/android.view.View/android.view.View/android.widget.CheckBox
${CONTINUE_BUTTON_ANDROID}    xpath=//android.widget.TextView[@text="Continue"]
${FINISH_ACCOUNT_BUTTON_ANDROID}    xpath=//android.widget.TextView[@text="Finish Account Creation"]
${FINISH_ACCOUNT_CREATION_BUTTON_AFTER_IMPORT_ANDROID}    id=com.algorand.android:id/nextButton
${ALLOW_NOTIFICATION_BUTTON_ANDROID}    id=com.android.permissioncontroller:id/permission_allow_button
${ALLOW_NOTIFICATION_BUTTON}    xpath=//android.widget.Button[@resource-id="com.android.permissioncontroller:id/permission_allow_button"]
${ALLOW_NOTIFICATIONS}    xpath=/hierarchy/android.widget.FrameLayout/android.widget.FrameLayout/android.widget.FrameLayout/android.widget.ScrollView/android.widget.LinearLayout/android.widget.LinearLayout/android.widget.LinearLayout[2]/android.widget.Button[1]
${IMPORT_A_WALLET_BUTTON_ANDROID}    xpath=//android.widget.TextView[@text="Import a wallet"]

