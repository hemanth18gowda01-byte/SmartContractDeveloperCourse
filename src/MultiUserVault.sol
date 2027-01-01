// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract MultiUserVault is Ownable {
    IERC20 public immutable asset;

    uint256 public totalShares;
    uint256 public totalAssets;

    uint256 public depositFeeBps;
    uint256 public constant MAX_FEE = 1000;
    uint256 public constant BPS = 10_000;

    mapping(address => uint256) public shares;

    event Deposited(address indexed user, uint256 assets, uint256 sharesMinted, uint256 fee);

    event Withdrawn(address indexed user, uint256 assets, uint256 sharesBurned);

    event SharesTransferred(address indexed from, address indexed to, uint256 shares);

    event FeeUpdated(uint256 newFee);

    constructor(address _asset, uint256 _initialFee) Ownable() {
        require(_asset != address(0), "Invalid asset");
        require(_initialFee <= MAX_FEE, "Fee too high");

        asset = IERC20(_asset);
        depositFeeBps = _initialFee;
    }

    // Deposit ERC20 tokens and receive vault shares
    function deposit(uint256 amount) external {
        require(amount > 0, "Zero deposit");

        uint256 fee = (amount * depositFeeBps) / BPS;
        uint256 netAmount = amount - fee;

        uint256 sharesToMint;

        if (totalShares == 0 || totalAssets == 0) {
            sharesToMint = netAmount;
        } else {
            sharesToMint = (netAmount * totalShares) / totalAssets;
        }

        require(sharesToMint > 0, "Zero shares");

        asset.transferFrom(msg.sender, address(this), amount);

        totalAssets += netAmount;
        totalShares += sharesToMint;
        shares[msg.sender] += sharesToMint;

        emit Deposited(msg.sender, amount, sharesToMint, fee);
    }

    // Withdraw underlying tokens by burning shares
    function withdraw(uint256 sharesToBurn) external {
        require(sharesToBurn > 0, "Zero shares");
        require(shares[msg.sender] >= sharesToBurn, "Insufficient shares");

        uint256 assetsToWithdraw = (sharesToBurn * totalAssets) / totalShares;

        require(assetsToWithdraw <= totalAssets, "Insufficient assets");

        shares[msg.sender] -= sharesToBurn;
        totalShares -= sharesToBurn;
        totalAssets -= assetsToWithdraw;

        require(asset.transfer(msg.sender, assetsToWithdraw), "Transfer failed");

        emit Withdrawn(msg.sender, assetsToWithdraw, sharesToBurn);
    }

    // Transfer vault shares to another user
    function transferShares(address recipient, uint256 amount) external {
        require(recipient != address(0), "Zero address");
        require(amount > 0, "Zero amount");
        require(shares[msg.sender] >= amount, "Insufficient shares");

        shares[msg.sender] -= amount;
        shares[recipient] += amount;

        emit SharesTransferred(msg.sender, recipient, amount);
    }

    // Owner updates deposit fee
    function setDepositFee(uint256 newFee) external onlyOwner {
        require(newFee <= MAX_FEE, "Fee too high");

        depositFeeBps = newFee;

        emit FeeUpdated(newFee);
    }

    // Convert shares to underlying asset value
    function convertToAssets(uint256 shareAmount) external view returns (uint256) {
        if (totalShares == 0) return 0;

        return (shareAmount * totalAssets) / totalShares;
    }

    // Get user's share balance
    function balanceOf(address user) external view returns (uint256) {
        return shares[user];
    }
}
