*** Settings ***
Documentation     Suite 3: Reminder (date & time), Settings (Night Mode) and About screen.
...               Precondition: the device uses the 12-hour clock and English locale (Android emulator default).
Resource          ../resources/config.resource
Resource          ../resources/main_page.resource
Resource          ../resources/add_todo_page.resource
Resource          ../resources/settings_about_page.resource

Test Setup        Open Minimal Todo App
Test Teardown     Close Minimal Todo App

*** Test Cases ***
TC-18 Remind Me Switch Shows And Hides Date And Time
    [Documentation]    Date, Time and Summary are hidden by default, shown when Remind Me is ON and hidden again when OFF.
    [Tags]    reminder    ui
    Tap Add Todo Button
    Verify Reminder Controls Are Hidden
    Toggle Remind Me Switch
    Verify Reminder Controls Are Visible
    Toggle Remind Me Switch
    Verify Reminder Controls Are Hidden

TC-19 Default Reminder Is Today At Next Full Hour
    [Documentation]    With Remind Me ON and nothing changed, the reminder defaults to today at (current hour + 1):00,
    ...                and the same date/time is shown on the todo card after saving.
    [Tags]    smoke    reminder
    Tap Add Todo Button
    Enter Todo Title    Default Reminder
    Toggle Remind Me Switch
    ${default}=     Get Default Reminder Datetime
    ${expected}=    Build Reminder Texts    ${default}
    Verify Reminder Date Field Is    Today
    Verify Reminder Time Field Is    ${expected}[time_field]
    Verify Reminder Summary Is       ${expected}[summary]
    Tap Save Todo Button
    Verify Todo Card Reminder Is    Default Reminder    ${expected}[card]

TC-20 Cancel Date And Time Pickers Keeps Reminder Unchanged
    [Documentation]    Opening the Date and Time pickers and pressing CANCEL does not change the reminder.
    [Tags]    reminder    ui
    Tap Add Todo Button
    Toggle Remind Me Switch
    Verify Reminder Controls Are Visible
    ${date_before}    ${time_before}    ${summary_before}=    Get Reminder Field Values
    Open And Cancel Date Picker
    Open And Cancel Time Picker
    Verify Reminder Date Field Is    ${date_before}
    Verify Reminder Time Field Is    ${time_before}
    Verify Reminder Summary Is       ${summary_before}

TC-21 Create Todo With Custom Reminder Date And Time
    [Documentation]    Selecting a date (15th of next month) and a time (9:45 PM) updates the Date field, Time field
    ...                and Summary, and the card on the Main screen shows exactly that date and time.
    [Tags]    smoke    reminder
    ${date}=        Get Future Date    15    months_ahead=1
    ${expected}=    Build Reminder Texts    ${date}    9    45    PM
    Tap Add Todo Button
    Enter Todo Title    Team Meeting
    Toggle Remind Me Switch
    Select Date In Date Picker    ${date}
    Set Time In Time Picker    9    45    PM
    Verify Reminder Fields Match    ${expected}
    Tap Save Todo Button
    Verify Todo Card Reminder Is    Team Meeting    ${expected}[card]

TC-22 Edit Reminder Date And Time Of Existing Todo
    [Documentation]    An existing reminder is loaded into the edit screen and can be changed to a new date and time.
    [Tags]    reminder    crud
    ${date_1}=    Get Future Date    15    months_ahead=1
    ${original}=    Create Todo With Reminder    Reschedule Task    ${date_1}    9    45    PM
    Open Todo Item By Title    Reschedule Task
    Verify Reminder Fields Match    ${original}
    ${date_2}=      Get Future Date    20    months_ahead=1
    ${updated}=     Build Reminder Texts    ${date_2}    10    30    AM
    Select Date In Date Picker    ${date_2}
    Set Time In Time Picker    10    30    AM
    Verify Reminder Fields Match    ${updated}
    Tap Save Todo Button
    Verify Todo Card Reminder Is    Reschedule Task    ${updated}[card]

