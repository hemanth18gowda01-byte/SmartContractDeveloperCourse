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
import {Test, console} from "forge-std/Test.sol";
import {Vault} from "../src/vault.sol";

contract VaultFuzzTest is Test {
    Vault public vault;

    function setUp() public {
        vault = new Vault();
    }
}
