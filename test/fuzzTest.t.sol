//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

/*Exercise B — Fuzz testing
30 minutes
Build: TokenVaultFuzzTest.t.sol

Create a vault that tracks user deposits.

Your task is to write fuzz tests for:
- Random ETH deposit amounts.
- Random withdrawal amounts.
- Deposits followed by withdrawals.
- Attempts to withdraw more than deposited.
Explore:
vm.assume()
bound()*/

/*Fuzz Testing : supply random data to your system in an attempt to break it
Invariant : Property of our system that should always hold
Stateless Fuzzing : Where the state of the previous run is discarded for every run
Stateful Fuzzing : Fuzzing where the final state of your previous run is the starting state of your next run*/
import {Test, console} from "forge-std/Test.sol";
import {Vault} from "../src/vault.sol";
import {StdInvariant} from "forge-std/StdInvariant.sol";

contract VaultFuzzTest is Test {
    Vault public vault;

    function setUp() public {
        vault = new Vault();
    }

    function depositsAlwaysGreaterThanZero(uint256 amount) public {
        vm.prank(address(this));
        vm.deal(address(this), amount);
        vault.deposit{value: amount}();
        assertEq(vault.getBalance(address(this)), amount);
        console.log("amount : ", amount);
    }
}
