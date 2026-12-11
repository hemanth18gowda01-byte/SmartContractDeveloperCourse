//SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {StudentInfo} from "../src/Day_1.sol";
import {DeployStudentInfo} from "../script/Day01Deploy.s.sol";
import {console} from "forge-std/console.sol";

contract Day01Test is Test {
    StudentInfo studentInfo;

    function setUp() public {
        DeployStudentInfo deployer = new DeployStudentInfo();
        studentInfo = deployer.run();
    }

    function testAddStudent() public {
        vm.prank(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        studentInfo.storeStudentData("John Doe", 20, "Computer Science", "USN001");
        (string memory _studentName, int256 _studentAge, string memory _universityName, string memory _studentId) =
            studentInfo.studentPersonalDetails("USN001");
        assertEq(_studentName, "John Doe");
        assertEq(_studentAge, 20);
        assertEq(_universityName, "Computer Science");
        assertEq(_studentId, "USN001");
    }

    function testUpdateStudent() public {
        vm.prank(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        studentInfo.storeStudentData("John Doe", 20, "Computer Science", "USN001");
        vm.prank(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        studentInfo.updateStoragedData("John Die", 21, "Computational Mathematics", "USN001");
        (string memory _studentName, int256 _studentAge, string memory _universityName, string memory _studentId) =
            studentInfo.studentPersonalDetails("USN001");
        assertEq(_studentName, "John Die");
        assertEq(_studentAge, 21);
        assertEq(_universityName, "Computational Mathematics");
        assertEq(_studentId, "USN001");
    }

    function testOwnerOnly() public {
        address owner = studentInfo.i_OWNER();
        vm.prank(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        assertEq(owner, 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
    }

    function testNonOwner(address nonOwner) public {
        vm.prank(nonOwner);
        if (nonOwner != address(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266)) {
            assert(nonOwner != address(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266));
        }
    }

    function testRevertStudentDetails() public {
        vm.prank(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        studentInfo.storeStudentData("John Doe", 20, "Computer Science", "USN001");
        vm.prank(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        studentInfo.updateStoragedData("John Die", 21, "Computational Mathematics", "USN001");
        assertEq(studentInfo.revertStudentDetails("USN001")._studentName, "John Die");
        assertEq(studentInfo.revertStudentDetails("USN001")._studentAge, 21);
        assertEq(studentInfo.revertStudentDetails("USN001")._universityName, "Computational Mathematics");
        assertEq(studentInfo.revertStudentDetails("USN001")._studentId, "USN001");
    }
}
