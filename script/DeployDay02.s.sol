//SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Script} from "forge-std/Script.sol";
import {NumericalCounter} from "../src/Day_2.sol";

contract DeployDay02 is Script {
    function run() external {
        vm.startBroadcast();
        new NumericalCounter();
        vm.stopBroadcast();
    }
}
