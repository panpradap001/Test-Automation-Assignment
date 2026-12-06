*** Settings ***
Documentation     Shared Appium configuration and lifecycle keywords for Minimal-Todo.
Library           AppiumLibrary
Library           ${CURDIR}${/}..${/}libraries${/}MobileHelper.py

*** Variables ***
${APPIUM_SERVER}        http://127.0.0.1:4723
${PLATFORM_NAME}        Android
${AUTOMATION_NAME}      UiAutomator2
${DEVICE_NAME}          Android Emulator
${APP_PACKAGE}          com.avjindersinghsekhon.minimaltodo
${APP_ACTIVITY}         com.example.avjindersinghsekhon.toodle.MainActivity
${TIMEOUT}              10s

*** Keywords ***
Open Minimal Todo App
    [Documentation]    Opens Minimal-Todo with a clean app state (clears app data without reinstalling APK).
    Open Application    ${APPIUM_SERVER}
    ...    platformName=${PLATFORM_NAME}
    ...    automationName=${AUTOMATION_NAME}
    ...    deviceName=${DEVICE_NAME}
    ...    appPackage=${APP_PACKAGE}
    ...    appActivity=${APP_ACTIVITY}
    ...    noReset=${TRUE}
    ...    autoGrantPermissions=${TRUE}
    ...    settings[waitForIdleTimeout]=${500}
    Run Keyword And Ignore Error    Press Keycode    ${224}
    Execute Script    mobile: clearApp    appId=${APP_PACKAGE}
    Grant Notification Permission
    Activate Application    ${APP_PACKAGE}
    Dismiss System Dialogs If Present

Grant Notification Permission
    [Documentation]    clearApp also resets runtime permissions, so Android 13+ may show the
    ...                'Allow Minimal to send you notifications?' popup at any moment (e.g. over the About screen).
    ...                Granting POST_NOTIFICATIONS up front prevents the popup. Ignored on Android < 13.
    Run Keyword And Ignore Error    Execute Script    mobile: changePermissions
    ...    permissions=android.permission.POST_NOTIFICATIONS    appPackage=${APP_PACKAGE}    action=grant

Relaunch Minimal Todo App Keeping Data
    [Documentation]    Presses Home so onPause() saves todos to disk, then kills and relaunches the app.
    Press Keycode    ${3}
    Sleep    1s
    Terminate Application    ${APP_PACKAGE}
    Activate Application    ${APP_PACKAGE}
    Dismiss System Dialogs If Present

Dismiss System Dialogs If Present
    [Documentation]    Skips cleanly if no startup popup exists; otherwise dismisses system/permission/ANR dialogs via real touch gesture.
    ${dialog_xpath}=    Set Variable    //android.widget.Button[@text='Allow' or @text='While using the app' or @text='OK' or @text='Close app']
    ${fab_xpath}=       Set Variable    //*[@resource-id='${APP_PACKAGE}:id/addToDoItemFAB']
    FOR    ${i}    IN RANGE    6
        ${fab_count}=    Get Matching Xpath Count    ${fab_xpath}
        IF    int(${fab_count}) > 0
            BREAK
        END
        ${dialog_count}=    Get Matching Xpath Count    ${dialog_xpath}
        IF    int(${dialog_count}) > 0
            ${ok}=    Run Keyword And Return Status    Expect Element    xpath=${dialog_xpath}    visible
            IF    ${ok}
                ${loc}=     Get Element Location    xpath=${dialog_xpath}
                ${size}=    Get Element Size        xpath=${dialog_xpath}
                ${tap_x}=   Evaluate    int(${loc['x']} + ${size['width']} * 0.50)
                ${tap_y}=   Evaluate    int(${loc['y']} + ${size['height']} * 0.50)
                ${tapped}=  Run Keyword And Return Status    Execute Script    mobile: clickGesture    x=${tap_x}    y=${tap_y}
                IF    not ${tapped}
                    Run Keyword And Ignore Error    Click Element    xpath=${dialog_xpath}
                END
            END
            Sleep    0.5s
        ELSE
            Sleep    0.5s
        END
    END

Close Minimal Todo App
    [Documentation]    Closes the active Appium session if open.
    Run Keyword And Ignore Error    Close Application
