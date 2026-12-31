//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

contract Vault {
    address public immutable owner;
    error DepositAmountIsZeroOrBelowZero();

    constructor() {
        owner = msg.sender;
    }
    modifier onlyOwner() {
        require(msg.sender == owner, "Only the owner can call this function");
        _;
    }

    mapping(address => uint256) private balances;

    function deposit(uint256 amount) external payable {
        require(msg.value > 0, DepositAmountIsZeroOrBelowZero());
        balances[msg.sender] += amount;
    }

    function withdraw(uint256 amount) public {
        require(amount <= balances[msg.sender], "Insufficient balance");
        balances[msg.sender] -= amount;
        (bool success,) = msg.sender.call{value: amount}("");
        require(success, "Withdrawal failed");
    }

    function getBalance(address _address) external view returns (uint256) {
        return balances[_address];
    }
}
