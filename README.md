<h1>Theory</h1>

# vm cheat codes
Foundry provides similar helpers for other data types:
• vm.envUint("PRIVATE_KEY") — reads a uint256 (commonly used for private keys).
• vm.envString("RPC_URL") — reads a string.
• vm.envBool("IS_MAINNET") — reads a bool (true / false).
• vm.envOr("VAR_NAME", defaultValue) — reads a variable, or falls back to defaultValue instead of reverting if it's missing.

# Solidity Core Concepts: Visibility, State Mutability, Inheritance, and Data Locations

Understanding these four fundamental concepts is crucial for writing secure, gas-efficient, and well-structured smart contracts in Solidity.

---

## 1. Function & State Variable Visibility (`public`, `private`, `external`, `internal`)

Visibility specifiers define **who** can call a function or access a state variable.

### Comparison Table

| Visibility | Inside Current Contract | Derived (Child) Contracts | External Contracts / Users | Applicable To |
| :--- | :---: | :---: | :---: | :--- |
| **`public`** | ✅ Yes | ✅ Yes | ✅ Yes | Functions & State Variables |
| **`private`** | ✅ Yes | ❌ No | ❌ No | Functions & State Variables |
| **`internal`** | ✅ Yes | ✅ Yes | ❌ No | Functions & State Variables |
| **`external`** | ❌ No* | ❌ No* | ✅ Yes | Functions **Only** |

*\*Note: An `external` function can technically be called internally using `this.functionName()`, which makes an expensive external message call and is generally discouraged.*

### Where & Why to Use Them
* **`public`**: 
  * **Where:** Functions that need to be accessed by both external users (via dApps/wallets) and internal contract logic. For state variables, Solidity automatically generates a getter function.
  * **Why:** Provides maximum accessibility when open access is required.
* **`private`**: 
  * **Where:** Helper functions or sensitive internal logic that should *only* execute within the specific contract where they are defined.
  * **Why:** Prevents child contracts from accidentally calling or relying on internal implementation details. *(Note: `private` data is still visible on the blockchain; it only restricts contract-level access).*
* **`internal`**: 
  * **Where:** Core business logic or state variables meant to be shared across an inheritance hierarchy (e.g., OpenZeppelin base contracts).
  * **Why:** Enables code reuse in child contracts without exposing the functions to the outside world. (Default visibility for state variables).
* **`external`**: 
  * **Where:** Functions intended *only* to be called by external users or other contracts (e.g., `deposit()`, `transfer()`).
  * **Why:** **Gas optimization.** `external` functions can read parameters directly from `calldata` without copying them to `memory`, saving significant gas on large arrays or structs.

### Example
```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract VisibilityExample {
    uint256 public publicVar = 1;     // Auto-generates getter
    uint256 internal internalVar = 2; // Accessible here & in child contracts
    uint256 private privateVar = 3;   // Accessible ONLY here

    function externalFunc(uint256[] calldata data) external pure returns (uint256) {
        return data[0]; // Gas-efficient because it uses calldata
    }

    function internalFunc() internal pure returns (string memory) {
        return "Shared with children";
    }

    function privateFunc() private pure returns (string memory) {
        return "Strictly local";
    }

    function publicFunc() public pure returns (string memory) {
        return internalFunc(); // Can call internal/private functions
    }
}
```

---

## 2. State Mutability (`view` vs. `pure`)

State mutability keywords restrict what a function can do with the blockchain's state (storage variables, block data, balances, etc.).

### Comparison Table

| Keyword | Reads Blockchain State? | Modifies Blockchain State? | Gas Cost (External Call) | Gas Cost (Internal Call) |
| :--- | :---: | :---: | :---: | :---: |
| **`view`** | ✅ Yes | ❌ No | Free (0 gas) | Costs gas |
| **`pure`** | ❌ No | ❌ No | Free (0 gas) | Costs gas |
| *(None)* | ✅ Yes | ✅ Yes | Costs gas | Costs gas |

