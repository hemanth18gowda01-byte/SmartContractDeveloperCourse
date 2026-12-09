
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Escrow} from "../src/Escrow.sol";

contract EscrowTest is Test {

    Escrow escrow;

    address buyer = address(1);
    address seller = address(2);
    address attacker = address(3);

    function setUp() public {
        escrow = new Escrow(buyer, seller);

        vm.deal(buyer, 10 ether);
        vm.deal(seller, 1 ether);
        vm.deal(attacker, 1 ether);
    }

    // Test 1: Initial status
    function testInitialStatus() public view {
        assertEq(uint256(escrow.status()), 0);
    }

    // Test 2: Buyer deposits ETH
    function testDeposit() public {
        vm.prank(buyer);
        escrow.deposit{value: 2 ether}();

        assertEq(escrow.amount(), 2 ether);
        assertEq(escrow.getBalance(), 2 ether);
        assertEq(uint256(escrow.status()), 1);
    }

    // Test 3: Non-buyer cannot deposit
    function testUnauthorizedDeposit() public {
        vm.prank(attacker);

        vm.expectRevert("Not buyer");
        escrow.deposit{value: 1 ether}();
    }

    // Test 4: Zero deposit rejected
    function testZeroDeposit() public {
        vm.prank(buyer);

        vm.expectRevert("Zero deposit");
        escrow.deposit{value: 0}();
    }

    // Test 5: Seller cannot release funds
    function testUnauthorizedRelease() public {
        vm.prank(buyer);
        escrow.deposit{value: 1 ether}();

        vm.prank(seller);
        vm.expectRevert("Not buyer");
        escrow.release();
    }

    // Test 6: Successful release
    function testRelease() public {
        vm.prank(buyer);
        escrow.deposit{value: 2 ether}();

        uint256 balanceBefore = seller.balance;

        vm.prank(buyer);
        escrow.release();

        assertEq(seller.balance, balanceBefore + 2 ether);
        assertEq(escrow.getBalance(), 0);
        assertEq(uint256(escrow.status()), 2);
    }

    // Test 7: Successful refund
    function testRefund() public {
        vm.prank(buyer);
        escrow.deposit{value: 1 ether}();

        uint256 balanceBefore = buyer.balance;

        vm.prank(buyer);
        escrow.refund();

        assertEq(buyer.balance, balanceBefore + 1 ether);
        assertEq(escrow.getBalance(), 0);
        assertEq(uint256(escrow.status()), 3);
    }

    // Test 8: Cannot release twice
    function testCannotReleaseTwice() public {
        vm.prank(buyer);
        escrow.deposit{value: 1 ether}();

        vm.prank(buyer);
        escrow.release();

        vm.prank(buyer);
        vm.expectRevert("Invalid status");
        escrow.release();
    }

    // Test 9: Cannot refund after release
    function testCannotRefundAfterRelease() public {
        vm.prank(buyer);
        escrow.deposit{value: 1 ether}();

        vm.prank(buyer);
        escrow.release();

        vm.prank(buyer);
        vm.expectRevert("Invalid status");
        escrow.refund();
    }

    // Test 10: Cannot deposit twice
    function testCannotDepositTwice() public {
        vm.prank(buyer);
        escrow.deposit{value: 1 ether}();

        vm.prank(buyer);
        vm.expectRevert("Invalid status");
        escrow.deposit{value: 1 ether}();
    }
}
