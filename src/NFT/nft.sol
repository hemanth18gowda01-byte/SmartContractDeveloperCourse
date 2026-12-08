// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC721} from
    "@openzeppelin/contracts/token/ERC721/ERC721.sol";

contract BasicNFT is ERC721 {

    uint256 private tokenId;

    constructor() ERC721("Harshith", "NFT") {}

    function mintNFT() public {
        tokenId++;

        _safeMint(msg.sender, tokenId);
    }
}