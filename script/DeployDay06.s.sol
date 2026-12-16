//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {Script} from "../lib/forge-std/src/Script.sol";
import {Product} from "../src/Day_06.sol";
import {console} from "../lib/forge-std/src/console.sol";

contract DeployDay06 is Script {
    Product public product;

    function run() external {
        vm.startBroadcast();
        product = new Product(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        console.log("Product contract deployed at:", address(product));
        // 0x7FA9385bE102ac3EAc297483Dd6233D62b3e1496 -> address of the deployed contract
        vm.stopBroadcast();
    }
}

