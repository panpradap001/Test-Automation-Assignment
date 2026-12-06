*** Settings ***
Documentation     Suite 2: Title validation, swipe-to-delete and undo.
Resource          ../resources/config.resource
Resource          ../resources/main_page.resource
Resource          ../resources/add_todo_page.resource

Test Setup        Open Minimal Todo App
Test Teardown     Close Minimal Todo App

*** Test Cases ***
TC-12 Saving New Todo With Empty Title Shows Inline Error
    [Documentation]    Negative: tapping Save with an empty title must keep the Add screen open and show the inline error
    ...                'Please enter a Todo' (AddToDoFragment: setError(R.string.todo_error)). No empty todo is created.
    ...                KNOWN DEFECT (release APK is an older build): the screen closes silently without any error.
    [Tags]    negative    validation    known-defect
    Tap Add Todo Button
    Verify Add Todo Screen Is Loaded
    Tap Save Todo Button
    Empty Title Error Should Be Shown
    Tap Close Todo Button
    Verify Add Todo Screen Is Closed
    Verify Todo Item Count Is    0
    Verify Empty Todo State Is Displayed

TC-13 Saving Edited Todo With Empty Title Shows Inline Error And Keeps Original
    [Documentation]    Negative: clearing the title of an existing todo and tapping Save must show the inline error
    ...                'Please enter a Todo' and must NOT overwrite or delete the original todo.
    ...                KNOWN DEFECT (release APK): the screen closes silently; the original title is kept but the user gets no feedback.
    [Tags]    negative    validation    known-defect
    Create Todo    Keep Original
    Open Todo Item By Title    Keep Original
    Clear Todo Title
    Tap Save Todo Button
    Empty Title Error Should Be Shown
    Tap Close Todo Button
    Verify Add Todo Screen Is Closed
    Verify Todo Item Is Visible    Keep Original
    Verify Todo Item Count Is    1

TC-14 Whitespace Only Title Should Not Create Todo
    [Documentation]    Negative: a title of only spaces should be treated as empty.
    ...                KNOWN DEFECT: the app checks length() without trim(), so a blank todo is created.
    ...                Run with --skiponfailure known-defect to report this as SKIP instead of FAIL.
    [Tags]    negative    validation    known-defect
    Tap Add Todo Button
    Enter Todo Title    ${SPACE}${SPACE}${SPACE}
    Tap Save Todo Button
    Verify Add Todo Screen Is Closed
    ${count}=    Get Matching Xpath Count    //*[@resource-id='${ITEM_TITLE_ID}']
    Should Be Equal As Integers    ${count}    0
    ...    msg=KNOWN DEFECT: whitespace-only title was saved as a blank todo (expected 0 todos, found ${count})

TC-15 Swipe To Delete Todo Permanently
    [Documentation]    Swiping the only todo deletes it, the empty state returns, and it stays deleted after relaunch.
    [Tags]    smoke    delete    persistence
    Create Todo    Delete Me
    Swipe To Delete Todo By Title    Delete Me
    Verify Todo Item Is Not Visible    Delete Me
    Verify Empty Todo State Is Displayed
    Relaunch Minimal Todo App Keeping Data
    Verify Todo Item Is Not Visible    Delete Me
    Verify Empty Todo State Is Displayed

TC-16 Delete One Todo Keeps Remaining Todos
    [Documentation]    Deleting one todo from a list leaves the other todos untouched.
    [Tags]    delete
    Create Todo    Task Keep
    Create Todo    Task Remove
    Swipe To Delete Todo By Title    Task Remove
    Verify Todo Item Is Not Visible    Task Remove
    Verify Todo Item Is Visible    Task Keep
    Verify Todo Item Count Is    1

TC-17 Undo Delete Restores Todo At Original Position And Persists
    [Documentation]    UNDO on the 'Deleted' snackbar puts the todo back at its original position; it is still there after relaunch.
    [Tags]    smoke    delete    undo    persistence
    Create Todo    Task A
    Create Todo    Task B
    Swipe To Delete Todo By Title    Task A
    Verify Todo Item Is Not Visible    Task A
    Verify Deleted Snackbar And Tap Undo
    Verify Todo Item Is Above Target    Task A    Task B
    Relaunch Minimal Todo App Keeping Data
    Verify Todo Item Is Above Target    Task A    Task B
    Verify Todo Item Count Is    2
