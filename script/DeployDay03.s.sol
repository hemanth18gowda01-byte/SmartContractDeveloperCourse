//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {Script} from "forge-std/Script.sol";
import {VotingSystem} from "../src/Day_03.sol";

contract DeployDay03 is Script {
    VotingSystem public votingSystem;

    function run() external {
        vm.startBroadcast();
        votingSystem = new VotingSystem();
        vm.stopBroadcast();
    }
}
