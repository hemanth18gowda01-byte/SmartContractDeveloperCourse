//SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {StudentRegistry} from "../src/Day_04.sol";
import {console} from "forge-std/console.sol";

contract TestDay_04 is Test {
    StudentRegistry public studentRegistry;

    function setUp() public {
        studentRegistry = new StudentRegistry();
        console.log("StudentRegistry deployed to:", address(studentRegistry));
    }

    function testRegisterStudent() public {
        vm.prank(studentRegistry.i_OWNER());
        studentRegistry.registryStudent("John Doe", "S123", 20, StudentRegistry.StudentStatus.ACTIVE);
        (string memory name, string memory id, uint256 age, StudentRegistry.StudentStatus status, bool registered) =
            studentRegistry.getStudent("S123");
        assertEq(name, "John Doe");
        assertEq(id, "S123");
        assertEq(age, 20);
        assertEq(uint256(status), uint256(StudentRegistry.StudentStatus.ACTIVE));
        assertTrue(registered);
    }

    function testUpdateStudent() public {
        vm.prank(studentRegistry.i_OWNER());
        studentRegistry.registryStudent("John Doe", "S123", 20, StudentRegistry.StudentStatus.ACTIVE);
        vm.prank(studentRegistry.i_OWNER());
        studentRegistry.updateStudent("John Smith", "S123", 21, StudentRegistry.StudentStatus.INACTIVE);
        (string memory name, string memory id, uint256 age, StudentRegistry.StudentStatus status, bool registered) =
            studentRegistry.getStudent("S123");
        assertEq(name, "John Smith");
        assertEq(id, "S123");
        assertEq(uint256(age), uint256(21));
        assertEq(uint256(status), uint256(StudentRegistry.StudentStatus.INACTIVE));
        assertTrue(registered);
    }

    function testOnlyAdmin() public {
        vm.prank(address(0x123));
        vm.expectRevert(StudentRegistry.NotAdmin.selector);
        studentRegistry.registryStudent("Jane Doe", "S124", 22, StudentRegistry.StudentStatus.ACTIVE);
    }

    function testFuzzRegisterStudent(string memory name, string memory id, uint256 age) public {
        vm.assume(age > 5 && age < 50); // Assuming valid age range
        vm.prank(studentRegistry.i_OWNER());
        studentRegistry.registryStudent(name, id, age, StudentRegistry.StudentStatus.ACTIVE);
        (
            string memory registeredName,
            string memory registeredId,
            uint256 registeredAge,
            StudentRegistry.StudentStatus status,
            bool registered
        ) = studentRegistry.getStudent(id);
        assertEq(registeredName, name);
        assertEq(registeredId, id);
        assertEq(registeredAge, age);
        assertEq(uint256(status), uint256(StudentRegistry.StudentStatus.ACTIVE));
        assertTrue(registered);
    }

    function testFuzzUpdateStudent(string memory name, string memory id, uint256 age) public {
        vm.assume(age > 5 && age < 50); // Assuming valid age range
        vm.prank(studentRegistry.i_OWNER());
        studentRegistry.registryStudent("Initial Name", id, 20, StudentRegistry.StudentStatus.ACTIVE);
        vm.prank(studentRegistry.i_OWNER());
        studentRegistry.updateStudent(name, id, age, StudentRegistry.StudentStatus.INACTIVE);
        (
            string memory updatedName,
            string memory updatedId,
            uint256 updatedAge,
            StudentRegistry.StudentStatus status,
            bool registered
        ) = studentRegistry.getStudent(id);
        assertEq(updatedName, name);
        assertEq(updatedId, id);
        assertEq(updatedAge, age);
        assertEq(uint256(status), uint256(StudentRegistry.StudentStatus.INACTIVE));
        assertTrue(registered);
    }

    function testFuzzNotAdmin(address nonOwner) public {
        vm.assume(nonOwner != studentRegistry.i_OWNER());
        vm.prank(nonOwner);
        vm.expectRevert(StudentRegistry.NotAdmin.selector);
        studentRegistry.registryStudent("Jane Doe", "S124", 22, StudentRegistry.StudentStatus.ACTIVE);
    }

    function testFuzzOnlyAdminCanChange(address nonOwner) public {
        vm.assume(nonOwner != studentRegistry.i_OWNER());
        vm.prank(studentRegistry.i_OWNER());
        studentRegistry.registryStudent("John Doe", "S123", 20, StudentRegistry.StudentStatus.ACTIVE);
        vm.prank(nonOwner);
        vm.expectRevert(StudentRegistry.NotAdmin.selector);
        studentRegistry.updateStudent("John Smith", "S123", 21, StudentRegistry.StudentStatus.INACTIVE);
    }

    function testFuzzAlreadyRegistered(string memory name, string memory id, uint256 age) public {
        vm.assume(age > 5 && age < 50); // Assuming valid age range
        vm.prank(studentRegistry.i_OWNER());
        studentRegistry.registryStudent(name, id, age, StudentRegistry.StudentStatus.ACTIVE);
        vm.prank(studentRegistry.i_OWNER());
        vm.expectRevert(StudentRegistry.AlreadyRegistered.selector);
        studentRegistry.registryStudent(name, id, age, StudentRegistry.StudentStatus.ACTIVE);
    }

    function testFuzzNotRegistered(string memory id) public {
        vm.prank(studentRegistry.i_OWNER());
        vm.expectRevert(StudentRegistry.NotRegistered.selector);
        studentRegistry.getStudent(id);
    }
}
