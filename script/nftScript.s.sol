// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {BasicNFT} from "../src/BasicNFT.sol";

contract DeployBasicNFT is Script {

    function run() external {

        vm.startBroadcast();

        BasicNFT nft = new BasicNFT();

        nft.mintNFT();

        vm.stopBroadcast();
    }
}