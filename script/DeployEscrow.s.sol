
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {Escrow} from "../src/Escrow.sol";

contract DeployEscrow is Script {

    function run() external returns (Escrow) {

        address buyer = vm.envAddress("BUYER");
        address seller = vm.envAddress("SELLER");

        vm.startBroadcast();

        Escrow escrow = new Escrow(buyer, seller);

        vm.stopBroadcast();

        return escrow;
    }
}
