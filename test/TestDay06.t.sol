//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {console} from "forge-std/console.sol";
import {Product} from "../src/Day_06.sol";
import {DeployDay06} from "../script/DeployDay06.s.sol";

contract TestDay06 is Test {
    Product public product;

    function setUp() public {
        DeployDay06 deployer = new DeployDay06();
        deployer.run();
        product = deployer.product();
    }

    function testAddProduct() public {
        address owner = product.i_OWNER();
        vm.prank(owner);
        product.addProduct(1, "Product 1", 100);
        (uint256 productId, string memory productName, int256 productPrice, bool avalabilityStatus) =
            product.getProduct(1);
        assertEq(productId, 1);
        assertEq(productName, "Product 1");
        assertEq(productPrice, 100);
        assertEq(avalabilityStatus, true);
    }

    function testFuzzNotOwner(address nonOwner) public {
        address owner = product.i_OWNER();
        if (nonOwner != owner) {
            vm.expectRevert(Product.NotOwner.selector);
            product.addProduct(1, "Product 1", 100);
        }
    }

    function testUpdateProduct() public {
        address manager = product.MANAGER();
        address owner = product.i_OWNER();
        vm.prank(owner);
        product.addProduct(1, "Product 1", 100);
        vm.prank(manager);
        product.updateProduct(1, "product 2", 500, false);
        (uint256 productId, string memory productName, int256 productPrice, bool avalabilityStatus) =
            product.getProduct(1);
        assertEq(productId, 1);
        assertEq(productName, "product 2");
        assertEq(productPrice, 500);
        assertEq(avalabilityStatus, false);
    }

    function testNonAddedProductTryToUpdate() public {
        address manager = product.MANAGER();
        vm.prank(manager);
        vm.expectRevert(Product.NoProductFound.selector);
        product.updateProduct(1, "product 1", 100, true);
    }

    function testFuzzNotManager(address nonManager) public {
        address manager = product.MANAGER();
        if (nonManager != manager) {
            vm.expectRevert(Product.NotManager.selector);
            product.updateProduct(1, "Product 1", 100, false);
        }
    }

    function testRemoveProduct() public {
        vm.prank(product.i_OWNER());
        product.addProduct(1, "product", 100);
        vm.prank(product.MANAGER());
        product.removeProduct(1);
    }

    function testNoProductFoundInRemoveProduct() public {
        vm.prank(product.MANAGER());
        vm.expectRevert(Product.NoProductFound.selector);
        product.removeProduct(1);
    }

    function testFindProduct() public {
        vm.prank(product.i_OWNER());
        product.addProduct(1, "product", 100);
        (uint256 _productId, string memory _productName, int256 _price, bool _status) = product.findProduct(1);
        assertEq(_productId, 1);
        assertEq(_productName, "product");
        assertEq(_price, 100);
        assertEq(_status, true);
    }

    function testNumberOfPrducts() public {
        vm.prank(product.i_OWNER());
        product.addProduct(1, "product1", 100);
        vm.prank(product.i_OWNER());
        product.addProduct(2, "product2", 200);
        uint256 numberOfProducts = product.getProductCount();
        assertEq(numberOfProducts, 2);
    }

    function testGetProduct() public {
        vm.prank(product.i_OWNER());
        product.addProduct(1, "product", 100);
        (uint256 productId, string memory productName, int256 productPrice, bool status) = product.getProduct(1);
        assertEq(productId, 1);
        assertEq(productName, "product");
        assertEq(productPrice, 100);
        assertEq(status, true);
    }

    function testNoProductFound() public {
        vm.expectRevert(Product.NoProductFound.selector);
        product.getProduct(1);
    }
}
