// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {BasicNFT} from "../src/NFT/nft.sol";

contract BasicNFTTest is Test {

    BasicNFT nft;

    address alice = address(1);
    address bob = address(2);

    function setUp() public {
        nft = new BasicNFT();
    }

    function testMintNFT() public {

        vm.prank(alice);

        nft.mintNFT();

        assertEq(nft.ownerOf(1), alice);
    }

    function testMintMultipleNFTs() public {

        vm.startPrank(alice);

        nft.mintNFT();
        nft.mintNFT();

        vm.stopPrank();

        assertEq(nft.ownerOf(1), alice);
        assertEq(nft.ownerOf(2), alice);
    }

    function testDifferentUsersMintNFTs() public {

        vm.prank(alice);
        nft.mintNFT();

        vm.prank(bob);
        nft.mintNFT();

        assertEq(nft.ownerOf(1), alice);
        assertEq(nft.ownerOf(2), bob);
    }
}