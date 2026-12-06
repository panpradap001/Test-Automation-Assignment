*** Settings ***
Documentation     Suite 4: Reminder notification at the scheduled time (real AlarmManager + system notification).
Resource          ../resources/config.resource
Resource          ../resources/main_page.resource
Resource          ../resources/add_todo_page.resource
Resource          ../resources/reminder_page.resource

Test Setup        Open Minimal Todo App
Test Teardown     Close Minimal Todo App

*** Test Cases ***
TC-30 Reminder Notification Opens Reminder Screen And Remove Deletes Todo
    [Documentation]    A reminder set about 1.5 minutes ahead must show a notification no later than 1 minute after that time.
    ...                Tapping the notification opens the Reminder screen; Remove deletes the todo.
    [Tags]    reminder    notification    slow
    ${reminder_time}=    Get Reminder Time Seconds Ahead    90
    Create Todo With Reminder Today    Notify Me    ${reminder_time}
    Wait For Notification On Time And Open It    Notify Me    ${reminder_time}
    Verify Reminder Screen Shows Todo    Notify Me
    Tap Remove On Reminder Screen
    Relaunch Minimal Todo App Keeping Data
    Verify Todo Item Is Not Visible    Notify Me
    Verify Empty Todo State Is Displayed
