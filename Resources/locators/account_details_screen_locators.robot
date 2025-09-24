*** Settings ***
Library    AppiumLibrary
# Library    OperatingSystem

*** Variables ***


# elements
${CREATE_A_NEW_WALLET}    accessibility_id=Create a new wallet
${CREATE_ACCOUNT_BUTTON_IOS}    accessibility_id=Create a new wallet
${IMPORT_ACCOUNT_BUTTON_IOS}    accessibility_id=Import an account
${IMPORT_AN_ACCOUNT}    accessibility_id=Import an account
${CLEAR_TEXT}    accessibility_id=Clear text
${skip_button_on_import_account_IOS}    xpath=//XCUIElementTypeStaticText[@name="Skip"]
${Clear_Text_IOS}       accessibility_id=Clear text
${Skip_button_IOS}       xpath=//XCUIElementTypeStaticText[@name="Skip for now"]
${ACCOUNT_NAME_FIELD_IOS}       xpath=//XCUIElementTypeScrollView/XCUIElementTypeOther/XCUIElementTypeOther[2]/XCUIElementTypeTextField[2]
${FINISH_BUTTON_IOS}           xpath=//XCUIElementTypeStaticText[@name="Finish Account Creation"]
${NOT_NOW_BUTTON_PIN_IOS}    xpath=//XCUIElementTypeButton[@name="Not now"]
${TEST_ACCOUNT_NAME_IOS}       Ashish
${Pin_Not_Now_button_IOS}        xpath=//XCUIElementTypeStaticText[@name="Not now"]
${Start_Using_Pera_Wallet}        xpath=//XCUIElementTypeButton[@name="Start Using Pera Wallet"]
${Allow_Notification}        xpath=//XCUIElementTypeButton[@name="Allow"]
${Allow_Camera_IOS}        xpath=//XCUIElementTypeButton[@name="Allow"]
${CONFETTI_ANIMATION}        xpath=//XCUIElementTypeOther[@name="home.animation.confetti"]/XCUIElementTypeOther
${Don’t_Allow_IOS}        accessibility_id=Don’t Allow
${PORTFOLIO_VALUE}        accessibility_id=Portfolio Value
${PLUS_ADD_BUTTON}        accessibility_id=icon management