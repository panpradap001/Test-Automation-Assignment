*** Settings ***
Test Tags       q2
Documentation     Q2: Login tests for http://the-internet.herokuapp.com/login
Library           SeleniumLibrary
Test Setup        Open Login Page
Test Teardown     Close Browser

*** Variables ***
${URL}                  http://the-internet.herokuapp.com/login
${BROWSER}              chrome
${BROWSER_OPTIONS}      ${NONE}    # CI passes headless options, e.g. add_argument("--headless=new")
${VALID_USERNAME}       tomsmith
${VALID_PASSWORD}       SuperSecretPassword!
${WRONG_PASSWORD}       Password!
${UNKNOWN_USERNAME}     tomholland

${LOGIN_HEADER}         xpath=//h2[normalize-space()='Login Page']
${INPUT_USERNAME}       id=username
${INPUT_PASSWORD}       id=password
${BTN_LOGIN}            css=button[type='submit']
${BTN_LOGOUT}           css=a[href='/logout']
${FLASH_MESSAGE}        id=flash

*** Keywords ***
Open Login Page
    Open Browser    ${URL}    ${BROWSER}    options=${BROWSER_OPTIONS}
    Maximize Browser Window
    Login Page Should Be Shown

Login Page Should Be Shown
    Wait Until Element Is Visible    ${LOGIN_HEADER}    10s
    Location Should Contain    the-internet.herokuapp.com/login    # site redirects http -> https

Login With
    [Arguments]    ${username}    ${password}
    Input Text        ${INPUT_USERNAME}    ${username}
    Input Password    ${INPUT_PASSWORD}    ${password}
    Click Button      ${BTN_LOGIN}

Flash Message Should Contain
    [Arguments]    ${expected}
    Wait Until Element Is Visible    ${FLASH_MESSAGE}    10s
    Element Should Contain    ${FLASH_MESSAGE}    ${expected}

*** Test Cases ***
Login Success
    [Documentation]    Users can login with a correct username and password, then logout back to the Login page.
    Login With    ${VALID_USERNAME}    ${VALID_PASSWORD}
    Flash Message Should Contain    You logged into a secure area!
    Click Element    ${BTN_LOGOUT}
    Login Page Should Be Shown
    Flash Message Should Contain    You logged out of the secure area!

Login Failed - Password Incorrect
    [Documentation]    Login fails when the username is correct but the password is wrong.
    Login With    ${VALID_USERNAME}    ${WRONG_PASSWORD}
    Flash Message Should Contain    Your password is invalid!

Login Failed - Username Not Found
    [Documentation]    Login fails when the username does not exist.
    Login With    ${UNKNOWN_USERNAME}    ${WRONG_PASSWORD}
    Flash Message Should Contain    Your username is invalid!
