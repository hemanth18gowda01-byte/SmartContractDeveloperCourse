//SPDX-License-Identifier:MIT
pragma solidity ^0.8.24;

/*
Problem statement
Create a smart contract that manages student information on the blockchain.
Your contract should support the following operations:
1. Store a student's name.
2. Store their age.
3. Store their university name.
4. Store their student ID.
5. Allow the student information to be updated.
6. Retrieve the stored student information.*/

contract StudentInfo {
    string public StudentName;
    int256 public Age;
    string public UniversityName;
    string public StudentId;
    address immutable public  i_OWNER;

    error NotOwner();

    constructor() {
        i_OWNER = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;
    }

    modifier onlyAdmin() {
        if (msg.sender == i_OWNER) {
            _;
        } else {
            revert NotOwner();
        }
    }

    struct StudentDetails {
        string _studentName;
        int256 _studentAge;
        string _universityName;
        string _studentId;
    }

    mapping(string => StudentDetails) public studentPersonalDetails;

    function storeStudentData(
        string memory _studentName,
        int256 _age,
        string memory _universityName,
        string memory _studentId
    ) public onlyAdmin {
        studentPersonalDetails[_studentId] = StudentDetails({
            _studentName: _studentName, _studentAge: _age, _universityName: _universityName, _studentId: _studentId
        });
    }

    function updateStoragedData(
        string memory _studentName,
        int256 _age,
        string memory _universityName,
        string memory _studentId
    ) public onlyAdmin {
        studentPersonalDetails[_studentId] = StudentDetails({
            _studentName: _studentName, _studentAge: _age, _universityName: _universityName, _studentId: _studentId
        });
    }

    function revertStudentDetails(string calldata _studentId) public view virtual returns (StudentDetails memory) {
        return studentPersonalDetails[_studentId];
    }
}
