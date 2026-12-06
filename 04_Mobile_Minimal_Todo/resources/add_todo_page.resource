*** Settings ***
Documentation     Page Object keywords and locators for Add/Edit Todo Screen (AddToDoActivity),
...               including the Material Date Picker and Time Picker dialogs.
Library           AppiumLibrary
Resource          config.resource
Resource          main_page.resource

*** Variables ***
${INPUT_TODO_TITLE}         id=${APP_PACKAGE}:id/userToDoEditText
${SWITCH_REMIND_ME}         id=${APP_PACKAGE}:id/toDoHasDateSwitchCompat
${INPUT_REMINDER_DATE}      id=${APP_PACKAGE}:id/newTodoDateEditText
${INPUT_REMINDER_TIME}      id=${APP_PACKAGE}:id/newTodoTimeEditText
${TXT_REMINDER_SUMMARY}     id=${APP_PACKAGE}:id/newToDoDateTimeReminderTextView
${BTN_SAVE_TODO}            id=${APP_PACKAGE}:id/makeToDoFloatingActionButton
${BTN_CLOSE_TODO}           accessibility_id=Navigate up
${PAST_DATE_WARNING}        The date you entered is in the past.
${EMPTY_TITLE_ERROR}        Please enter a Todo

# Date / Time picker dialogs (wdullaer MaterialDateTimePicker)
${PICKER_OK_BTN}            id=${APP_PACKAGE}:id/ok
${PICKER_CANCEL_BTN}        id=${APP_PACKAGE}:id/cancel
${DATE_PICKER_ANIMATOR}     id=${APP_PACKAGE}:id/animator
${TIME_PICKER_DIAL_ID}      ${APP_PACKAGE}:id/time_picker
${TIME_PICKER_HOURS}        id=${APP_PACKAGE}:id/hours
${TIME_PICKER_MINUTES}      id=${APP_PACKAGE}:id/minutes
${TIME_PICKER_AMPM_LABEL}   id=${APP_PACKAGE}:id/ampm_label
${TIME_PICKER_AMPM_BTN}     id=${APP_PACKAGE}:id/ampm_hitspace

*** Keywords ***
# ---------------------------------------------------------------- Flows
Create Todo
    [Documentation]    Precondition helper: creates a todo with the given title and returns to the Main screen.
    [Arguments]    ${title}
    Tap Add Todo Button
    Enter Todo Title    ${title}
    Tap Save Todo Button
    Verify Todo Item Is Visible    ${title}

Create Todo With Reminder
    [Documentation]    Precondition helper: creates a todo with a reminder on the given date and time.
    ...                Returns the dictionary of expected reminder texts (see MobileHelper.Build Reminder Texts).
    [Arguments]    ${title}    ${date}    ${hour}    ${minute}    ${ampm}
    Tap Add Todo Button
    Enter Todo Title    ${title}
    Toggle Remind Me Switch
    Select Date In Date Picker    ${date}
    Set Time In Time Picker    ${hour}    ${minute}    ${ampm}
    ${expected}=    Build Reminder Texts    ${date}    ${hour}    ${minute}    ${ampm}
    Tap Save Todo Button
    Verify Todo Card Reminder Is    ${title}    ${expected}[card]
    RETURN    ${expected}

Create Todo With Reminder Today
    [Documentation]    Precondition helper: creates a todo with a reminder today at `reminder_time` (a datetime)
    ...                and verifies the Summary and the card show that time.
    [Arguments]    ${title}    ${reminder_time}
    ${hour}    ${minute}    ${ampm}=    Get Time Parts    ${reminder_time}
    ${expected}=    Build Reminder Texts    ${reminder_time}
    Tap Add Todo Button
    Enter Todo Title    ${title}
    Toggle Remind Me Switch
    Set Time In Time Picker    ${hour}    ${minute}    ${ampm}
    Verify Reminder Summary Is    ${expected}[summary]
    Tap Save Todo Button
    Verify Todo Card Reminder Is    ${title}    ${expected}[card]

# ---------------------------------------------------------------- Screen
Verify Add Todo Screen Is Loaded
    [Documentation]    Confirms the Add/Edit Todo screen is displayed.
    Wait Until Element Is Visible    ${INPUT_TODO_TITLE}    ${TIMEOUT}

Verify Add Todo Screen Is Closed
    [Documentation]    Confirms the Add/Edit Todo screen has been closed (back on Main screen).
    Wait Until Page Does Not Contain Element    ${INPUT_TODO_TITLE}    ${TIMEOUT}
    Verify Main Screen Is Loaded

Enter Todo Title
    [Documentation]    Clears and inputs text into the Todo Title field.
    [Arguments]    ${title}
    Wait Until Element Is Visible    ${INPUT_TODO_TITLE}    ${TIMEOUT}
    Clear Text    ${INPUT_TODO_TITLE}
    Input Text    ${INPUT_TODO_TITLE}    ${title}

Clear Todo Title
    [Documentation]    Clears all text from the Todo Title field.
    Wait Until Element Is Visible    ${INPUT_TODO_TITLE}    ${TIMEOUT}
    Clear Text    ${INPUT_TODO_TITLE}