TC-23 Remove Reminder From Existing Todo
    [Documentation]    Turning Remind Me OFF on an existing reminder removes the timestamp from the card.
    [Tags]    reminder    crud
    ${date}=    Get Future Date    15    months_ahead=1
    Create Todo With Reminder    Doctor Visit    ${date}    10    00    AM
    Open Todo Item By Title    Doctor Visit
    Verify Reminder Controls Are Visible
    Toggle Remind Me Switch
    Verify Reminder Controls Are Hidden
    Tap Save Todo Button
    Verify Todo Card Has No Reminder    Doctor Visit
    Verify Todo Item Count Is    1

TC-24 Reminder Persists After App Relaunch
    [Documentation]    After a relaunch the card shows the same reminder and the edit screen loads the same date/time.
    [Tags]    reminder    persistence
    ${date}=    Get Future Date    15    months_ahead=1
    ${expected}=    Create Todo With Reminder    Persistent Reminder    ${date}    8    15    PM
    Relaunch Minimal Todo App Keeping Data
    Verify Todo Card Reminder Is    Persistent Reminder    ${expected}[card]
    Open Todo Item By Title    Persistent Reminder
    Verify Reminder Fields Match    ${expected}

TC-25 Past Date Selected In Date Picker Is Ignored
    [Documentation]    Negative: choosing yesterday and pressing OK is rejected by AddToDoFragment.setDate();
    ...                the Date field stays 'Today' and the Summary is unchanged.
    [Tags]    reminder    negative
    ${now}=    Get Device Datetime
    Skip If    ${now.day} == 1    Yesterday is in the previous month on the 1st day; skipped to keep the test deterministic.
    Tap Add Todo Button
    Toggle Remind Me Switch
    ${date_before}    ${time_before}    ${summary_before}=    Get Reminder Field Values
    ${yesterday}=    Get Yesterday
    Select Date In Date Picker    ${yesterday}
    Verify Reminder Date Field Is    Today
    Verify Reminder Summary Is       ${summary_before}

TC-26 Reminder Time In The Past Shows Warning And Todo Is Not Saved
    [Documentation]    Negative: setting today's reminder to 12:00 AM (already passed) shows
    ...                'The date you entered is in the past.' and tapping Save does not create the todo.
    [Tags]    reminder    negative
    ${now}=    Get Device Datetime
    Skip If    ${now.hour} == 23    Between 23:00-23:59 the default reminder date is tomorrow, so 12:00 AM is not in the past.
    Tap Add Todo Button
    Enter Todo Title    Past Time Task
    Toggle Remind Me Switch
    Set Time In Time Picker    12    00    AM
    Verify Reminder Time Field Is    12:00 AM
    Verify Reminder Summary Is       ${PAST_DATE_WARNING}
    Tap Save Todo Button
    Verify Add Todo Screen Is Closed
    Verify Todo Item Is Not Visible    Past Time Task
    Verify Empty Todo State Is Displayed

TC-27 Turn Night Mode On And Off In Settings
    [Documentation]    Night Mode summary switches between on/off, and the setting is kept when leaving and reopening Settings.
    [Tags]    settings
    Navigate To Settings
    Verify Night Mode Is Disabled
    Toggle Night Mode
    Verify Night Mode Is Enabled
    Return To Main Screen Via Toolbar
    Verify Main Screen Is Loaded
    Navigate To Settings
    Verify Night Mode Is Enabled
    Toggle Night Mode
    Verify Night Mode Is Disabled

TC-28 Night Mode Persists After App Relaunch
    [Documentation]    Night Mode remains ON after the app is closed and reopened.
    [Tags]    settings    persistence
    Navigate To Settings
    Toggle Night Mode
    Verify Night Mode Is Enabled
    Return To Main Screen Via Toolbar
    Relaunch Minimal Todo App Keeping Data
    Navigate To Settings
    Verify Night Mode Is Enabled

TC-29 Verify About Screen Information
    [Documentation]    About shows app name, version 1.2, author and contact email, and Back returns to Main.
    [Tags]    about    navigation
    Navigate To About
    Verify About Screen Details
    Return To Main Screen Via Toolbar
    Verify Main Screen Is Loaded
