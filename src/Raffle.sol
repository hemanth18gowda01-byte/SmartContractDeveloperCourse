
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract Raffle {

    address public immutable owner;
    uint256 public immutable entryFee;

    address[] public players;

    bool public pickingWinner;

    event PlayerEntered(address indexed player);
    event WinnerSelected(address indexed winner, uint256 prize);

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    constructor(uint256 _entryFee) {
        require(_entryFee > 0, "Invalid entry fee");

        owner = msg.sender;
        entryFee = _entryFee;
    }

    function enter() external payable {
        require(!pickingWinner, "Selection in progress");
        require(msg.value == entryFee, "Incorrect entry fee");

        players.push(msg.sender);

        emit PlayerEntered(msg.sender);
    }

    function getPlayers() external view returns (address[] memory) {
        return players;
    }

    function getPlayersCount() external view returns (uint256) {
        return players.length;
    }

    function pickWinner() external onlyOwner {
        require(players.length >= 2, "Not enough players");

        pickingWinner = true;

        uint256 randomIndex =
            uint256(
                keccak256(
                    abi.encode(block.prevrandao, address(this))
                )
            ) % players.length;

        address winner = players[randomIndex];
        uint256 prize = address(this).balance;

        delete players;

        (bool success, ) = payable(winner).call{value: prize}("");
        require(success, "Payment failed");

        pickingWinner = false;

        emit WinnerSelected(winner, prize);
    }
}
