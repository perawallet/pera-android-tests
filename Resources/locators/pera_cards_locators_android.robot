*** Settings ***
Library    AppiumLibrary

*** Variables ***

${CREATE_PERA_CARD_BUTTON_ANDROID}    xpath=//android.widget.TextView[@text="Create Pera Card"]
${GO_TO_PERA_CARD_BUTTON_ANDROID}    uiautomator=UiSelector().text("Go to Cards")
${NEXT_BUTTON_PERA_CARD_ANDROID}    uiautomator=UiSelector().text("Next")
# xpath=//android.widget.Button[@text="Next"]
${GET_STARTED_PERA_CARD_ANDROID}    uiautomator=UiSelector().text("Get Started")
${POINT_9_ON_PRIVACY_POLICY_DISCLAIMER_PERA_CARD_ANDROID}    uiautomator=new UiSelector().text("The Pera Card is currently in a beta phase and only available in selected countries. You can check your country’s eligibility here.")
${I_AGREE_BUTTON_ON__PRIVACY_POLICY_DISCLAIMER_PERA_CARD_ANDROID}    uiautomator=new UiSelector().text("I Agree")
${COUNTRY_LIST_DROPDOWN_ON_PERA_CARD_ANDROID}    xpath=//android.widget.Button[@text="India India"]
${INPUT_TEXT_COUNTRY_ON_PERA_CARD_ANDROID}    xpath=//android.widget.EditText

# When selected country isn't supported
${INFORM_ME_BUTTON_ON_PERA_CARD_ANDROID}    xpath=//android.widget.Button[@text="Inform me"]

${SELECT_WALLET_TO_CONNECT_PERA_CARD_ANDROID}    xpath=//android.view.View[@content-desc and @text]
${CONNECT_ACCOUNT_BUTTON_ANDROID}    uiautomator=new UiSelector().description("Connect Account")
${START_OVER_WHEN_NOT_ENOUGH_ALGO_TO_CREATE_PERA_CARD_ANDROID}    uiautomator=new UiSelector().description("Start over")
${CROSS_BUTTON_ANDROID}    xpath=//android.view.View[@content-desc="main"]/android.widget.Button[1]
${ALGO_ANDROID}    xpath=//androidx.recyclerview.widget.RecyclerView/android.view.ViewGroup[1]/android.view.ViewGroup/android.widget.Button[2]

${PROCEED_BUTTON_PERA_ANDROID}    uiautomator=new UiSelector().description("Proceed")
${CONFIRM_BUTTON_PERACARD_REQUEST_ARBITRARY_DATA_ANDROID}    xpath=//android.widget.Button[@text="Confirm"]
${CLOSE_BUTTON_TRANSACTION_REQUEST_FAQ_ANDROID}    xpath=//android.widget.Button[@text="Close"]
${CONFIRM_ALL_TRANSACTION_REQUEST_PERACARD_ANDROID}    xpath=//android.widget.Button[@text="Confirm All"]
${CREATE_PERA_CARD_BUTTON_AFTER_CONFIRMING_1ST_TRANSACTION_REQUEST_ANDROID}    uiautomator=new UiSelector().description("Create Pera Card")
${LOADER_ON_CREATING_YOUR_PERA_CARD_ANDROID}    uiautomator=new UiSelector().description("Creating your Pera Card")
${ACTIVATE_ACCOUNT_PROCEED_KYC_ANDROID}    uiautomator=new UiSelector().description("Activate Account")
${ACTIVATE_ACCOUNT_PERA_CARD_ANDROID}    xpath=//android.widget.Button[@text="Activate account"]

# Immersve web view locators

