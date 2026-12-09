
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract Escrow {

    address public immutable buyer;
    address public immutable seller;

    enum Status {
        Created,
        Funded,
        Released,
        Refunded
    }

    Status public status;

    uint256 public amount;

    event Deposited(address indexed buyer, uint256 amount);
    event Released(address indexed seller, uint256 amount);
    event Refunded(address indexed buyer, uint256 amount);

    modifier onlyBuyer() {
        require(msg.sender == buyer, "Not buyer");
        _;
    }

    modifier onlySeller() {
        require(msg.sender == seller, "Not seller");
        _;
    }

    modifier inStatus(Status _status) {
        require(status == _status, "Invalid status");
        _;
    }

    constructor(address _buyer, address _seller) {
        require(_buyer != address(0), "Invalid buyer");
        require(_seller != address(0), "Invalid seller");
        require(_buyer != _seller, "Same address");

        buyer = _buyer;
        seller = _seller;
        status = Status.Created;
    }

    function deposit()
        external
        payable
        onlyBuyer
        inStatus(Status.Created)
    {
        require(msg.value > 0, "Zero deposit");

        amount = msg.value;
        status = Status.Funded;

        emit Deposited(msg.sender, msg.value);
    }

    function release()
        external
        onlyBuyer
        inStatus(Status.Funded)
    {
        status = Status.Released;

        uint256 payment = amount;
        amount = 0;

        (bool success, ) = payable(seller).call{value: payment}("");
        require(success, "Transfer failed");

        emit Released(seller, payment);
    }

    function refund()
        external
        onlyBuyer
        inStatus(Status.Funded)
    {
        status = Status.Refunded;

        uint256 payment = amount;
        amount = 0;

        (bool success, ) = payable(buyer).call{value: payment}("");
        require(success, "Refund failed");

        emit Refunded(buyer, payment);
    }

    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
