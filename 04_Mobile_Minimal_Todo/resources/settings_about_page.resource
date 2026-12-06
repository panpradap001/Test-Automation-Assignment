*** Settings ***
Documentation     Page Object keywords and locators for Settings and About screens.
Library           AppiumLibrary
Resource          config.resource

*** Variables ***
# Settings Screen
${NIGHT_MODE_ROW}               xpath=//android.widget.TextView[@text='Night Mode']
${NIGHT_MODE_ON_SUMMARY}        Night mode is on
${NIGHT_MODE_OFF_SUMMARY}       Night mode is off
${BTN_NAVIGATE_UP}              xpath=//android.widget.ImageButton[@content-desc='Navigate up']

# About Screen
${ABOUT_VERSION_TEXT}           id=${APP_PACKAGE}:id/aboutVersionTextView
${ABOUT_CONTACT_EMAIL}          id=${APP_PACKAGE}:id/aboutContactMe

*** Keywords ***
Toggle Night Mode
    [Documentation]    Taps the Night Mode preference row to toggle Dark/Light theme.
    Wait Until Element Is Visible    ${NIGHT_MODE_ROW}    ${TIMEOUT}
    Click Element    ${NIGHT_MODE_ROW}

Verify Night Mode Is Enabled
    [Documentation]    Verifies Night Mode summary displays 'Night mode is on'.
    Wait Until Page Contains    ${NIGHT_MODE_ON_SUMMARY}    ${TIMEOUT}

Verify Night Mode Is Disabled
    [Documentation]    Verifies Night Mode summary displays 'Night mode is off'.
    Wait Until Page Contains    ${NIGHT_MODE_OFF_SUMMARY}    ${TIMEOUT}

Return To Main Screen Via Toolbar
    [Documentation]    Taps the toolbar Back button to return to the Main screen.
    Wait Until Element Is Visible    ${BTN_NAVIGATE_UP}    ${TIMEOUT}
    Click Element    ${BTN_NAVIGATE_UP}

Verify About Screen Details
    [Documentation]    Verifies app name, version, developer info, and contact email on the About screen.
    Wait Until Element Is Visible    ${ABOUT_VERSION_TEXT}    ${TIMEOUT}
    Page Should Contain Text    Minimal
    ${version}=    Get Text    ${ABOUT_VERSION_TEXT}
    Should Be Equal As Strings    ${version}    Version: 1.2
    Page Should Contain Text    Made by Avjinder
    Expect Element    ${ABOUT_CONTACT_EMAIL}    visible
    ${email}=    Get Text    ${ABOUT_CONTACT_EMAIL}
    Should Be Equal As Strings    ${email}    avisekhon@gmail.com
