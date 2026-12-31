//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {Vault} from "../../src/vault.sol";

contract HandlerVault is Test {
    Vault public vault;
    address user1 = makeAddr("user1");
    address user2 = makeAddr("user2");
    address user3 = makeAddr("user3");
    address[] public addresses;
    mapping(address => uint256) public userToAmount;

    constructor(Vault _vault) {
        vault = _vault;
        vm.deal(user1, 100 ether);
        vm.deal(user2, 100 ether);
        vm.deal(user3, 100 ether);
        addresses.push(user1);
        addresses.push(user2);
        addresses.push(user3);
    }

    function deposit(uint256 amount) external {
        if (user1.balance == 0) return;
        amount = vm.bound(amount, 1, 100 ether);
        vm.prank(user1);
        vault.deposit{value: amount}(amount);
    }

    function withdraw(uint256 amount) external {
        for (uint256 i = 0; i < addresses.length; i++) {
            address user = addresses[i];
            uint256 withdrawAmount = vm.bound(amount, 0, userToAmount[user]);
            vm.prank(user);
            vault.withdraw(withdrawAmount);
            userToAmount[user] -= withdrawAmount;
        }
    }
}
