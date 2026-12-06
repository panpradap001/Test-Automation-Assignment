*** Settings ***
Test Tags       q3
Library         RequestsLibrary
Library         Collections

Suite Setup     Create Session    reqres    ${BASE_URL}

*** Variables ***
${BASE_URL}     https://reqres.in

*** Test Cases ***
Get User Profile Success
    ${response}=    GET On Session    reqres    /api/users/12
    Status Should Be    200    ${response}
    ${data}=    Set Variable    ${response.json()}[data]
    Should Be Equal As Integers    ${data}[id]            12
    Should Be Equal As Strings     ${data}[email]         rachel.howell@reqres.in
    Should Be Equal As Strings     ${data}[first_name]    Rachel
    Should Be Equal As Strings     ${data}[last_name]     Howell
    Should Be Equal As Strings     ${data}[avatar]        https://reqres.in/img/faces/12-image.jpg

Get User Profile But User Not Found
    ${response}=    GET On Session    reqres    /api/users/1234    expected_status=404
    Should Be Empty    ${response.json()}