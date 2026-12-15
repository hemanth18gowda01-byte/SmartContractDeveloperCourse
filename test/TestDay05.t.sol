//SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {TaskManagement} from "../src/Day_05.sol";
import {console} from "forge-std/console.sol";
import {DeployDay05} from "../script/DeployDay05.s.sol";

contract TestDay05 is Test {
    TaskManagement public taskManagement;

    function setUp() public {
        DeployDay05 deployer = new DeployDay05();
        deployer.run();
        taskManagement = deployer.taskManagement();
    }

    function testAddTask() public {
        taskManagement.createTask(1, "Description 1");
        (uint256 taskId, string memory taskDescription, bool isCompleted) = taskManagement.getTask(1);
        assertEq(taskId, 1);
        assertEq(taskDescription, "Description 1");
        assertEq(isCompleted, false);
    }

    function testUpdateTask() public {
        taskManagement.createTask(1, "Description 1");
        taskManagement.updateTask(1, "Updated Description");
        (uint256 taskId, string memory taskDescription, bool isCompleted) = taskManagement.getTask(1);
        assertEq(taskId, 1);
        assertEq(taskDescription, "Updated Description");
        assertEq(isCompleted, false);
    }

    function testCompleteTask() public {
        taskManagement.createTask(1, "Description 1");
        taskManagement.completeTask(1);
        (uint256 taskId, string memory taskDescription, bool isCompleted) = taskManagement.getTask(1);
        assertEq(taskId, 1);
        assertEq(taskDescription, "Description 1");
        assertEq(isCompleted, true);
    }

    function testGetTask() public {
        taskManagement.createTask(1, "Description 1");
        (uint256 taskId, string memory taskDescription, bool isCompleted) = taskManagement.getTask(1);
        assertEq(taskId, 1);
        assertEq(taskDescription, "Description 1");
        assertEq(isCompleted, false);
    }

    function testNotAddTask() public {
        taskManagement.createTask(1, "Description 1");
        vm.expectRevert(TaskManagement.AlreadyTaskExist.selector);
        taskManagement.createTask(1, "Description 2");
    }

    function testNotUpdateTask() public {
        vm.expectRevert(TaskManagement.NoTaskFound.selector);
        taskManagement.updateTask(1, "Updated Description");
    }

    function testNotCompleteTask() public {
        vm.expectRevert(TaskManagement.NoTaskFound.selector);
        taskManagement.completeTask(1);
    }

    function testPreviewTask() public view {
        (uint256 taskId, string memory taskDescription, bool isCompleted) =
            taskManagement.previewTask(1, "Preview Description", true);
        assertEq(taskId, 1);
        assertEq(taskDescription, "Preview Description");
        assertEq(isCompleted, true);
    }

    function testNotGetTask() public {
        vm.expectRevert(TaskManagement.NoTaskFound.selector);
        taskManagement.getTask(1);
    }
}
