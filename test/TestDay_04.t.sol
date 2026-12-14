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
}