Verify Todo Title Value
    [Documentation]    Asserts the current text inside the Title EditText.
    [Arguments]    ${expected_title}
    Wait Until Element Is Visible    ${INPUT_TODO_TITLE}    ${TIMEOUT}    # screen slide-in animation
    ${actual}=    Get Text    ${INPUT_TODO_TITLE}
    Should Be Equal As Strings    ${actual}    ${expected_title}

Empty Title Error Should Be Shown
    [Documentation]    Expected behaviour from the source code: Save with an empty title keeps the Add/Edit screen open
    ...                and shows the inline error 'Please enter a Todo' on the title field.
    Sleep    1s    # give the screen time to close if the app discards the todo instead of validating it
    ${still_open}=    Run Keyword And Return Status    Expect Element    ${INPUT_TODO_TITLE}    visible
    Should Be True    ${still_open}
    ...    msg=KNOWN DEFECT: Add/Edit screen closed without showing the inline error '${EMPTY_TITLE_ERROR}'
    Page Should Contain Text    ${EMPTY_TITLE_ERROR}

Tap Save Todo Button
    [Documentation]    Taps the Save (Send) FAB button.
    Wait Until Element Is Visible    ${BTN_SAVE_TODO}    ${TIMEOUT}
    Click Element    ${BTN_SAVE_TODO}

Tap Close Todo Button
    [Documentation]    Taps the top-left 'X' button to cancel and return to Main screen.
    Wait Until Element Is Visible    ${BTN_CLOSE_TODO}    ${TIMEOUT}
    Click Element    ${BTN_CLOSE_TODO}

# ---------------------------------------------------------------- Reminder fields
Toggle Remind Me Switch
    [Documentation]    Clicks the Remind Me SwitchCompat control.
    Wait Until Element Is Visible    ${SWITCH_REMIND_ME}    ${TIMEOUT}
    Click Element    ${SWITCH_REMIND_ME}

Verify Reminder Controls Are Visible
    [Documentation]    Verifies Date, Time, and Reminder summary become visible when Remind Me is ON.
    Wait Until Element Is Visible    ${INPUT_REMINDER_DATE}     ${TIMEOUT}
    Wait Until Element Is Visible    ${INPUT_REMINDER_TIME}     ${TIMEOUT}
    Wait Until Element Is Visible    ${TXT_REMINDER_SUMMARY}    ${TIMEOUT}

Verify Reminder Controls Are Hidden
    [Documentation]    Verifies Date and Time inputs are hidden when Remind Me is OFF.
    Wait Until Page Does Not Contain Element    ${INPUT_REMINDER_DATE}    ${TIMEOUT}
    Wait Until Page Does Not Contain Element    ${INPUT_REMINDER_TIME}    ${TIMEOUT}

Verify Reminder Date Field Is
    [Arguments]    ${expected}
    Wait Until Element Is Visible    ${INPUT_REMINDER_DATE}    ${TIMEOUT}
    ${actual}=    Get Text    ${INPUT_REMINDER_DATE}
    Should Be Equal As Strings    ${actual}    ${expected}

Verify Reminder Time Field Is
    [Arguments]    ${expected}
    Wait Until Element Is Visible    ${INPUT_REMINDER_TIME}    ${TIMEOUT}
    ${actual}=    Get Text    ${INPUT_REMINDER_TIME}
    Should Be Equal As Strings    ${actual}    ${expected}

Verify Reminder Summary Is
    [Arguments]    ${expected}
    Wait Until Element Is Visible    ${TXT_REMINDER_SUMMARY}    ${TIMEOUT}
    ${actual}=    Get Text    ${TXT_REMINDER_SUMMARY}
    Should Be Equal As Strings    ${actual}    ${expected}

Verify Reminder Fields Match
    [Documentation]    Verifies Date field, Time field and Summary against a dictionary from Build Reminder Texts.
    [Arguments]    ${expected}
    Verify Reminder Date Field Is    ${expected}[date_field]
    Verify Reminder Time Field Is    ${expected}[time_field]
    Verify Reminder Summary Is       ${expected}[summary]

Get Reminder Field Values
    [Documentation]    Returns the current Date field, Time field and Summary texts.
    ${date}=       Get Text    ${INPUT_REMINDER_DATE}
    ${time}=       Get Text    ${INPUT_REMINDER_TIME}
    ${summary}=    Get Text    ${TXT_REMINDER_SUMMARY}
    RETURN    ${date}    ${time}    ${summary}

Hide Keyboard If Shown
    [Documentation]    When an existing todo is opened, the title field is focused and the soft keyboard covers
    ...                the lower half of the picker dialogs, so taps there are lost. Hide it before opening a picker.
    ${shown}=    Is Keyboard Shown
    IF    ${shown}    Hide Keyboard

