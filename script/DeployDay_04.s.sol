//SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Script} from "forge-std/Script.sol";
import {StudentRegistry} from "../src/Day_04.sol";
import {console} from "forge-std/console.sol";

contract DeployDay_04 is Script {
    StudentRegistry public studentRegistry;

    function run() external {
        vm.startBroadcast();
        studentRegistry = new StudentRegistry();
        console.log("StudentRegistry deployed to:", address(studentRegistry));
        vm.stopBroadcast();
    }
    //0x7FA9385bE102ac3EAc297483Dd6233D62b3e1496 -> deployed address
}
