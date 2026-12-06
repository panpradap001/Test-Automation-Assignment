*** Settings ***
Documentation     Page Object keywords for the system notification and the Reminder screen (ReminderActivity).
Library           AppiumLibrary
Resource          config.resource

*** Variables ***
${REMINDER_TODO_TEXT}       id=${APP_PACKAGE}:id/toDoReminderTextViewBody
${REMINDER_REMOVE_BTN}      id=${APP_PACKAGE}:id/toDoReminderRemoveButton
${REMINDER_SNOOZE_SPINNER}  id=${APP_PACKAGE}:id/todoReminderSnoozeSpinner

*** Keywords ***
Get Reminder Time Seconds Ahead
    [Documentation]    Returns the first full minute at least `seconds` after the device time (e.g. 10:00:20 + 90 s -> 10:02).
    ...                Skips the test when that time falls on tomorrow (too close to midnight).
    [Arguments]    ${seconds}
    ${reminder_time}=    Get Next Reminder Slot    lead_seconds=${seconds}
    ${now}=    Get Device Datetime
    Skip If    $reminder_time.date() != $now.date()    Reminder time falls on tomorrow (run is too close to midnight).
    RETURN    ${reminder_time}

Wait For Notification And Open It
    [Documentation]    Opens the notification shade, waits up to `timeout` for a notification with the todo title and taps it.
    ...                Matches only the notification title (android:id/title), not the todo card behind the shade.
    [Arguments]    ${title}    ${timeout}
    ${notification}=    Set Variable    xpath=//*[@resource-id='android:id/title' and @text="${title}"]
    Open Notifications
    Wait Until Element Is Visible    ${notification}    ${timeout}
    Click Element    ${notification}

Wait For Notification On Time And Open It
    [Documentation]    The notification must appear no later than the scheduled time + `grace` (default 1 minute);
    ...                otherwise the test fails with the scheduled time in the message.
    [Arguments]    ${title}    ${scheduled}    ${grace_seconds}=60
    ${seconds}=    Get Seconds Until    ${scheduled}    grace_seconds=${grace_seconds}
    ${scheduled_text}=    Evaluate    $scheduled.strftime('%H:%M')
    ${arrived}=    Run Keyword And Return Status    Wait For Notification And Open It    ${title}    ${seconds}s
    IF    not ${arrived}
        Fail    Notification '${title}' did not appear by ${scheduled_text} + ${grace_seconds}s (scheduled ${scheduled_text})
    END

Verify Reminder Screen Shows Todo
    [Documentation]    The Reminder screen shows the todo title, the Remove button and the Snooze options.
    [Arguments]    ${title}
    Wait Until Element Is Visible    ${REMINDER_TODO_TEXT}    ${TIMEOUT}
    Element Text Should Be    ${REMINDER_TODO_TEXT}    ${title}
    Expect Element    ${REMINDER_REMOVE_BTN}       visible
    Expect Element    ${REMINDER_SNOOZE_SPINNER}   visible

Tap Remove On Reminder Screen
    Click Element    ${REMINDER_REMOVE_BTN}
    Wait Until Page Does Not Contain Element    ${REMINDER_REMOVE_BTN}    ${TIMEOUT}
