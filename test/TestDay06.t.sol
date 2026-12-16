//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {console} from "forge-std/console.sol";
import {Product} from "../src/Day_06.sol";
import {DeployDay06} from "../script/DeployDay06.s.sol";

contract TestDay06{
    Product public product;

    function setUp() public {
        DeployDay06 deployer = new DeployDay06();
        deployer.run();
        product = deployer.product();
    }
    
}