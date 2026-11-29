//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;
/*Build: VaultTest.t.sol

Create a simple ETH vault with:
- deposit()
- withdraw()
- getBalance()
Write tests for:
1. Depositing ETH from multiple users.
2. Rejecting zero deposits.
3. Preventing withdrawals exceeding the user's balance.
4. Ensuring one user cannot withdraw another user's ETH.
5. Checking balances after multiple deposits and withdrawals.
Foundry tools:
- vm.prank()
- vm.deal()
- vm.expectRevert()
- assertEq()*/
import {Test, console} from "forge-std/Test.sol";
import {Vault} from "../src/vault.sol";

contract VaultTest is Test {
    Vault public vault;

    function setUp() public {
        vault = new Vault();
    }

    function testDeposit() public {
        vault.deposit{value: 1 ether}();
        assertEq(vault.getBalance(address(this)), 1 ether);
        console.log("Deposit successful, balance:", vault.getBalance(address(this)));
    }

    function testDepositFromUser() public {
        address user = makeAddr("0x1804c8AB1F12E6bbf3894d4083f33e07309d1f38");

        vm.deal(user, 1 ether);
        vm.prank(user);
        vault.deposit{value: 1 ether}();

        assertEq(vault.getBalance(user), 1 ether);
    }

    function testContractOwner() public view {
        assertEq(vault.owner(), address(this));
    }

    function testDepositZero() public {
        vm.expectRevert(Vault.DepositAmountIsZeroOrBelowZero.selector);
        vault.deposit{value: 0}();
    }

    function testWithdraw() public {
        address user = makeAddr("0x1804c8AB1F12E6bbf3894d4083f33e07309d1f38");
        vm.deal(user, 1 ether);
        vm.prank(user);
        vault.deposit{value: 1 ether}();
        vm.prank((user));
        vault.withdraw(0.5 ether);
        assertEq(vault.getBalance(user), 0.5 ether);
        console.log("Withdraw successful, balance:", vault.getBalance(user));
        console.log("user", user);
    }
}