${NEXT_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}    uiautomator=new UiSelector().description("Next")
${I_AGREE_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}    uiautomator=new UiSelector().description("Agree")
${INPUT_EMAIL_FIELD_IMMERSIVE_WEB_VIEW_ANDROID}    xpath=//android.widget.EditText[@text="Email address"]
${INPUT_MOBILE_NUMBER_FIELD_IMMERSIVE_WEB_VIEW_ANDROID}    xpath=//android.widget.EditText[@text="Mobile phone number"]
${NEXT_BUTTON_AFTER_EMAIL_AND_MOBILE_IMMERSIVE_WEB_VIEW_ANDROID}    xpath=(//android.widget.Button[@text="Next"])[1]
${SELECT_ESTIMATED_MONTHLY_SPENDING_IMMERSIVE_WEB_VIEW_ANDROID}    uiautomator=new UiSelector().description("Between $2,000 - $4,000")
${RESIDENTIAL_ADDRESS_MANUAL_INPUT_IMMERSIVE_WEB_VIEW_ANDROID}    xpath=//android.widget.TextView[@text="Enter address manually"]
${RESIDENTIAL_ADDRESS_INPUT_IMMERSIVE_WEB_VIEW_ANDROID}    xpath=//android.widget.EditText[@text="Residential address"]
${RESIDENTIAL_ADDRESS_IMMERSIVE_WEB_VIEW_ANDROID}    46B Cameron Street
${SELECT_ADDRESS_IMMERSIVE_WEB_VIEW_ANDROID}    xpath=//android.view.View[@content-desc="Identity Verification | Immersve"]/android.view.View[7]
${CONTINUE_BUTTON_ACCEPT_TERM_AND_CONDITION_IMMERSIVE_WEB_VIEW_ANDROID}    uiautomator=new UiSelector().description("CONTINUE")
${CHECK_BOX_ON_PRIVACY_IMMERSIVE_WEB_VIEW_ANDROID}    uiautomator=new UiSelector().description("checkIcon")
${I_AGREE_BUTTON_ON_PRIVACY_IMMERSIVE_WEB_VIEW_ANDROID}    uiautomator=new UiSelector().description("I Agree")
${CHECK_BOX_1_ON_CONSENT_IMMERSIVE_WEB_VIEW_ANDROID}    uiautomator=new UiSelector().description("I consent to my personal information being collected and used in accordance with Frankie Financial Pty., Ltd.'s Privacy Policy. In addition, for the purposes of verifying my identity, I consent to: a) the verification of my personal information with credit bureau header files (for verification only); b) against records held by official document issuers or official record holders via third party systems; and c) your verification agent(s) acting as a nominated intermediary in accordance with Australian Privacy Principles. I consent to the use by third parties of the results of any verification checks on my identity for the purposes of monitoring and improving their verification services. *")
${CHECK_BOX_1XPATH_ON_CONSENT_IMMERSIVE_WEB_VIEW_ANDROID}    xpath=//android.view.View[@content-desc="main"]/android.view.View/android.view.View[4]
${CHECK_BOX_2_ON_CONSENT_IMMERSIVE_WEB_VIEW_ANDROID}    uiautomator=new UiSelector().description("I consent to the collection, storage, use, and disclosure of Personal Data, including Biometric Information and Government ID, to enhance Incode's products and services, as outlined in Incode’s")
${CHECK_BOX_2XPATH_ON_CONSENT_IMMERSIVE_WEB_VIEW_ANDROID}    xpath=//android.view.View[@content-desc="main"]/android.view.View/android.view.View[6]
${CONTINUE_ON_IMMERSIVE_WEB_VIEW_ANDROID}    uiautomator=new UiSelector().description("Continue")
${ID_CARD_UPLOAD_IMMERSIVE_WEB_VIEW_ANDROID}    uiautomator=new UiSelector().description("Driver License ID Card Resident Card")
${PASSPORT_UPLOAD_IMMERSIVE_WEB_VIEW_XPATH_ANDROID}    uiautomator=new UiSelector().description("Passport Visa")
${READY_TO_SCAN_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}    uiautomator=new UiSelector().description("READY TO SCAN")
${OK_BUTTON_TO_ACCESS_CAMERA_IMMERSIVE_WEB_VIEW_XPATH_ANDROID}    uiautomator=new UiSelector().description("Ok")
${ALLOW_BUTTON_TO_ACCESS_CAMERA_IMMERSIVE_WEB_VIEW_XPATH_ANDROID}    uiautomator=new UiSelector().description("Allow")
${CAMERA_CAPTURE_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}    uiautomator=new UiSelector().description("manual capture button")
${INSPECTING_LOADER_IMMERSIVE_WEB_VIEW_ANDROID}    uiautomator=new UiSelector().description("Inspecting…")
${CONTINUE_BUTTON_IMMERSIVE_WEB_VIEW_ANDROID}    uiautomator=new UiSelector().description("CONTINUE")
${RETRIEVING_IDV_RESULT_LOADER_IMMERSIVE_WEB_VIEW_ANDROID}    uiautomator=new UiSelector().description("Retrieving IDV Result")

# After card activation

${SIGN_IN_BUTTON_PERA_CARD_ANDROID}    uiautomator=new UiSelector().description("Sign in")
${DEPOSIT_BUTTON_ON_PERA_CARD_ANDROID}    xpath=//android.widget.TextView[@text="Deposit"]
${MAX_BUTTON_ON_DEPOSIT_ON_PERA_CARD_ANDROID}    uiautomator=new UiSelector().description("Max")
${INPUT_AMMOUNT_FIELD_ON_DEPOSIT_ON_PERA_CARD_ANDROID}    xpath=//android.widget.EditText[@text="0.00"]
${DEPOSIT_BUTTON_ON_DEPOSIT_ON_PERA_CARD_ANDROID}    xpath=//android.widget.Button[@text="Deposit"]
${CLOSE_BUTTON_ON_TRXN_REQUEST_FAQ_ON_PERA_CARD_ANDROID}    xpath=//android.widget.Button[@text="Close"]
${CONFIRM_BUTTON_ON_PERACARD_ANDROID}    xpath=//android.widget.Button[@text="Confirm"]