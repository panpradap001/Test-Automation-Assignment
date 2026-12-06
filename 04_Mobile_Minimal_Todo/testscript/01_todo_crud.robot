*** Settings ***
Documentation     Suite 1: Create, edit, cancel, reorder and persist todo items.
Resource          ../resources/config.resource
Resource          ../resources/main_page.resource
Resource          ../resources/add_todo_page.resource

Test Setup        Open Minimal Todo App
Test Teardown     Close Minimal Todo App

*** Variables ***
${LONG_TITLE}     Prepare slides and demo script for the Robot Framework interview

*** Test Cases ***
TC-01 Verify Empty State On First Launch
    [Documentation]    With no data, the Main screen shows the empty-state message and the '+' button.
    [Tags]    smoke    main
    Verify Main Screen Is Loaded
    Verify Empty Todo State Is Displayed

TC-02 Create Todo With Title Only
    [Documentation]    A todo created with only a title is shown on the Main screen and the empty state disappears.
    [Tags]    smoke    crud
    Tap Add Todo Button
    Verify Add Todo Screen Is Loaded
    Enter Todo Title    Buy Milk
    Tap Save Todo Button
    Verify Add Todo Screen Is Closed
    Verify Todo Item Is Visible    Buy Milk
    Verify Todo Card Has No Reminder    Buy Milk
    Verify Empty Todo State Is Not Displayed

TC-03 Create Multiple Todos Are Listed In Creation Order
    [Documentation]    New todos are appended to the bottom of the list.
    [Tags]    crud
    Create Todo    Prepare Interview
    Create Todo    Review Robot Framework
    Verify Todo Item Count Is    2
    Verify Todo Item Is Above Target    Prepare Interview    Review Robot Framework

TC-04 Create Todo With Long Title
    [Documentation]    Boundary: a 65-character title is accepted in full (the release APK has no length limit) and saved without truncation.
    [Tags]    boundary    crud
    Tap Add Todo Button
    Enter Todo Title    ${LONG_TITLE}
    Verify Todo Title Value    ${LONG_TITLE}
    Tap Save Todo Button
    Verify Todo Item Is Visible    ${LONG_TITLE}

TC-05 Create Todo With Thai Text Symbols And Emoji
    [Documentation]    Unicode (Thai), special characters and emoji are saved and displayed correctly.
    [Tags]    crud    unicode
    Create Todo    ซื้อนม & ขนม 🥛 #1

TC-06 First Letter Of Title Is Capitalized On Save
    [Documentation]    AddToDoFragment.makeResult() upper-cases the first character of the title.
    [Tags]    crud    formatting
    Tap Add Todo Button
    Enter Todo Title    buy bread
    Tap Save Todo Button
    Verify Todo Item Is Visible    Buy bread
    Verify Todo Item Is Not Visible    buy bread

TC-07 Edit Existing Todo Title
    [Documentation]    Tapping a todo opens it for editing; the new title replaces the old one (no duplicate is created).
    [Tags]    smoke    crud
    Create Todo    Buy Milk
    Open Todo Item By Title    Buy Milk
    Verify Todo Title Value    Buy Milk
    Enter Todo Title    Buy Oat Milk
    Tap Save Todo Button
    Verify Todo Item Is Visible    Buy Oat Milk
    Verify Todo Item Is Not Visible    Buy Milk
    Verify Todo Item Count Is    1

TC-08 Cancel Creating Todo With Close Button
    [Documentation]    Tapping 'X' on a new todo discards it.
    [Tags]    crud    navigation
    Tap Add Todo Button
    Enter Todo Title    Temp Task
    Tap Close Todo Button
    Verify Add Todo Screen Is Closed
    Verify Todo Item Is Not Visible    Temp Task
    Verify Empty Todo State Is Displayed

TC-09 Cancel Editing Todo Keeps Original Title
    [Documentation]    Tapping 'X' while editing discards the changes and keeps the original title.
    [Tags]    crud    navigation
    Create Todo    Original Task
    Open Todo Item By Title    Original Task
    Enter Todo Title    Modified Task
    Tap Close Todo Button
    Verify Add Todo Screen Is Closed
    Verify Todo Item Is Visible    Original Task
    Verify Todo Item Is Not Visible    Modified Task

TC-10 Reorder Todos With Long Press And Drag
    [Documentation]    Long-press + drag (ItemTouchHelper) moves a todo to a new position.
    [Tags]    crud    gesture
    Create Todo    First Task
    Create Todo    Second Task
    Verify Todo Item Is Above Target    First Task     Second Task
    Drag Todo Item Below Target    First Task    Second Task
    Verify Todo Item Is Above Target    Second Task    First Task

TC-11 Created And Edited Todos Persist After App Relaunch
    [Documentation]    Todos are written to todoitems.json in onPause(); after a relaunch they are still there, including edits.
    [Tags]    smoke    persistence
    Create Todo    Persistent Task
    Create Todo    Draft Task
    Open Todo Item By Title    Draft Task
    Enter Todo Title    Final Task
    Tap Save Todo Button
    Relaunch Minimal Todo App Keeping Data
    Verify Todo Item Is Visible    Persistent Task
    Verify Todo Item Is Visible    Final Task
    Verify Todo Item Is Not Visible    Draft Task
    Verify Todo Item Count Is    2
