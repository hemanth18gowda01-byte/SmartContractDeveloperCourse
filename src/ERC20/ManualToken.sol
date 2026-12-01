//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

contract ManualToken {
    function name() public view returns (string memory) {
        return "manual token";
    }

    function totalSupply() public view returns (uint256) {
        return address(this).balance;
    }

    function balanceOf(address account) public view returns (uint256) {
        return account.balance;
    }

    function decimals() public pure returns (uint8) {
        return 18;
    }

    function transfer(address recipient, uint256 amount) public returns (bool) {
        require(amount <= address(this).balance, "Insufficient balance");
        payable(recipient).transfer(amount);
        return true;
    }
}
