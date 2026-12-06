*** Settings ***
Documentation     Page Object keywords and locators for Main Screen (MainActivity / MainFragment).
Library           AppiumLibrary
Resource          config.resource

*** Variables ***
${MAIN_EMPTY_VIEW}          id=${APP_PACKAGE}:id/toDoEmptyView
${MAIN_EMPTY_TEXT}          You don't have any todos
${BTN_ADD_TODO_FAB}         id=${APP_PACKAGE}:id/addToDoItemFAB
${ITEM_TITLE_ID}            ${APP_PACKAGE}:id/toDoListItemTextview
${ITEM_ROW_ID}              ${APP_PACKAGE}:id/listItemLinearLayout
${ITEM_TIME_ID}             ${APP_PACKAGE}:id/todoListItemTimeTextView
${SNACKBAR_TEXT}            id=${APP_PACKAGE}:id/snackbar_text
${SNACKBAR_UNDO_BTN}        xpath=//android.widget.Button[@text='UNDO']
${BTN_MORE_OPTIONS}         accessibility_id=More options
${MENU_SETTINGS}            xpath=//android.widget.TextView[@text='Settings']
${MENU_ABOUT}               xpath=//android.widget.TextView[@text='About']

*** Keywords ***
# ---------------------------------------------------------------- Locator builders
Todo Title Locator
    [Arguments]    ${title}
    RETURN    xpath=//*[@resource-id='${ITEM_TITLE_ID}' and @text="${title}"]

Todo Card Time Locator
    [Documentation]    Reminder timestamp inside the card (row) that contains the given title.
    [Arguments]    ${title}
    RETURN    xpath=//*[@resource-id='${ITEM_ROW_ID}'][.//*[@text="${title}"]]//*[@resource-id='${ITEM_TIME_ID}']

# ---------------------------------------------------------------- Screen state
Verify Main Screen Is Loaded
    [Documentation]    Verifies the Main screen is visible via the Add Todo FAB.
    Wait Until Element Is Visible    ${BTN_ADD_TODO_FAB}    ${TIMEOUT}

Verify Empty Todo State Is Displayed
    [Documentation]    Verifies empty state graphic and text when there are no todos.
    Wait Until Element Is Visible    ${MAIN_EMPTY_VIEW}    ${TIMEOUT}
    Page Should Contain Text    ${MAIN_EMPTY_TEXT}

Verify Empty Todo State Is Not Displayed
    [Documentation]    Verifies the empty state view is hidden when at least one todo exists.
    Wait Until Page Does Not Contain Element    ${MAIN_EMPTY_VIEW}    ${TIMEOUT}

Verify Todo Item Count Is
    [Documentation]    Verifies the number of todo cards shown in the list.
    [Arguments]    ${expected}
    ${count}=    Get Matching Xpath Count    //*[@resource-id='${ITEM_TITLE_ID}']
    Should Be Equal As Integers    ${count}    ${expected}

Tap Add Todo Button
    [Documentation]    Taps the floating '+' button to open the Add Todo screen.
    Wait Until Element Is Visible    ${BTN_ADD_TODO_FAB}    ${TIMEOUT}
    Click Element    ${BTN_ADD_TODO_FAB}

# ---------------------------------------------------------------- Todo items
Verify Todo Item Is Visible
    [Documentation]    Verifies that a todo item with the given title appears in the list.
    [Arguments]    ${title}
    ${item}=    Todo Title Locator    ${title}
    Wait Until Element Is Visible    ${item}    ${TIMEOUT}

Verify Todo Item Is Not Visible
    [Documentation]    Verifies that a todo item with the given title is not present on screen.
    [Arguments]    ${title}
    ${item}=    Todo Title Locator    ${title}
    Wait Until Page Does Not Contain Element    ${item}    ${TIMEOUT}

Open Todo Item By Title
    [Documentation]    Taps an existing todo item in the list to edit it.
    [Arguments]    ${title}
    ${item}=    Todo Title Locator    ${title}
    Wait Until Element Is Visible    ${item}    ${TIMEOUT}
    Click Element    ${item}

Get Todo Card Reminder Text
    [Documentation]    Returns the reminder timestamp shown on the card of the given todo.
    [Arguments]    ${title}
    ${time_loc}=    Todo Card Time Locator    ${title}
    Wait Until Element Is Visible    ${time_loc}    ${TIMEOUT}
    ${text}=    Get Text    ${time_loc}
    RETURN    ${text}

