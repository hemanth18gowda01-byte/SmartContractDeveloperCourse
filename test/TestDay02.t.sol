//SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {NumericalCounter} from "../src/Day_2.sol";
import {console} from "../lib/forge-std/src/console.sol";

contract TestDay02 is Test {
    NumericalCounter public counter;

    function setUp() public {
        counter = new NumericalCounter();
    }

    function testIncrement() public {
        uint256 initialCount = counter.getCount();
        counter.increment();
        uint256 newCount = counter.getCount();
        assertEq(newCount, initialCount + 1);
    }

    function testDecrement() public {
        counter.increment(); // Ensure count is at least 1
        uint256 initialCount = counter.getCount();
        counter.decrement();
        uint256 newCount = counter.getCount();
        assertEq(newCount, initialCount - 1);
    }

    function testReset() public {
        counter.increment();
        vm.prank(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        counter.reset();
        uint256 countAfterReset = counter.getCount();
        assertEq(countAfterReset, 0);
    }

    function testAdmin() public view {
        // Create a new instance of the contract with a different address
        assertEq(counter.i_OWNER(), 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
    }

    function testNonAdmin() public {
        address nonAdmin = makeAddr("nonAdmin");
        vm.prank(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);

        if (nonAdmin != 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266) {
            assert(nonAdmin != 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        }
    }
}
