*** Settings ***
Documentation     Q1: Check duplicate items from List A and List B and append them to a new list.
Library           Collections

*** Variables ***
@{LIST_A}         ${1}    ${2}    ${3}    ${5}    ${6}    ${8}    ${9}
@{LIST_B}         ${3}    ${2}    ${1}    ${5}    ${6}    ${0}
@{EXPECTED}       ${1}    ${2}    ${3}    ${5}    ${6}

*** Keywords ***
Find Duplicate Items
    [Documentation]    Returns a new list with every item of list A that also exists in list B.
    [Arguments]    ${list_a}    ${list_b}
    ${duplicates}=    Create List
    FOR    ${item}    IN    @{list_a}
        IF    $item in $list_b    Append To List    ${duplicates}    ${item}
    END
    RETURN    ${duplicates}

*** Test Cases ***
Find Duplicate Items From List A And List B
    ${duplicates}=    Find Duplicate Items    ${LIST_A}    ${LIST_B}
    Log To Console    \nDuplicate items: ${duplicates}
    Lists Should Be Equal    ${duplicates}    ${EXPECTED}