# ---------------------------------------------------------------- Date picker
Open And Cancel Date Picker
    [Documentation]    Opens the Date Picker dialog and dismisses it with Cancel.
    Click Element    ${INPUT_REMINDER_DATE}
    Wait Until Element Is Visible    ${DATE_PICKER_ANIMATOR}    ${TIMEOUT}
    Click Element    ${PICKER_CANCEL_BTN}
    Wait Until Page Does Not Contain Element    ${DATE_PICKER_ANIMATOR}    ${TIMEOUT}

Select Date In Date Picker
    [Documentation]    Opens the Date Picker, scrolls month by month until the given date is visible,
    ...                taps it and confirms with OK. Day cells are identified by content-desc, e.g. '15 January 2027'.
    [Arguments]    ${date}
    ${texts}=    Build Reminder Texts    ${date}
    ${day_cell}=    Set Variable    xpath=//*[@content-desc='${texts}[picker_desc]']
    Hide Keyboard If Shown
    Click Element    ${INPUT_REMINDER_DATE}
    Wait Until Element Is Visible    ${DATE_PICKER_ANIMATOR}    ${TIMEOUT}
    FOR    ${i}    IN RANGE    4
        ${found}=    Run Keyword And Return Status    Expect Element    ${day_cell}    visible
        IF    ${found}    BREAK
        Swipe Date Picker To Next Month
    END
    Click Element    ${day_cell}
    Click Element    ${PICKER_OK_BTN}
    Wait Until Page Does Not Contain Element    ${DATE_PICKER_ANIMATOR}    ${TIMEOUT}

Swipe Date Picker To Next Month
    [Documentation]    The month list scrolls vertically; swiping up moves to the next month.
    ${loc}=     Get Element Location    ${DATE_PICKER_ANIMATOR}
    ${size}=    Get Element Size        ${DATE_PICKER_ANIMATOR}
    ${cx}=      Evaluate    int(${loc['x']} + ${size['width']} * 0.50)
    ${sy}=      Evaluate    int(${loc['y']} + ${size['height']} * 0.80)
    ${ey}=      Evaluate    int(${loc['y']} + ${size['height']} * 0.20)
    Swipe    start_x=${cx}    start_y=${sy}    end_x=${cx}    end_y=${ey}    duration=500ms
    Sleep    0.5s    # wait for the month list to settle after the fling

# ---------------------------------------------------------------- Time picker
Open And Cancel Time Picker
    [Documentation]    Opens the Time Picker dialog and dismisses it with Cancel.
    Click Element    ${INPUT_REMINDER_TIME}
    Wait Until Element Is Visible    ${TIME_PICKER_HOURS}    ${TIMEOUT}
    Click Element    ${PICKER_CANCEL_BTN}
    Wait Until Page Does Not Contain Element    ${TIME_PICKER_HOURS}    ${TIMEOUT}

Set Time In Time Picker
    [Documentation]    Opens the Time Picker and sets an exact time (12-hour device format), e.g. 9 45 PM.
    ...                The radial clock has no element per number, so the value is tapped by angle
    ...                (relative to the dial size, so it works on any screen size). The header is verified before OK.
    [Arguments]    ${hour}    ${minute}    ${ampm}
    Hide Keyboard If Shown
    Click Element    ${INPUT_REMINDER_TIME}
    Wait Until Element Is Visible    ${TIME_PICKER_HOURS}    ${TIMEOUT}
    Sleep    0.5s    # wait for the dialog open animation; taps on the dial during it are ignored
    ${expected_minute}=    Evaluate    f"{int(${minute}):02d}"
    Wait Until Keyword Succeeds    3x    0.3s    Select Value On Time Dial    ${TIME_PICKER_HOURS}      ${hour}      hour
    Click Element    ${TIME_PICKER_MINUTES}
    Sleep    0.3s    # dial switch animation
    Select Minute On Time Dial    ${TIME_PICKER_DIAL_ID}    ${APP_PACKAGE}:id/minutes    ${minute}
    ${current_ampm}=    Get Text    ${TIME_PICKER_AMPM_LABEL}
    IF    '${current_ampm}' != '${ampm}'    Click Element    ${TIME_PICKER_AMPM_BTN}
    Element Text Should Be    ${TIME_PICKER_HOURS}         ${hour}
    Element Text Should Be    ${TIME_PICKER_MINUTES}       ${expected_minute}
    Element Text Should Be    ${TIME_PICKER_AMPM_LABEL}    ${ampm}
    Click Element    ${PICKER_OK_BTN}
    Wait Until Page Does Not Contain Element    ${TIME_PICKER_HOURS}    ${TIMEOUT}

Select Value On Time Dial
    [Documentation]    Switches the dial to hours/minutes via the header button, taps the value, and checks the header shows it.
    [Arguments]    ${header_button}    ${value}    ${unit}
    Click Element    ${header_button}
    Sleep    0.3s    # dial switch animation
    Tap Time Dial    ${TIME_PICKER_DIAL_ID}    ${value}    ${unit}
    ${expected}=    Evaluate    f"{int(${value}):02d}" if '${unit}' == 'minute' else str(int(${value}))
    Element Text Should Be    ${header_button}    ${expected}
