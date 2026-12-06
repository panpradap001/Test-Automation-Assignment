*** Settings ***
Test Tags       q1
Library    Collections

*** Test Cases ***
Find Duplicates And Append To New List
    ${list_a}=    Create List    ${1}    ${2}    ${3}    ${5}    ${6}    ${8}    ${9}
    ${list_b}=    Create List    ${3}    ${2}    ${1}    ${5}    ${6}    ${0}
    ${new_list}=    Create List

    FOR    ${item}    IN    @{list_a}
        IF    $item in $list_b
            Append To List    ${new_list}    ${item}
        END
    END

    Log To Console    ${new_list}
