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

contract VaultTest is Test{
    Vault public vault;

    function setUp() public {
        vault = new Vault();
    }

    function testDeposit() public{
        vault.deposit{value: 1 ether}();
        assertEq(vault.getBalance(address(this)), 1 ether);
        console.log("Deposit successful, balance:", vault.getBalance(address(this)));
    }
    function testDepositFromOwner() public{
        vm.deal(msg.sender, 1 ether);
        vault.deposit{value: 1 ether}();
        assertEq(vault.getBalance(msg.sender), 1 ether);
        console.log("Deposit successful, balance:", vault.getBalance(msg.sender));
        console.log("Owner address:", address(this));
    }
}