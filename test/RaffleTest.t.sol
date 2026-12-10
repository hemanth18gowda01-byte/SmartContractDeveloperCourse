
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Raffle} from "../src/Raffle.sol";

contract RaffleTest is Test {

    Raffle raffle;

    address owner = address(1);
    address player1 = address(2);
    address player2 = address(3);
    address player3 = address(4);

    uint256 entryFee = 0.01 ether;

    function setUp() public {
        vm.prank(owner);
        raffle = new Raffle(entryFee);

        vm.deal(player1, 1 ether);
        vm.deal(player2, 1 ether);
        vm.deal(player3, 1 ether);
    }

    // Test 1: Check owner
    function testOwner() public view {
        assertEq(raffle.owner(), owner);
    }

    // Test 2: Check entry fee
    function testEntryFee() public view {
        assertEq(raffle.entryFee(), entryFee);
    }

    // Test 3: Successful entry
    function testEnterRaffle() public {
        vm.prank(player1);
        raffle.enter{value: entryFee}();

        assertEq(raffle.getPlayersCount(), 1);
        assertEq(raffle.getPlayers(0), player1);
    }

    // Test 4: Incorrect entry fee
    function testIncorrectEntryFee() public {
        vm.prank(player1);

        vm.expectRevert("Incorrect entry fee");
        raffle.enter{value: 0.02 ether}();
    }

    // Test 5: Only owner can pick winner
    function testOnlyOwner() public {
        vm.prank(player1);
        raffle.enter{value: entryFee}();

        vm.prank(player2);
        raffle.enter{value: entryFee}();

        vm.prank(player1);
        vm.expectRevert("Not owner");
        raffle.pickWinner();
    }

    // Test 6: Insufficient players
    function testInsufficientPlayers() public {
        vm.prank(player1);
        raffle.enter{value: entryFee}();

        vm.prank(owner);
        vm.expectRevert("Not enough players");
        raffle.pickWinner();
    }

    // Test 7: Select winner and transfer prize
    function testPickWinner() public {
        vm.prank(player1);
        raffle.enter{value: entryFee}();

        vm.prank(player2);
        raffle.enter{value: entryFee}();

        uint256 prize = 2 * entryFee;

        // Set predictable randomness for this test
        vm.prevrandao(123);

        uint256 randomIndex =
            uint256(
                keccak256(
                    abi.encode(uint256(123), address(raffle))
                )
            ) % 2;

        address expectedWinner =
            randomIndex == 0 ? player1 : player2;

        uint256 balanceBefore = expectedWinner.balance;

        vm.prank(owner);
        raffle.pickWinner();

        assertEq(
            expectedWinner.balance,
            balanceBefore + prize
        );

        assertEq(address(raffle).balance, 0);
        assertEq(raffle.getPlayersCount(), 0);
    }

    // Test 8: Three participants
    function testThreePlayers() public {
        vm.prank(player1);
        raffle.enter{value: entryFee}();

        vm.prank(player2);
        raffle.enter{value: entryFee}();

        vm.prank(player3);
        raffle.enter{value: entryFee}();

        assertEq(raffle.getPlayersCount(), 3);
    }
}
