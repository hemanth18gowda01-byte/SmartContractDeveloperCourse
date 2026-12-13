//SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {VotingSystem} from "../src/Day_03.sol";
import {DeployDay03} from "../script/DeployDay03.s.sol";
import {StdInvariant} from "forge-std/StdInvariant.sol";

contract TestDay03 is Test {
    VotingSystem public votingSystem;

    function setUp() external {
        DeployDay03 deployer = new DeployDay03();
        deployer.run();
        votingSystem = deployer.votingSystem();
    }

    function testAdminmodifier() public{
        vm.prank(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        address contractOwner= votingSystem.i_OWNER();
        assertEq(contractOwner, 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
    }

    function testFuzzNotAdmin(address nonOwner) public {
        vm.prank(nonOwner);
        if (nonOwner != 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266) {
            vm.expectRevert(VotingSystem.NotAdmin.selector);
            assert(nonOwner!=0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        }
        
    }
}