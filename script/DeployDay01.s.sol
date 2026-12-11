//SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Script} from "../lib/forge-std/src/Script.sol";
import {StudentInfo} from "../src/Day_1.sol";

contract DeployDay01 is Script {
    function run() external {
        vm.startBroadcast();
        StudentInfo studentInfo = new StudentInfo();
        vm.stopBroadcast();
    }
}
