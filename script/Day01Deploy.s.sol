//SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Script} from "forge-std/Script.sol";
import {StudentInfo} from "../src/Day_1.sol";

contract DeployStudentInfo is Script {
    function run() external returns (StudentInfo) {
        StudentInfo studentInfo;
        vm.startBroadcast();
        studentInfo = new StudentInfo();
        vm.stopBroadcast();
        return studentInfo;
    }
}
