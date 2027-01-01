//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {Vault} from "../../src/vault.sol";
import {HandlerVault} from "../handler/handlerVault.t.sol";
import {StdInvariant} from "forge-std/StdInvariant.sol";

contract InvariantVault is Test {
    Vault public vault;
    HandlerVault public handlerVault;

    function setUp() public {
        vault = new Vault();
        handlerVault = new HandlerVault(vault);
        targetContract(address(handlerVault));

        bytes4[] memory selectors = new bytes4[](2);
        selectors[0] = HandlerVault.deposit.selector;
        selectors[1] = HandlerVault.withdraw.selector;
        targetSelector(FuzzSelector({addr: address(handlerVault), selectors: selectors}));
    }

    function invariantVaultBalanceMatchesRecordedDeposits() public view {
        assertEq(uint256(address(vault).balance), vault.getBalance());
    }

    function invariantHandlerBalancesMatchRecordedDeposits() public view {
        uint256 totalTrackedBalance;

        for (uint256 i = 0; i < handlerVault.usersLength(); i++) {
            address user = handlerVault.addresses(i);
            totalTrackedBalance += handlerVault.userToAmount(user);
        }

        assertEq(totalTrackedBalance, vault.getBalance());
    }

    function invariantHandlerDoesNotRetainEth() public view {
        assertEq(address(handlerVault).balance, 0);
    }

    function invariantVaultOwnerRemainsTestContract() public view {
        assertEq(vault.owner(), address(this));
    }
}