### Where & Why to Use Them
* **`view`**:
  * **Where:** Getter functions, balance checks, or calculations that depend on stored state variables (e.g., `balanceOf(address)`).
  * **Why:** Guarantees to the compiler and callers that the function won't alter the blockchain. Calling it off-chain (via RPC) requires no transaction and costs zero gas.
* **`pure`**:
  * **Where:** Mathematical utilities, string formatting, hashing helpers, or validation logic that relies *strictly* on the arguments passed into the function (e.g., `add(uint a, uint b)`).
  * **Why:** Enforces strict functional purity, making code easier to audit, test, and reason about. Like `view`, external off-chain calls are completely free.

### Example
```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MutabilityExample {
    uint256 public multiplier = 10;

    // VIEW: Reads 'multiplier' from state, does not modify it
    function calculateWithState(uint256 input) external view returns (uint256) {
        return input * multiplier;
    }

    // PURE: Neither reads nor modifies state; relies only on inputs
    function addNumbers(uint256 a, uint256 b) external pure returns (uint256) {
        return a + b;
    }
}
```

---

## 3. Inheritance Modifiers (`virtual` vs. `override`)

Solidity supports polymorphism through inheritance. `virtual` and `override` explicitly define how functions can be customized by child contracts.

### Comparison Table

| Keyword | Used In | Purpose |
| :--- | :--- | :--- |
| **`virtual`** | Base (Parent) Contract | Marks a function as **allowed** to be changed by inheriting contracts. |
| **`override`** | Derived (Child) Contract | Explicitly states that this function is **replacing** a parent's `virtual` function. |

### Where & Why to Use Them
* **`virtual`**:
  * **Where:** In base contracts or templates (like ERC-20 or ERC-721 standards) on functions where developers might need custom hooks or behaviors (e.g., `_beforeTokenTransfer`).
  * **Why:** Protects base contract integrity by ensuring only explicitly permitted functions can be altered. *(Note: Interface functions are implicitly `virtual`).*
* **`override`**:
  * **Where:** In child contracts when customizing inherited behavior. If inheriting from multiple contracts that share the same function signature, you must specify both: `override(ContractA, ContractB)`.
  * **Why:** Prevents accidental function shadowing and compiler ambiguity. It forces the developer to intentionally acknowledge they are altering parent logic.

### Example
```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Parent {
    // Marked 'virtual' so child contracts can customize it
    function greet() public pure virtual returns (string memory) {
        return "Hello from Parent";
    }
}

contract Child is Parent {
    // Marked 'override' to replace Parent's implementation
    function greet() public pure override returns (string memory) {
        return "Hello from Child";
    }
}
```

---
## 4. Data Locations (`storage`, `memory`, `calldata`)

For complex reference types (`arrays`, `structs`, `strings`, `bytes`), Solidity requires you to specify **where** the data lives during execution.

### Comparison Table

| Location | Persistence | Mutability | Gas Cost | Where It Can Be Used |
| :--- | :--- | :--- | :--- | :--- |
| **`storage`** | Permanent (On-chain) | Mutable (Read/Write) | **Highest** (SSTORE/SLOAD) | State variables, local pointers inside functions |
| **`memory`** | Temporary (Function scope) | Mutable (Read/Write) | **Moderate** | Function parameters, return values, local variables |
| **`calldata`** | Temporary (Transaction scope) | Immutable (Read-Only) | **Lowest** | `external` function parameters |

### Where & Why to Use Them
* **`storage`**:
  * **Where:** State variables declared at the contract level, or local references inside a function when you want to directly update a struct/array saved on the blockchain.
  * **Why:** Necessary whenever data must persist across transactions. Using a `storage` pointer inside a function avoids copying an entire struct into `memory` just to modify one field.
* **`memory`**:
  * **Where:** Temporary variables created inside a function, return values, or function parameters that you need to modify before using or saving.
  * **Why:** Much cheaper than `storage` because it clears once the function finishes executing. Essential when you need a mutable working copy of data.
