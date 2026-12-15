//SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Script} from "forge-std/Script.sol";
import {TaskManagement} from "../src/Day_05.sol";
import {console} from "forge-std/console.sol";

contract DeployDay05 is Script {
    TaskManagement public taskManagement;

    function run() external {
        vm.startBroadcast();
        taskManagement = new TaskManagement();
        console.log("TaskManagement contract deployed at:", address(taskManagement));
        // 0x7FA9385bE102ac3EAc297483Dd6233D62b3e1496 -> address of the deployed contract
        vm.stopBroadcast();
    }
}
