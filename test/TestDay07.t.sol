//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {console} from "forge-std/console.sol";
import {UsernameRegistry} from "../src/Day_07.sol";
import {DeployDay07} from "../script/DeployDay07.s.sol";

contract TestDay07 is Test {
    UsernameRegistry usernameRegistry;

    function setUp() public {
        DeployDay07 deployer = new DeployDay07();
        deployer.run();
        usernameRegistry = deployer.userNameRegistry();
    }

    function testUsernameRegistry() public {
        vm.prank(msg.sender);
        usernameRegistry.registerUsername("vaishnavi", msg.sender);
        (string memory username, address addressOfUser, bool status) = usernameRegistry.getMyUsername(msg.sender);
        assertEq(username, "vaishnavi");
        assertEq(addressOfUser, msg.sender);
        assertEq(status, true);
    }

    function testGetUser(address user) public {
        vm.prank(user);
        usernameRegistry.registerUsername("vaishnavi", user);
        (string memory username, address addressOfUser, bool status) = usernameRegistry.getMyUsername(user);
        assertEq(username, "vaishnavi");
        assertEq(addressOfUser, user);
        assertEq(status, true);
    }

    function testisUsernameAvailable(address addressOfUser) public {
        vm.prank(addressOfUser);
        usernameRegistry.registerUsername("vaishnavi", addressOfUser);
        (,, bool status) = usernameRegistry.getMyUsername(addressOfUser);
        assertEq(status, true);
    }

    function testCancelUsername(address addressOfUser) public {
        vm.prank(addressOfUser);
        usernameRegistry.registerUsername("vaishnavi", addressOfUser);
        usernameRegistry.cancelUername(addressOfUser);
        (,, bool status) = usernameRegistry.getMyUsername(addressOfUser);
        assertEq(status, false);
    }

    function testvalidateUsername(address addressOfUser) public {
        vm.prank(addressOfUser);
        usernameRegistry.registerUsername("vaishnavi", addressOfUser);
        bool result = usernameRegistry.validateUsername(addressOfUser);
        assertEq(result, true);
    }
}
