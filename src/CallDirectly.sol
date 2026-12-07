//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

/*
call : How we call functions to change the state of a contract
staticcall : This is how we do our "view" or "pure" function calls , and potentially read from the state of a contract

In order to call a function using only the data field of call , we need to encode:
    1. The function selector (4 bytes)
    2. The function arguments (padded to 32-byte boundaries)
 
Now each contract assigns each function it has a function ID. This is known as the "function selector" 
--> The "function selector" is the first 4 bytes of the Keccak-256 hash of the function signature.
--> The "function signature" is the string that defines the function's name and parameter types.
*/
contract CallDirectly{}