//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {console} from "forge-std/console.sol";
import {Product} from "../src/Day_06.sol";
import {DeployDay06} from "../script/DeployDay06.s.sol";

contract TestDay06 is Test{
    Product public product;

    function setUp() public {
        DeployDay06 deployer = new DeployDay06();
        deployer.run();
        product = deployer.product();
    }
    function testAddProduct() public{
        address owner=product.i_OWNER;
        vm.prank(owner);
        product.addProduct(1, "Product 1", 100);
        (uint256 productId, string memory productName, int256 productPrice, bool avalabilityStatus) = product.getProduct(0);
        assertEq(productId, 1);
        assertEq(productName, "Product 1");
        assertEq(productPrice, 100);
        assertEq(avalabilityStatus, true);
    }
}