* **`calldata`**:
  * **Where:** Input parameters of `external` functions (e.g., `string calldata _name`).
  * **Why:** **Maximum gas efficiency.** Because `calldata` is read-only and comes directly from the transaction payload, Solidity doesn't need to allocate memory or copy the data. Always prefer `calldata` over `memory` for `external` function inputs unless you need to mutate the input.

### Example
```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract DataLocationExample {
    struct User {
        string name;
        uint256 score;
    }

    mapping(address => User) public users;

    // CALLDATA: Cheapest way to accept string input in an external function
    function registerUser(string calldata _name) external {
        // STORAGE: Directly modifies the persistent state on the blockchain
        users[msg.sender] = User(_name, 0);
    }

    function updateScore(uint256 _newScore) external {
        // STORAGE POINTER: Modifies the blockchain state directly without copying
        User storage userRef = users[msg.sender];
        userRef.score = _newScore;
    }

    function previewFormattedName(address _user) external view returns (string memory) {
        // MEMORY: Creates a temporary copy in RAM; changes are NOT saved to blockchain
        User memory tempUser = users[_user];
        tempUser.name = string.concat("Player: ", tempUser.name);
        return tempUser.name;
    }
}
```

<h1> Oracle Automation </h1>
+# Chainlink Automation in Blockchain

## Developer Documentation: Concepts, Architecture, Solidity, Testing, Security, and the Move to CRE

> **Documentation date:** 5 December 2026\
> **Audience:** Solidity developers who understand basic smart contracts
> and want to build automated onchain systems.\
> **Primary tools discussed:** Solidity, Foundry, Anvil, Chainlink
> services, and the Chainlink Runtime Environment (CRE).

------------------------------------------------------------------------

## 1. Executive summary

A smart contract does not wake itself up. It executes only when a
transaction calls it. A contract can store a deadline, observe a price,
or record that a loan is overdue, but it cannot independently submit a
transaction when one of those conditions becomes true.

Automation solves this execution problem.

Historically, **Chainlink Automation** provided a decentralized network
that monitored registered smart contracts, checked whether predefined
conditions were satisfied, and submitted transactions to execute the
required contract logic. The contract remained responsible for enforcing
the actual business rules.

**Important lifecycle update:** Chainlink's current documentation states
that Automation v1.x sunsets on **30 June 2026** and Automation v2.1
sunsets on **31 July 2026** (testnet: 24 June 2026). Those dates have
passed as of this document's date. Chainlink directs developers to
migrate to the **Chainlink Runtime Environment (CRE)**. Therefore:

-   Learn the Automation concepts and interfaces because they explain a
    large amount of existing Solidity code and historical integrations.
-   Do not start a new production integration by blindly copying an old
    `AutomationCompatibleInterface` / `checkUpkeep` / `performUpkeep`
    tutorial.
-   For a new Chainlink workflow, study CRE triggers, callbacks,
    capabilities, consensus, EVM reads, and EVM writes.
-   Check the current official documentation and network support before
    deploying anything.