Verify Todo Card Reminder Is
    [Documentation]    Verifies the exact reminder timestamp on the card, e.g. 'Jan 15, 2027  9:45 PM'.
    [Arguments]    ${title}    ${expected}
    ${actual}=    Get Todo Card Reminder Text    ${title}
    Should Be Equal As Strings    ${actual}    ${expected}

Verify Todo Card Has No Reminder
    [Documentation]    Verifies the card of the given todo shows no reminder timestamp.
    [Arguments]    ${title}
    Verify Todo Item Is Visible    ${title}
    ${time_loc}=    Todo Card Time Locator    ${title}
    Wait Until Page Does Not Contain Element    ${time_loc}    ${TIMEOUT}

Verify Todo Item Is Above Target
    [Documentation]    Verifies the first todo item appears higher (smaller Y) on screen than the second todo item.
    [Arguments]    ${upper_title}    ${lower_title}
    ${upper}=    Todo Title Locator    ${upper_title}
    ${lower}=    Todo Title Locator    ${lower_title}
    Wait Until Element Is Visible    ${upper}    ${TIMEOUT}
    Wait Until Element Is Visible    ${lower}    ${TIMEOUT}
    ${upper_pos}=    Get Element Location    ${upper}
    ${lower_pos}=    Get Element Location    ${lower}
    Should Be True    ${upper_pos['y']} < ${lower_pos['y']}
    ...    msg='${upper_title}' (y=${upper_pos['y']}) should be above '${lower_title}' (y=${lower_pos['y']})

# ---------------------------------------------------------------- Gestures
Drag Todo Item Below Target
    [Documentation]    Long-presses a todo item (ItemTouchHelper needs a hold) and drags it just below another item.
    [Arguments]    ${source_title}    ${target_title}
    ${source}=    Todo Title Locator    ${source_title}
    ${target}=    Todo Title Locator    ${target_title}
    Wait Until Element Is Visible    ${source}    ${TIMEOUT}
    Wait Until Element Is Visible    ${target}    ${TIMEOUT}
    ${s_pos}=     Get Element Location    ${source}
    ${s_size}=    Get Element Size        ${source}
    ${t_pos}=     Get Element Location    ${target}
    ${t_size}=    Get Element Size        ${target}
    ${x}=         Evaluate    int(${s_pos['x']} + ${s_size['width']} * 0.50)
    ${sy}=        Evaluate    int(${s_pos['y']} + ${s_size['height']} * 0.50)
    ${ey}=        Evaluate    int(${t_pos['y']} + ${t_size['height']} * 1.20)
    Long Press And Drag    ${x}    ${sy}    ${x}    ${ey}

Swipe To Delete Todo By Title
    [Documentation]    Swipes a todo item from left to right to trigger ItemTouchHelper delete.
    [Arguments]    ${title}
    ${item}=    Todo Title Locator    ${title}
    Wait Until Element Is Visible    ${item}    ${TIMEOUT}
    ${location}=    Get Element Location    ${item}
    ${size}=        Get Element Size    ${item}
    ${start_x}=     Evaluate    int(${location['x']} + ${size['width']} * 0.15)
    ${end_x}=       Evaluate    int(${location['x']} + ${size['width']} * 0.90)
    ${center_y}=    Evaluate    int(${location['y']} + ${size['height']} * 0.50)
    Swipe    start_x=${start_x}    start_y=${center_y}    end_x=${end_x}    end_y=${center_y}    duration=600ms

Verify Deleted Snackbar And Tap Undo
    [Documentation]    Verifies the 'Deleted ...' snackbar appears and taps UNDO.
    Wait Until Element Is Visible    ${SNACKBAR_TEXT}    ${TIMEOUT}
    ${message}=    Get Text    ${SNACKBAR_TEXT}
    Should Start With    ${message}    Deleted
    Click Element    ${SNACKBAR_UNDO_BTN}

# ---------------------------------------------------------------- Menu
Open Overflow Menu
    [Documentation]    Opens the 3-dot overflow menu on the Main screen toolbar.
    Wait Until Element Is Visible    ${BTN_MORE_OPTIONS}    ${TIMEOUT}
    Click Element    ${BTN_MORE_OPTIONS}

Navigate To Settings
    [Documentation]    Opens Settings from the Main screen overflow menu.
    Open Overflow Menu
    Wait Until Element Is Visible    ${MENU_SETTINGS}    ${TIMEOUT}
    Click Element    ${MENU_SETTINGS}

Navigate To About
    [Documentation]    Opens About from the Main screen overflow menu.
    Open Overflow Menu
    Wait Until Element Is Visible    ${MENU_ABOUT}    ${TIMEOUT}
    Click Element    ${MENU_ABOUT}
