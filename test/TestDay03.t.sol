//SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {VotingSystem} from "../src/Day_03.sol";
import {DeployDay03} from "../script/DeployDay03.s.sol";
import {StdInvariant} from "forge-std/StdInvariant.sol";

contract TestDay03 is Test {
    VotingSystem public votingSystem;

    function setUp() external {
        DeployDay03 deployer = new DeployDay03();
        deployer.run();
        votingSystem = deployer.votingSystem();
    }

    function testAdminmodifier() public {
        vm.prank(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        address contractOwner = votingSystem.i_OWNER();
        assertEq(contractOwner, 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
    }

    function testFuzzNotAdmin(address nonOwner) public {
        vm.assume(nonOwner != 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        vm.prank(nonOwner);
        vm.expectRevert(VotingSystem.NotAdmin.selector);
        votingSystem.addCandidate("1", "Candidate 1", 0);
    }

    function testAddCandidate() public {
        vm.prank(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        votingSystem.addCandidate("1", "Candidate 1", 0);
        (bytes32 candidateId, string memory candidateName, int256 numberOfVotes) =
            votingSystem.addressToCandidate(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        assertEq(candidateId, "1");
        assertEq(candidateName, "Candidate 1");
        assertEq(numberOfVotes, 0);
    }

    function testVote() public {
        vm.prank(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        votingSystem.addCandidate("1", "Candidate 1", 0);
        vm.prank(msg.sender);
        votingSystem.vote(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        VotingSystem.Candidate memory updatedCandidate =
            votingSystem.getCandidate(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        assertEq(updatedCandidate.numberOfVotes, 1);
    }

    function testGetCandidateCount() public {
        vm.prank(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        votingSystem.addCandidate("1", "Candidate 1", 0);
        uint256 candidateCount = votingSystem.getCandidateCount();
        assertEq(candidateCount, 1);
        (bytes32 candidateId, string memory candidateName, int256 numberOfVotes) =
            votingSystem.addressToCandidate(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        assertEq(candidateId, "1");
        assertEq(candidateName, "Candidate 1");
        assertEq(numberOfVotes, 0);
    }

    function testFuzzAlreadyVoted(address voter) public {
        vm.assume(voter != 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        vm.prank(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        votingSystem.addCandidate("1", "Candidate 1", 0);
        vm.prank(voter);
        votingSystem.vote(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        vm.prank(voter);
        vm.expectRevert(VotingSystem.AlreadyVoted.selector);
        votingSystem.vote(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
    }

    function testFuzzNoCandidateFound(address voter) public {
        vm.assume(voter != 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        vm.prank(voter);
        vm.expectRevert(VotingSystem.NoCandidateFound.selector);
        votingSystem.vote(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
    }

    function testGetCandidate() public {
        vm.prank(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        votingSystem.addCandidate("1", "Candidate 1", 0);
        VotingSystem.Candidate memory candidate = votingSystem.getCandidate(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        assertEq(candidate.candidateId, "1");
        assertEq(candidate.candidateName, "Candidate 1");
        assertEq(candidate.numberOfVotes, 0);
    }
}