Official lifecycle notice: [Chainlink Automation
introduction](https://docs.chain.link/chainlink-automation/introduction)\
Migration guide: [Migrate from Chainlink Automation to
CRE](https://docs.chain.link/cre/reference/cla-migration)

------------------------------------------------------------------------

## 2. The problem: why smart contracts need automation

Consider a time-locked vault:

1.  Alice deposits tokens.
2.  The contract records that the funds can be released after 30 days.
3.  Thirty days pass.
4.  Alice expects the vault to release the funds.

The passage of time does not execute Solidity code. Even after 30 days,
the contract state remains unchanged until a transaction calls a
function.

The same limitation appears in many applications:

-   A lending protocol must liquidate an unhealthy position.
-   An options protocol must settle an expired option.
-   A subscription contract must process a due payment.
-   An escrow must release funds after a deadline.
-   A DeFi protocol must rebalance a position when a condition is met.
-   A game must resolve a round after its closing time.

A user or an external service could submit the transaction manually. But
this creates operational problems: users may forget, be offline, lack
gas, or have no incentive to execute someone else's task.

An automation network provides a decentralized execution service. It
monitors for eligible work and submits transactions when its conditions
and policies allow.

### 2.1 Automation does not make a contract autonomous

Automation is not a background thread inside the EVM. It is an external
network that interacts with the blockchain through transactions.

The distinction is important:

  -----------------------------------------------------------------------
  Smart contract                      Automation network
  ----------------------------------- -----------------------------------
  Stores authoritative state          Observes state and trigger
                                      conditions

  Defines what is allowed             Determines when to attempt
                                      execution

  Validates inputs and permissions    Submits an execution transaction

  Enforces invariants                 Does not replace contract security

  Emits events and updates state      Observes configured events or
                                      conditions
  -----------------------------------------------------------------------

The contract must remain safe even if an automation transaction is
delayed, repeated, or submitted with unexpected data.

------------------------------------------------------------------------

## 3. Historical Chainlink Automation: core concepts

This section explains the legacy Automation architecture. It is useful
for understanding older projects, tutorials, audits, and the
`checkUpkeep` / `performUpkeep` design pattern.

### 3.1 Upkeep

An **upkeep** was a registered automation task. It connected:

-   A target smart contract.
-   A trigger type and configuration.
-   Optional check data.
-   Execution gas and funding settings.
-   A Chainlink Automation registry.

For example, an upkeep could tell the network to monitor a contract and
execute its `performUpkeep` function when `checkUpkeep` reports that a
task is ready.

### 3.2 `checkUpkeep`

`checkUpkeep(bytes calldata checkData)` is the read-only
condition-checking function in the legacy custom-logic pattern.

It answers:

> Is there work that should be performed now?

A typical implementation:

``` solidity
function checkUpkeep(
    bytes calldata checkData
)
    external
    view
    returns (bool upkeepNeeded, bytes memory performData)
{
    upkeepNeeded = block.timestamp >= lastTimeStamp + interval;
    performData = checkData;
}
```

Important properties:

-   It should not modify contract state.
-   It should be deterministic from the relevant chain state and
    supplied data.
-   It should be efficient because it may be evaluated repeatedly.
-   It should return `false` when no work is required.
-   It should not be treated as an authorization boundary.

### 3.3 `performUpkeep`

`performUpkeep(bytes calldata performData)` is the state-changing
execution function in the legacy pattern.

It performs the work after an upkeep is selected.

``` solidity
function performUpkeep(bytes calldata performData) external {
    // Re-check the condition onchain.
    if (block.timestamp < lastTimeStamp + interval) {
        return;
    }

    lastTimeStamp = block.timestamp;
    counter++;

    emit TaskPerformed(counter, block.timestamp);
}
```

**Always validate the condition again inside `performUpkeep`.** The
state can change between an offchain check and the execution transaction
being mined. A check result is not a guarantee that the condition
remains true.

### 3.4 `checkData` and `performData`

These are arbitrary byte arrays used to pass configuration or execution
information.

-   `checkData` is supplied when the upkeep is configured. It can
    identify what the checker should inspect.
-   `performData` is returned by the check and passed to the execution
    function.

Do not assume these values are trusted. Decode them carefully, validate
bounds, and verify that the decoded data is still valid against current
onchain state.

### 3.5 Automation-compatible interface

Legacy custom-logic contracts commonly implemented:

``` solidity
interface AutomationCompatibleInterface {
    function checkUpkeep(
        bytes calldata checkData
    )
        external
        returns (bool upkeepNeeded, bytes memory performData);

    function performUpkeep(bytes calldata performData) external;
}
```

The exact interface and imports should be checked against the version of
the source code being studied. This is a historical interface reference,
not a recommendation to deploy a new legacy upkeep.
