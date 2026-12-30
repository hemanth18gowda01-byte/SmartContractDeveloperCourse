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

------------------------------------------------------------------------

## 4. Historical trigger types

Legacy Automation supported different ways to decide when an upkeep
should run.

### 4.1 Custom logic trigger

The network periodically evaluated a contract's check logic. The
contract determined whether a condition was satisfied.

Examples:

-   A position's health factor falls below a threshold.
-   An auction has reached its end time.
-   A vault has accumulated enough eligible work.
-   A scheduled task is due.

Use custom logic when the condition is derived from contract state and
is not simply the occurrence of one particular event.

### 4.2 Time-based trigger

A time-based upkeep was configured to run on a schedule or interval.

Examples:

-   Run a maintenance function every hour.
-   Process a batch once per day.
-   Update a periodic state variable.
-   Start a new game round at a configured cadence.

A time-based trigger still results in a transaction. It does not mean
the EVM itself has a timer.

### 4.3 Log trigger

A log trigger reacts to a matching event emitted by a contract.

Example:

``` solidity
event OrderCreated(
    uint256 indexed orderId,
    address indexed trader,
    uint256 amount
);
```

A log-triggered workflow can use the event's address, topics, and data
to identify relevant work. The target contract must still verify that
the order exists, has not already been processed, and is eligible for
execution.

Events are useful signals, but they are not authoritative state. The
contract's storage and validation rules remain authoritative.

### 4.4 StreamsLookup (advanced historical feature)

Legacy Automation could integrate with Chainlink Data Streams through a
`StreamsLookup` flow. This allowed an upkeep to request a signed Data
Streams report and use it during execution.

A simplified conceptual sequence:

1.  A trigger identifies an opportunity.
2.  The check logic requests a Streams report.
3.  The report is obtained through the configured data service.
4.  The report is supplied to the execution path.
5.  The target contract verifies the report with the appropriate
    verifier.
6.  The contract applies the business rule only if verification
    succeeds.

This is different from blindly trusting a price passed in calldata.
Always verify signed reports using the correct onchain verifier and feed
configuration.

Reference: [Data Streams
architecture](https://docs.chain.link/data-streams/architecture)

------------------------------------------------------------------------

## 5. Historical Automation architecture

At a high level, the legacy architecture involved:

1.  **Target contract:** Your Solidity contract, containing the business
    logic.
2.  **Automation nodes / DON:** Independent node operators that
    monitored work and coordinated execution.
3.  **Registry:** Onchain infrastructure that managed registered upkeeps
    and execution.
4.  **Trigger/check mechanism:** The method used to identify eligible
    work.
5.  **Transaction execution:** A transaction calling the target
    contract.
6.  **Funding and billing:** The upkeep's configured payment and
    execution costs.

The network did not gain unrestricted control over your contract. It
could call the configured target function, but the target contract's own
access controls and validations determined what the call could actually
do.

### 5.1 Why decentralized monitoring matters

A single server can fail, be censored, lose connectivity, or be
compromised. A decentralized oracle network uses multiple independent
operators and a consensus mechanism to reduce dependence on one
operator.

Decentralization does not mean zero downtime or guaranteed execution at
an exact second. Blockchain congestion, gas conditions, configuration
errors, funding, chain reorganizations, and service availability can all
affect execution.

------------------------------------------------------------------------

## 6. A historical Solidity example: time-based counter

The following example demonstrates the legacy design pattern. It is
intended for learning and code-reading. Do not register it as a new
production Automation upkeep after the published sunset dates.

### 6.1 Contract

``` solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract LegacyTimeAutomationExample {
    uint256 public immutable interval;
    uint256 public lastTimeStamp;
    uint256 public counter;

    event TaskPerformed(
        uint256 indexed counter,
        uint256 timestamp
    );

    constructor(uint256 updateInterval) {
        require(updateInterval > 0, "Interval must be positive");

        interval = updateInterval;
        lastTimeStamp = block.timestamp;
    }

    // Read-only condition check.
    function checkUpkeep(
        bytes calldata
    )
        external
        view
        returns (bool upkeepNeeded, bytes memory performData)
    {
        upkeepNeeded =
            block.timestamp >= lastTimeStamp + interval;

        performData = bytes("");
    }

    // State-changing execution.
    function performUpkeep(bytes calldata) external {
        // Re-check onchain. Never trust an earlier offchain check.
        if (block.timestamp < lastTimeStamp + interval) {
            return;
        }

        lastTimeStamp = block.timestamp;
        counter++;

        emit TaskPerformed(counter, block.timestamp);
    }
}
```

### 6.2 What happens

Assume the interval is 60 seconds.

-   Deployment records the initial timestamp.
-   Before 60 seconds have passed, `checkUpkeep` returns `false`.
-   Once the interval has passed, it returns `true`.
-   An execution transaction calls `performUpkeep`.
-   `performUpkeep` checks the interval again.
-   If eligible, it updates the timestamp and increments the counter.

### 6.3 Why the execution function re-checks

Imagine the network checks the contract at time T and determines that
work is due. Before its transaction is mined, another transaction
updates the state. If the execution function blindly trusts the earlier
result, it might perform stale or duplicate work.

The execution function must be safe when called:

-   Too early.
-   More than once.
-   After another actor has changed the state.
-   With malformed or stale calldata.

For some applications, returning without reverting is appropriate. For
others, a custom error may be more suitable. Choose behavior
deliberately and test it.

------------------------------------------------------------------------

## 7. Designing robust automation-compatible contracts

Automation is an execution mechanism. It is not a substitute for good
contract architecture.

### 7.1 Make execution idempotent

An operation is idempotent when repeating it does not produce an
unintended additional effect.

For example, a settlement function should not pay the same order twice.

``` solidity
mapping(uint256 => bool) public settled;

function settle(uint256 orderId) external {
    require(!settled[orderId], "Already settled");

    // Verify that the order exists and is eligible.
    // Mark it before making external calls.
    settled[orderId] = true;

    // Perform the settlement.
}
```

The exact ordering depends on the design, but state should be updated
before potentially reentrant external interactions when following
checks-effects-interactions.

### 7.2 Use explicit state machines

For complex processes, use an enum instead of relying on several loosely
related booleans.

``` solidity
enum OrderStatus {
    None,
    Open,
    Executable,
    Completed,
    Cancelled
}
```

Then validate legal transitions:

-   `Open -> Executable`
-   `Executable -> Completed`
-   `Open -> Cancelled`

Do not permit `Completed -> Completed` to cause a second payout.

### 7.3 Keep check logic cheap

A monitoring function may be evaluated repeatedly. Avoid:

-   Iterating over an unbounded array.
-   Scanning every user or position.
-   Making unnecessary external calls.
-   Decoding large data structures when a small identifier is enough.

For large systems, use queues, bounded batches, indexed work, or
event-driven triggers.

### 7.4 Bound the amount of work per transaction

A transaction has a gas limit. A function that processes every pending
item can eventually become impossible to execute.

Prefer bounded batches:

``` solidity
function processBatch(uint256 maxItems) external {
    require(maxItems > 0, "Zero batch");

    uint256 processed;

    while (
        processed < maxItems &&
        nextItem < items.length
    ) {
        _process(items[nextItem]);
        nextItem++;
        processed++;
    }
}
```

Production code must also handle failed items, partial completion, and
cursor correctness.

### 7.5 Do not make `tx.origin` authorization decisions

Use `msg.sender` and explicit roles or permissions. Do not assume a
transaction was initiated by a particular user just because automation
submitted it.

### 7.6 Do not assume an exact execution time

A schedule is a target cadence, not a guarantee that a transaction is
mined at the exact wall-clock second. Design deadlines and grace periods
accordingly.

------------------------------------------------------------------------

## 8. Security checklist for automated smart contracts

Automation introduces a public execution path. Treat the target function
as an externally callable entry point.

### Access control

-   Decide whether anyone may call the execution function.
-   If execution must be restricted, use a well-designed role or trusted
    forwarder pattern appropriate to the current service.
-   Do not hardcode assumptions about a legacy Automation registry or
    forwarder into a new architecture.
-   Ensure administrative functions have clear access controls.

### State validation

-   Re-check all business conditions during execution.
-   Validate that the item exists.
-   Validate status and expiry.
-   Prevent duplicate processing.
-   Reject invalid identifiers and malformed calldata.
-   Check balances and accounting invariants before transferring assets.

### Reentrancy and external calls

-   Follow checks-effects-interactions.
-   Use a reentrancy guard where appropriate.
-   Consider malicious token implementations and external recipients.
-   Handle low-level call failures explicitly.
-   Avoid assuming external calls always succeed.

### Gas and denial of service

-   Bound loops and batch sizes.
-   Avoid unbounded storage iteration.
-   Ensure one bad item cannot permanently block all later items.
-   Consider whether a revert on one item should halt an entire batch.
-   Measure gas using realistic state sizes.

### Oracle and trigger assumptions

-   A trigger is not proof that the business condition is still valid.
-   An event is not a substitute for checking storage.
-   A price report must be verified using the correct verifier and feed
    identity.
-   A delayed execution must not create an unsafe outcome.
-   Do not use `block.timestamp` as a high-precision clock.

### Economic safety

-   Understand who pays for execution.
-   Consider whether an attacker can make the contract perform expensive
    work repeatedly.
-   Avoid paying arbitrary caller-supplied rewards without validating
    eligibility.
-   Consider MEV, transaction ordering, and front-running for
    financially sensitive operations.

------------------------------------------------------------------------

## 9. Testing the legacy pattern with Foundry

Even though the legacy service has sunset, the Solidity pattern is still
useful for learning testing concepts.

### 9.1 Unit tests to write

For the time-based example, test:

1.  Constructor rejects a zero interval.
2.  `checkUpkeep` returns false before the interval.
3.  `checkUpkeep` returns true after the interval.
4.  `performUpkeep` does not increment too early.
5.  `performUpkeep` increments once when due.
6.  A second immediate call does not increment again.
7.  The timestamp updates after successful execution.
8.  Large time jumps do not break the contract.

### 9.2 Example Foundry test

``` solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {LegacyTimeAutomationExample} from
    "../src/LegacyTimeAutomationExample.sol";

contract LegacyTimeAutomationExampleTest is Test {
    LegacyTimeAutomationExample automation;

    uint256 constant INTERVAL = 60;

    function setUp() public {
        automation =
            new LegacyTimeAutomationExample(INTERVAL);
    }

    function testCheckUpkeepFalseBeforeInterval() public {
        vm.warp(block.timestamp + INTERVAL - 1);

        (bool needed,) = automation.checkUpkeep("");

        assertFalse(needed);
    }

    function testCheckUpkeepTrueAfterInterval() public {
        vm.warp(block.timestamp + INTERVAL);

        (bool needed,) = automation.checkUpkeep("");

        assertTrue(needed);
    }

    function testPerformUpkeepUpdatesCounter() public {
        vm.warp(block.timestamp + INTERVAL);

        automation.performUpkeep("");

        assertEq(automation.counter(), 1);
    }

    function testCannotPerformTwiceForSameInterval() public {
        vm.warp(block.timestamp + INTERVAL);

        automation.performUpkeep("");
        automation.performUpkeep("");

        assertEq(automation.counter(), 1);
    }

    function testPerformUpkeepDoesNothingTooEarly() public {
        automation.performUpkeep("");

        assertEq(automation.counter(), 0);
    }
}
```

Run:

``` bash
forge test -vvv
```

### 9.3 More advanced tests

For a real protocol, add:

-   Fuzz tests for interval and timestamp boundaries.
-   Invariant tests for accounting and one-time execution.
-   Tests for malformed `performData`.
-   Tests for multiple eligible items.
-   Tests for partial batch failure.
-   Tests for reentrancy.
-   Gas snapshots for realistic batch sizes.
-   Tests where a user changes or cancels an item after it was detected
    but before execution.

------------------------------------------------------------------------

## 10. Chainlink Automation and Chainlink CRE: the current direction

Chainlink's current documentation directs developers from legacy
Automation to **Chainlink Runtime Environment (CRE)**.

CRE is an orchestration environment for building workflows. It uses a
trigger-and-callback model, a CRE SDK (Go or TypeScript), and a
decentralized network to coordinate workflow execution and capabilities.

Official overview: [What is CRE?](https://docs.chain.link/cre/overview)

### 10.1 CRE building blocks

  -----------------------------------------------------------------------
  Concept                             Meaning
  ----------------------------------- -----------------------------------
  Workflow                            The compiled unit of logic deployed
                                      to CRE

  Trigger                             The event that starts an execution

  Callback                            The code that runs when the trigger
                                      fires

  Handler                             Connects a trigger to a callback

  Workflow DON                        Coordinates workflow execution

  Capability                          A service such as HTTP, EVM read,
                                      or EVM write

  Consensus                           Nodes independently execute and
                                      aggregate verified results
  -----------------------------------------------------------------------

A CRE workflow is not simply a Solidity contract with a timer. It is
offchain workflow code that can interact with external services and
blockchains through capabilities.

### 10.2 CRE triggers

Common trigger families include:

-   **Cron trigger:** Starts a workflow according to a schedule.
-   **EVM log trigger:** Starts a workflow when a matching EVM event is
    observed.
-   **HTTP trigger:** Starts a workflow through an HTTP request, subject
    to the supported configuration.
-   **Solana log trigger:** Starts a workflow from a matching Solana
    program event.

Always consult the current trigger documentation for configuration and
availability.

### 10.3 CRE execution lifecycle

A simplified workflow lifecycle:

1.  A trigger fires.
2.  The Workflow DON coordinates execution.
3.  Each node runs the callback independently.
4.  The callback invokes capabilities such as HTTP or EVM reads.
5.  Results are verified and aggregated through consensus.
6.  The workflow can prepare an onchain write.
7.  The relevant write capability submits the transaction.
8.  The target contract validates the call and updates state.

CRE executions are independent. Do not rely on local variables from a
previous workflow execution as persistent state. Store authoritative
application state onchain or in an appropriate durable system.

### 10.4 Why this matters to Solidity developers

Your Solidity contract still defines the onchain rules. CRE can provide
the orchestration that decides when to read, calculate, and submit a
transaction.

A useful separation is:

-   Solidity: authorization, state transitions, accounting, and
    invariants.
-   CRE workflow: trigger handling, external data retrieval,
    orchestration, and transaction submission.
-   Blockchain: authoritative state and final execution record.

------------------------------------------------------------------------

## 11. CRE learning and implementation workflow

The following is a practical route for a Solidity developer moving from
legacy Automation concepts to CRE.

### Step 1: Learn the CRE overview

Read:

-   [CRE overview](https://docs.chain.link/cre/overview)
-   [CRE getting
    started](https://docs.chain.link/cre/getting-started/overview)

Understand workflows, triggers, callbacks, capabilities, simulation, and
deployment.

### Step 2: Install the CRE CLI

Follow the official installation guide for your operating system:

[CRE CLI
installation](https://docs.chain.link/cre/getting-started/cli-installation)

Use the version and commands in the current documentation. CLI commands
and SDK versions can change.

### Step 3: Build a cron-triggered workflow

Start with a small workflow that runs on a schedule and logs a result.

Learn:

-   Trigger configuration.
-   Handler registration.
-   Callback arguments.
-   Workflow configuration.
-   Simulation and logs.

Reference: [Cron
trigger](https://docs.chain.link/cre/guides/workflows/triggers/cron-trigger)

### Step 4: Read EVM state

Create or deploy a simple Solidity contract with a public state
variable. Use CRE's EVM read capability to retrieve that value.

Reference: [EVM onchain
read](https://docs.chain.link/cre/guides/evm/reads)

### Step 5: Write to an EVM contract

Create a contract with a narrowly scoped function, such as incrementing
a counter or recording a scheduled execution. Use CRE's EVM write
capability to submit a transaction.

Reference: [EVM onchain
write](https://docs.chain.link/cre/guides/evm/writes)

### Step 6: Learn event-driven workflows

Deploy a contract that emits an event. Configure an EVM log trigger to
start a workflow when that event is observed.

Reference: [EVM log
trigger](https://docs.chain.link/cre/guides/workflows/triggers/evm-log-trigger)

### Step 7: Simulate before deployment

Use simulation to test the workflow, inspect logs, and validate behavior
before requesting production deployment access.

Reference: [Simulating
workflows](https://docs.chain.link/cre/guides/operations/simulating-workflows)

### Step 8: Study operational controls

Learn how to request deployment access, link wallet keys if required,
deploy, activate, pause, update, monitor, and delete workflows.

Start at: [CRE workflow
operations](https://docs.chain.link/cre/guides/operations/deploying-workflows)

------------------------------------------------------------------------

## 12. Example project: automated escrow release

This project is a good bridge between Solidity and workflow automation.

### 12.1 Requirements

A buyer deposits funds into escrow. The contract stores a release
timestamp. After the timestamp, an automated workflow can attempt to
release funds to the seller.

### 12.2 Suggested architecture

``` text
Buyer
  |
  | deposit funds + release time
  v
Escrow Solidity Contract
  |
  | stores amount, buyer, seller, releaseAt, status
  |
  +--------------------------+
                             |
                             v
                    CRE Cron Workflow
                             |
                             | reads escrow state
                             | checks releaseAt and status
                             v
                    CRE EVM Write Capability
                             |
                             | submits release transaction
                             v
                    Escrow.release()
                             |
                             | re-validates onchain
                             | marks released
                             | transfers funds
                             v
                           Seller
```

### 12.3 Contract responsibilities

The escrow contract should:

-   Store buyer, seller, amount, release time, and status.
-   Accept deposits safely.
-   Expose the data required by the workflow.
-   Enforce that the escrow is funded and not already released.
-   Enforce that the release time has passed.
-   Prevent duplicate release.
-   Handle failed transfers safely.
-   Provide a dispute or cancellation path if required by the product
    design.

### 12.4 Workflow responsibilities

The workflow should:

-   Run on a suitable schedule or react to a relevant event.
-   Read escrow state from the correct chain and contract.
-   Determine which escrow is eligible.
-   Submit the release transaction.
-   Handle transaction errors and retries according to the service's
    documented behavior.
-   Avoid assuming that an earlier read guarantees the state is
    unchanged at execution time.

### 12.5 Important design decision

Do not build an unbounded workflow that reads every escrow ever created.
For a real application, consider event-driven indexing, bounded batches,
pagination, or a queue of eligible IDs. The contract must still validate
every release independently.

------------------------------------------------------------------------

## 13. More real-world use cases

  -----------------------------------------------------------------------
  Use case                Trigger or condition    Onchain action
  ----------------------- ----------------------- -----------------------
  DeFi liquidation        Position becomes        Liquidate eligible
                          unhealthy               collateral

  Auction settlement      Auction deadline passes Finalize winner and
                                                  distribute funds

  Subscription            Billing period becomes  Process a permitted
                          due                     payment

  Escrow                  Release condition is    Release locked assets
                          satisfied               

  Options                 Expiration is reached   Settle the option

  Vault maintenance       Scheduled interval      Rebalance or update
                                                  accounting

  NFT reveal              Reveal condition is met Enable metadata reveal

  DAO operations          Approved execution time Execute a queued
                                                  proposal

  Insurance               Verified claim          Process a payout
                          condition               

  Gaming                  Round completion event  Resolve the round
  -----------------------------------------------------------------------

These are architectural examples, not guarantees that every use case is
suitable for full automation. Financial actions require careful
validation, monitoring, and emergency controls.

------------------------------------------------------------------------
## 14. Automation versus other Chainlink products

Chainlink offers multiple services. They solve different problems.

  -----------------------------------------------------------------------
  Product                 Main purpose            Example
  ----------------------- ----------------------- -----------------------
  Automation (legacy)     Trigger and execute     Run a task when a
                          smart contract          condition is met
                          functions               

  CRE                     Orchestrate             Schedule work, read
                          decentralized workflows data, call APIs, write
                                                  to chains

  Data Feeds              Supply aggregated       ETH/USD price
                          reference data onchain  

  Data Streams            Supply low-latency      Time-sensitive trading
                          signed market data      data

  VRF                     Supply verifiable       Random NFT trait
                          randomness              selection

  CCIP                    Cross-chain messaging   Send a message or token
                          and token transfers     across chains
  -----------------------------------------------------------------------

Automation and data are not the same thing. A price feed can provide a
price, but it does not by itself guarantee that a liquidation function
will be called. A workflow can coordinate the trigger and transaction,
while the contract validates the price and position.

------------------------------------------------------------------------

## 15. Common mistakes

1.  **Expecting a contract to execute itself.** Solidity code runs only
    when a transaction invokes it.
2.  **Trusting `checkUpkeep` as final authorization.** Revalidate
    conditions in the state-changing function.
3.  **Processing the same item twice.** Use explicit status and one-time
    execution guards.
4.  **Scanning unbounded arrays.** Use bounded batches and scalable work
    discovery.
5.  **Trusting event data without checking storage.** Events are
    signals; validate current contract state.
6.  **Assuming exact timing.** Network execution and block inclusion can
    be delayed.
7.  **Ignoring funding and operational monitoring.** Automated execution
    still has operational costs and dependencies.
8.  **Confusing an oracle with automation.** Data delivery and
    transaction execution are distinct responsibilities.
9.  **Copying an outdated tutorial into a new deployment.** Check the
    product lifecycle and current official docs first.
10. **Putting critical business rules only in offchain workflow code.**
    Enforce security-critical rules in the target contract.

------------------------------------------------------------------------

## 16. Practical learning roadmap

A suggested sequence for a Solidity developer:

### Phase A --- Understand the execution model

-   Understand why contracts do not run by themselves.
-   Learn the historical upkeep model.
-   Read `checkUpkeep` and `performUpkeep` implementations.
-   Understand triggers, check data, perform data, and idempotency.

### Phase B --- Practice Solidity safety

-   Build a time-based state machine.
-   Build a bounded queue processor.
-   Add duplicate-execution protection.
-   Write Foundry unit, fuzz, and invariant tests.
-   Test stale and malformed execution data.

### Phase C --- Learn CRE

-   Install the CLI.
-   Build a cron workflow.
-   Read an EVM contract.
-   Write to an EVM contract.
-   Build an EVM log-triggered workflow.
-   Simulate, inspect logs, and learn deployment operations.

### Phase D --- Build a portfolio project

Build an automated escrow or auction settlement system.

Include:

-   Solidity contracts.
-   Foundry tests.
-   A CRE workflow.
-   A README with architecture and threat model.
-   A deployment and monitoring guide.
-   Tests for repeated triggers, delayed execution, and changed state.

------------------------------------------------------------------------

## 17. Glossary

-   **Automation:** A service that coordinates external execution of
    smart contract logic.
-   **Upkeep:** A registered task in the legacy Chainlink Automation
    model.
-   **DON:** Decentralized Oracle Network, a network of independent node
    operators.
-   **Trigger:** An event or schedule that starts a workflow.
-   **Callback:** The workflow function executed after a trigger.
-   **CRE:** Chainlink Runtime Environment.
-   **Idempotency:** A property where repeated execution does not cause
    unintended additional effects.
-   **Perform data:** Legacy Automation data passed to the execution
    function.
-   **Onchain read:** Retrieving blockchain state from a workflow.
-   **Onchain write:** Submitting a transaction that changes blockchain
    state.
-   **Reentrancy:** A class of vulnerability where an external call
    re-enters a contract before an operation is safely completed.

------------------------------------------------------------------------

## 18. Official references

Use official documentation as the source of truth. Product versions,
supported chains, CLI commands, and deployment requirements can change.

1.  [Chainlink Automation introduction and lifecycle
    notice](https://docs.chain.link/chainlink-automation/introduction)
2.  [Migrate from Chainlink Automation to
    CRE](https://docs.chain.link/cre/reference/cla-migration)
3.  [What is Chainlink CRE?](https://docs.chain.link/cre/overview)
4.  [CRE getting
    started](https://docs.chain.link/cre/getting-started/overview)
5.  [CRE CLI
    installation](https://docs.chain.link/cre/getting-started/cli-installation)
6.  [CRE cron
    trigger](https://docs.chain.link/cre/guides/workflows/triggers/cron-trigger)
7.  [CRE EVM log
    trigger](https://docs.chain.link/cre/guides/workflows/triggers/evm-log-trigger)
8.  [CRE EVM onchain read](https://docs.chain.link/cre/guides/evm/reads)
9.  [CRE EVM onchain
    write](https://docs.chain.link/cre/guides/evm/writes)
10. [CRE
    simulation](https://docs.chain.link/cre/guides/operations/simulating-workflows)
11. [CRE
    deployment](https://docs.chain.link/cre/guides/operations/deploying-workflows)
12. [Chainlink Data Streams
    architecture](https://docs.chain.link/data-streams/architecture)
13. [Chainlink data-feed circuit breaker
    example](https://docs.chain.link/quickstarts/circuit-breaker)

------------------------------------------------------------------------

## 19. Final takeaway

The central idea is simple:

**A smart contract defines what is allowed. An automation system helps
decide when to attempt it. The blockchain executes the transaction and
the contract enforces the rules.**

For learning, understand the legacy Chainlink Automation model because
its design patterns are common in existing code. For new Chainlink
development as of December 2026, prioritize CRE and its trigger,
callback, consensus, EVM read, and EVM write model. Never rely on a
tutorial's age or code alone: verify the current lifecycle, network
support, and deployment requirements in Chainlink's official
documentation.

# Non-Fungible Tokens (NFTs)

## Technical Documentation for Ethereum and Solidity Developers

**Level:** Beginner to intermediate

## 1. Introduction

A **Non-Fungible Token (NFT)** is a blockchain token that represents a
distinct item or record. Unlike interchangeable tokens, each NFT is
distinguishable by its token identifier and contract address.

NFTs can represent digital collectibles, artwork, game items,
memberships, event tickets, certificates, or claims associated with
physical assets.

An NFT does not automatically contain the image or asset it represents.
A smart contract usually records ownership and token information, while
metadata and media may be stored separately.

### Key properties

-   **Uniqueness:** A token is identified by a token ID within its
    contract.
-   **Ownership tracking:** The contract records the address that owns a
    token.
-   **Transferability:** Tokens can be transferred according to contract
    rules.
-   **Verifiability:** Blockchain data can be used to verify ownership
    and transaction history.
-   **Programmability:** Smart contracts define minting, transfer,
    approval, and other rules.

Uniqueness is scoped to a contract and token ID. The same token ID can
exist in many contracts.

## 2. Fungible Tokens vs. NFTs

A fungible asset is interchangeable with another unit of the same type
and value. ETH and ERC-20 tokens generally follow this model.

An NFT is individually identifiable. Token ID `101` is distinct from
token ID `102`, even if both belong to the same collection.

  -----------------------------------------------------------------------
  Property                ERC-20                  ERC-721
  ----------------------- ----------------------- -----------------------
  Identity                Units are               Each token has an
                          interchangeable         identifier

  Balance                 Quantity per address    Ownership of individual
                                                  token IDs

  Typical use             Currency, utility,      Collectibles, tickets,
                          governance              unique assets

  Transfer                Transfer an amount      Transfer a specific
                                                  token
  -----------------------------------------------------------------------

ERC-1155 can support both fungible and non-fungible token patterns.

## 3. How an NFT Works

An NFT system commonly has four components:

1.  **Smart contract:** Defines ownership, token IDs, permissions, and
    transfer rules.
2.  **Blockchain:** Stores contract state and transaction history.
3.  **Metadata:** Describes the token, often with a name, description,
    image, and attributes.
4.  **Media storage:** Holds the image, video, audio, or other content
    referenced by metadata.

For example, a contract may mint token ID `42` to Alice. The contract
records Alice as the owner. Its `tokenURI` may point to a JSON metadata
file, and that JSON may point to an image.

The image is not necessarily stored on-chain. The contract may only
store or generate a URI.

**NFT ownership is not automatically copyright ownership.** Copyright
and commercial rights depend on the applicable licence, agreement, and
law.
## 4. NFT Architecture

``` text
                 User / Wallet
                       |
                       | Transaction
                       v
                NFT Smart Contract
                 (ERC-721 / 1155)
                       |
             ---------------------
             |                   |
             v                   v
       Ownership State      Token Metadata URI
             |                   |
             v                   v
          Blockchain       Metadata JSON
                                 |
                                 v
                           Media Storage
                         (IPFS / HTTPS / etc.)
                                 |
                                 v
                           Image / Media
```

### On-chain data

-   Contract address
-   Token ID
-   Owner address
-   Approval information
-   Transfer history through events
-   Token URI or data used to construct it

### Off-chain data

-   Images and videos
-   Long descriptions
-   Attributes and traits
-   Large documents and media files

The on-chain/off-chain split affects cost, availability, privacy, and
trust assumptions.

## 5. NFT Standards

Token standards define common interfaces so wallets, marketplaces, and
other contracts can interact with tokens consistently.

### ERC-721

ERC-721 is a widely used standard for individually identifiable,
non-fungible tokens.

Important functions:

-   `balanceOf(owner)`: returns the number of NFTs owned by an address.
-   `ownerOf(tokenId)`: returns the owner of a token ID.
-   `transferFrom(from, to, tokenId)`: transfers a token.
-   `safeTransferFrom(from, to, tokenId)`: transfers with a receiver
    compatibility check.
-   `approve(to, tokenId)`: approves an address for one token.
-   `setApprovalForAll(operator, approved)`: grants or revokes operator
    approval.
-   `tokenURI(tokenId)`: returns the token metadata URI.

### ERC-1155

ERC-1155 is a multi-token standard. One contract can manage multiple
token IDs, including fungible, semi-fungible, and non-fungible token
types.

Important functions:

-   `balanceOf(account, id)`: returns an account's balance for a token
    ID.
-   `balanceOfBatch(accounts, ids)`: reads multiple balances.
-   `safeTransferFrom(from, to, id, value, data)`: transfers a quantity
    of a token ID.
-   `safeBatchTransferFrom(...)`: transfers multiple token IDs in one
    operation.
-   `setApprovalForAll(operator, approved)`: manages operator approval.

### Choosing a standard

  Requirement                                      Common choice
  ------------------------------------------------ ---------------
  Every item has distinct identity and ownership   ERC-721
  One contract manages multiple token types        ERC-1155
  Batch transfers are important                    ERC-1155
  Traditional NFT collection compatibility         ERC-721

The correct choice depends on the asset and transfer model.

## 6. ERC-721 in Detail

ERC-721 defines a common interface for non-fungible tokens.

### Core concepts

-   **Contract address:** Identifies the NFT collection contract.
-   **Token ID:** Identifies an NFT within that contract.
-   **Owner:** Address currently recorded as the token owner.
-   **Approval:** Permission for another address to transfer a
    particular token.
-   **Operator approval:** Permission for an operator to manage all of
    an owner's NFTs in that contract, subject to the standard.

### Important interface functions

``` solidity
function balanceOf(address owner)
    external view returns (uint256);

function ownerOf(uint256 tokenId)
    external view returns (address);

function transferFrom(
    address from,
    address to,
    uint256 tokenId
) external;

function safeTransferFrom(
    address from,
    address to,
    uint256 tokenId
) external;

function approve(address to, uint256 tokenId) external;

function setApprovalForAll(
    address operator,
    bool approved
) external;

function tokenURI(uint256 tokenId)
    external view returns (string memory);
```

These are interface examples, not a complete implementation. A compliant
contract must also implement required events, interface detection,
authorization rules, and other standard requirements.

### ERC-721 events

-   `Transfer(address indexed from, address indexed to, uint256 indexed tokenId)`
-   `Approval(address indexed owner, address indexed approved, uint256 indexed tokenId)`
-   `ApprovalForAll(address indexed owner, address indexed operator, bool approved)`

Events allow external applications to monitor token activity.

## 7. ERC-1155 in Detail

ERC-1155 represents balances using an account and token ID.

For example, a game contract might use ID `1` for a sword, ID `2` for
gold coins, and ID `3` for health potions. A balance is associated with
both the account and the ID.

Illustrative storage model:

``` solidity
mapping(uint256 id => mapping(address account => uint256))
    private balances;
```

This is not a complete ERC-1155 implementation.

When safe transfers send tokens to a smart contract, the recipient must
implement the appropriate receiver interface. This helps prevent tokens
being sent to contracts that cannot handle them.

## 8. NFT Metadata and Storage

Metadata describes an NFT and is commonly represented as JSON.

### Example metadata

``` json
{
  "name": "Digital Artwork #42",
  "description": "A sample NFT used for demonstration.",
  "image": "ipfs://bafy.../artwork.png",
  "attributes": [
    { "trait_type": "Background", "value": "Blue" },
    { "trait_type": "Rarity", "value": "Rare" }
  ]
}
```

### The `tokenURI` function

In ERC-721, `tokenURI(tokenId)` returns a URI for the token's metadata.
It may point to an HTTPS endpoint, an IPFS resource, another supported
URI scheme, or a data URI.

### Storage options

-   **IPFS:** Content-addressed storage. A CID identifies content;
    availability depends on nodes or pinning services continuing to
    provide it.
-   **Arweave:** A network designed for persistent data storage, subject
    to its protocol and economic assumptions.
-   **HTTPS server:** Convenient, but availability and integrity depend
    on the server operator unless additional verification is used.
-   **On-chain metadata:** Stored in contract state or generated by the
    contract. It can improve persistence and verifiability but may be
    expensive.

### Storage considerations

-   A URI does not guarantee that referenced content will remain
    available.
-   IPFS pinning helps availability but needs an operational plan.
-   If metadata can change, document who can change it and under what
    conditions.
-   Content-addressed storage helps detect changes because different
    content generally produces a different identifier.
-   Do not put personal or confidential information in public metadata.

## 9. Minting, Transferring, and Burning

### Minting

Minting creates a token and assigns it to an initial owner.

A typical process:

1.  A user or authorized account calls a mint function.
2.  The contract checks access rules and any required payment.
3.  The contract allocates a token ID.
4.  The contract records the initial owner.
5.  The contract emits a `Transfer` event from the zero address.

### Transferring

A transfer changes the recorded owner. The caller generally needs to be
the owner, an address approved for that token, or an approved operator.

The contract validates authorization and updates ownership.

### Burning

Burning destroys or removes a token according to the contract
implementation. It commonly checks authorization, removes the ownership
record, updates related state, and emits a `Transfer` event to the zero
address.

Burning does not necessarily delete off-chain media or metadata.

## 10. Marketplaces and Approvals

A marketplace generally needs permission to transfer an NFT when a sale
completes.

Typical listing flow:

1.  The owner approves the marketplace contract or operator.
2.  The marketplace records a listing or order.
3.  A buyer accepts the order and pays.
4.  The marketplace verifies the order and payment.
5.  The NFT is transferred to the buyer.
6.  Funds are distributed according to marketplace rules.

### Approval risks

-   Verify the contract address before approving.
-   Understand whether approval applies to one token or all tokens.
-   Avoid approving unknown contracts.
-   Revoke approvals that are no longer needed.
-   Review marketplace transfer and payment logic.

An operator approval can grant broad authority over an owner's NFTs in
that contract.

## 11. Building an NFT Contract with Solidity

For development, use a reviewed implementation such as OpenZeppelin
Contracts rather than writing token-standard logic from scratch.

### Example: Minimal ERC-721 contract

This example uses OpenZeppelin Contracts 5.x-style APIs. Install a
compatible version before compiling.

``` solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC721} from
    "@openzeppelin/contracts/token/ERC721/ERC721.sol";

import {Ownable} from
    "@openzeppelin/contracts/access/Ownable.sol";

contract MyNFT is ERC721, Ownable {
    uint256 private nextTokenId;

    constructor()
        ERC721("MyNFT", "MNFT")
        Ownable(msg.sender)
    {}

    function mint(address to) external onlyOwner {
        uint256 tokenId = nextTokenId;
        nextTokenId++;

        _safeMint(to, tokenId);
    }
}
```

### Explanation

-   `ERC721`: Imports the standard token implementation.
-   `Ownable`: Restricts minting to the contract owner.
-   `nextTokenId`: Tracks the next token ID.
-   Constructor: Sets the collection name and symbol and assigns
    ownership.
-   `mint`: Allocates an ID and safely mints the NFT.

This is a learning example, not a complete production system. It does
not implement payments, royalties, metadata management, supply limits,
or a marketplace.

### Foundry workflow

``` bash
forge init nft-project
cd nft-project

forge install OpenZeppelin/openzeppelin-contracts

forge build
forge test
```

Check the installed OpenZeppelin version and remappings before
compiling. Pin dependency versions for reproducible builds.

## 12. Security Considerations

NFT contracts can hold valuable assets and interact with untrusted
contracts. Security matters at both the smart-contract and application
layers.

### Access control

Restrict privileged functions such as minting, pausing, changing
metadata, and withdrawing funds. Use explicit roles or a suitable
access-control library.

### Reentrancy

External calls can allow another contract to call back before an
operation has completed.

-   Validate and update state carefully.
-   Follow checks-effects-interactions where appropriate.
-   Consider a reentrancy guard when the design requires it.
-   Test malicious receiver behavior.

### Safe minting and transfers

ERC-721 safe operations check whether a contract recipient implements
the expected receiver interface. Receiver callbacks are still external
calls and must be included in the threat model.

### Metadata control

If an administrator can change the base URI or metadata, the
administrator may be able to change what users see. Document update
permissions and consider immutable or constrained metadata designs.

### Approval abuse

Users may grant broad operator permissions. Interfaces should
communicate approval scope and provide a way to revoke approvals.

### Signature and replay risks

For off-chain signatures, bind signatures to the intended chain,
contract, action, signer, and nonce. Include deadlines where appropriate
and prevent replay.

### Randomness

Do not use predictable block values as secure randomness for valuable
NFT traits or allocation. Use an appropriate verifiable randomness
design when unpredictability matters.

### Denial of service and gas limits

Avoid operations that iterate over an unbounded number of tokens or
users. Large loops can exceed the block gas limit.

### Upgradeability

Upgradeable contracts introduce administrator and storage-layout risks.
Define who can upgrade, how upgrades are approved, and how users are
informed.

## 13. Testing an NFT Contract

Test expected behavior, access control, edge cases, and adversarial
interactions.

  -----------------------------------------------------------------------
  Test                                Expected result
  ----------------------------------- -----------------------------------
  Mint to a valid address             Ownership is assigned

  Query an existing token             Correct owner is returned

  Query a nonexistent token           Call reverts

  Transfer by owner                   Ownership changes

  Transfer by approved address        Transfer succeeds within approval
                                      scope

  Transfer by unauthorized address    Call reverts

  Approve an operator                 Operator approval is recorded

  Revoke operator approval            Operator can no longer transfer

  Safe mint to compatible receiver    Mint succeeds

  Safe mint to incompatible contract  Operation reverts

  Burn an existing token              Token no longer has an owner

  Call owner-only mint from another   Call reverts
  account                             
  -----------------------------------------------------------------------

### Foundry test fragment

``` solidity
function testMintAssignsOwnership() public {
    address recipient = address(0xBEEF);

    vm.prank(owner);
    nft.mint(recipient);

    assertEq(nft.ownerOf(0), recipient);
}
```

This fragment assumes a test contract with `owner`, `nft`, and setup
code already defined.

Additional techniques include fuzz testing, invariant testing, malicious
receiver tests, static analysis, and independent review.

## 14. Common Use Cases

-   **Digital collectibles:** Individually identifiable digital items.
-   **Gaming:** Items, characters, or assets that players can hold and
    transfer.
-   **Membership:** Credentials used to access a service or community.
-   **Tickets:** Unique event passes with rules for resale, entry, and
    refunds.
-   **Certificates:** References to credentials or attestations, with
    issuer verification and revocation rules.
-   **Real-world asset representation:** Tokens associated with physical
    assets. A token alone does not guarantee legal ownership or control
    of the physical asset; legal agreements and reliable off-chain
    processes are required.

## 15. Limitations and Design Considerations

-   **Key management:** Losing control of a wallet can mean losing
    practical control of its tokens.
-   **Metadata availability:** Off-chain content can become unavailable.
-   **Legal rights:** Token ownership and intellectual-property rights
    are different concepts.
-   **Privacy:** Public blockchain data is visible and may be linkable
    to real-world identities.
-   **Fees:** Minting and transferring can require transaction fees.
-   **User experience:** Wallets, approvals, and network selection can
    be confusing.
-   **Compatibility:** Marketplaces may support different standards and
    optional extensions.
-   **Regulation and tax:** Requirements depend on jurisdiction and use
    case.

Start with the asset and user requirements, then choose the token
standard and storage architecture.

## 16. Glossary

  -----------------------------------------------------------------------
  Term                                Meaning
  ----------------------------------- -----------------------------------
  NFT                                 Non-Fungible Token

  ERC                                 Ethereum Request for Comment; a
                                      proposal or standard in the
                                      Ethereum ecosystem

  ERC-721                             Standard interface for non-fungible
                                      tokens

  ERC-1155                            Multi-token standard supporting
                                      multiple token types

  Token ID                            Identifier for a token within a
                                      contract

  Mint                                Create a token

  Burn                                Destroy or remove a token

  Metadata                            Data describing a token

  URI                                 Uniform Resource Identifier; a
                                      reference to a resource

  IPFS                                InterPlanetary File System, a
                                      content-addressed storage and
                                      distribution system

  CID                                 Content Identifier used by IPFS

  Owner                               Address recorded by the contract as
                                      owning a token

  Approval                            Permission for another address to
                                      transfer a token

  Operator                            Address approved to manage an
                                      owner's tokens in a contract

  Smart contract                      Program deployed and executed on a
                                      blockchain

  Gas                                 Resource cost for executing
                                      blockchain operations
  -----------------------------------------------------------------------

## 17. Further Reading

-   [EIP-721: Non-Fungible Token
    Standard](https://eips.ethereum.org/EIPS/eip-721)
-   [EIP-1155: Multi Token
    Standard](https://eips.ethereum.org/EIPS/eip-1155)
-   [OpenZeppelin Contracts
    Documentation](https://docs.openzeppelin.com/contracts/)
-   [OpenZeppelin ERC-721
    API](https://docs.openzeppelin.com/contracts/5.x/api/token/erc721)
-   [Ethereum Developer
    Docum
entation](https://ethereum.org/developers/docs/)
-   [IPFS Documentation](https://docs.ipfs.tech/)

## Conclusion

NFTs are blockchain-based tokens representing individually identifiable
assets or records. ERC-721 is commonly used when every token is
distinct, while ERC-1155 is useful when one contract manages multiple
token types and batch operations.

A reliable NFT application requires more than deploying a token
contract. Developers must design ownership rules, metadata storage,
access control, transfer behavior, security, testing, and user
experience as one complete system.


# Simple Decentralized Raffle

A simple Ethereum-based raffle application built using Solidity and Foundry.

## Features

- Users enter the raffle by paying ETH.
- Entry fee is fixed during deployment.
- Minimum two participants are required.
- Only the owner can select the winner.
- Winner receives the complete ETH prize pool.
- Participants are cleared after each round.

## Tech Stack

- Solidity 0.8.24
- Foundry
- Ethereum
- Anvil



Build the project:

```bash
forge build
```

## Testing

Run all test cases:

```bash
forge test -vvv
```

Generate gas report:

```bash
forge test --gas-report
```

## Raffle Workflow

1. Deploy the contract.
2. Users call `enter()` with the required ETH.
3. The ETH accumulates in the contract.
4. Owner calls `pickWinner()`.
5. A participant is selected.
6. The winner receives the prize pool.
7. The player array is cleared for the next round.

## Important Functions

| Function | Description |
|---|---|
| enter() | Enter the raffle |
| pickWinner() | Select and pay winner |
| getPlayers() | Return participants |
| getPlayersCount() | Return participant count |

# Smart Contract Security: A Practical Handbook

> **Audience:** Solidity developers, Foundry users, smart-contract
> auditors, and Web3 security researchers.\
> **Scope:** EVM-compatible smart contracts, with Solidity as the
> primary language.\
> **Last reviewed:** December 2026\
> **Purpose:** A practical reference for designing, implementing,
> testing, reviewing, and auditing secure smart contracts.

------------------------------------------------------------------------

## Table of contents

1.  [Security foundations](#1-security-foundations)
2.  [Threat modeling](#2-threat-modeling)
3.  [Secure Solidity development](#3-secure-solidity-development)
4.  [Common vulnerability classes](#4-common-vulnerability-classes)
5.  [DeFi-specific attack surfaces](#5-defi-specific-attack-surfaces)
6.  [Access control and governance](#6-access-control-and-governance)
7.  [Oracle security](#7-oracle-security)
8.  [Token and signature security](#8-token-and-signature-security)
9.  [Testing strategy](#9-testing-strategy)
10. [Foundry security testing](#10-foundry-security-testing)
11. [Static analysis and automated
    tools](#11-static-analysis-and-automated-tools)
12. [Manual audit methodology](#12-manual-audit-methodology)
13. [Deployment and operational
    security](#13-deployment-and-operational-security)
14. [Incident response](#14-incident-response)
15. [Audit reporting and severity](#15-audit-reporting-and-severity)
16. [Security checklists](#16-security-checklists)
17. [Learning path and practice
    exercises](#17-learning-path-and-practice-exercises)
18. [Glossary](#18-glossary)
19. [References](#19-references)

------------------------------------------------------------------------

# 1. Security foundations

## 1.1 What is smart contract security?

Smart contract security is the discipline of ensuring that blockchain
programs behave only as intended, even when users, counterparties,
external contracts, validators, or market conditions behave
adversarially.

A deployed contract is difficult or impossible to modify unless
upgradeability or another control mechanism was deliberately built in. A
bug can therefore cause irreversible loss, unauthorized state changes,
locked funds, incorrect accounting, or protocol failure.

Security is not simply the absence of compiler errors. A contract can
compile, pass ordinary unit tests, and still contain a critical economic
or authorization flaw.

## 1.2 Security goals

A useful security review evaluates at least these properties:

  -----------------------------------------------------------------------
  Property                Meaning                 Example question
  ----------------------- ----------------------- -----------------------
  Authorization           Only permitted actors   Can an arbitrary user
                          can perform privileged  change the owner?
                          actions                 

  Integrity               State changes preserve  Can a user withdraw
                          protocol rules          more than their
                                                  balance?

  Confidentiality         Private information is  Is sensitive data
                          not exposed             incorrectly placed
                                                  on-chain?

  Availability            Intended functions      Can an attacker
                          remain usable           permanently block
                                                  withdrawals?

  Accounting correctness  Assets and liabilities  Do recorded liabilities
                          remain consistent       exceed assets?

  Atomicity               A transaction either    Can partial execution
                          completes or reverts as leave invalid state?
                          intended                

  Liveness                The system can make     Can one account block a
                          progress                global operation?

  Economic safety         Incentives and market   Can an attacker
                          assumptions resist      profitably manipulate a
                          manipulation            price?
  -----------------------------------------------------------------------

On a public blockchain, confidentiality is limited: transaction inputs,
storage, logs, and execution traces may be observable. Do not treat an
ordinary Solidity variable as secret.

## 1.3 The adversarial mindset

Assume an attacker can:

-   Call every public and external function in any order.
-   Create many addresses and contracts.
-   Submit transactions with carefully chosen values and calldata.
-   Call a function repeatedly or in the same block.
-   Become a token, NFT, callback, or receiver contract.
-   Re-enter a contract during an external call.
-   Front-run, back-run, or sandwich transactions where transaction
    ordering permits.
-   Exploit low-liquidity markets and manipulate weak oracles.
-   Use flash loans to temporarily obtain large amounts of capital.
-   Exploit assumptions about timestamps, block ordering, gas, or
    external dependencies.
-   Observe public state and pending transactions.
-   Trigger edge cases that normal users never try.

Do not assume the attacker is limited by the user interface. The
contract is the security boundary.

## 1.4 The EVM execution model

A transaction executes against EVM state. If execution reverts, state
changes made by that transaction are rolled back, although gas is still
consumed. External calls execute other code and may transfer control to
code chosen by the callee.

Important concepts:

-   **Storage:** Persistent contract state.
-   **Memory:** Temporary, transaction-execution memory.
-   **Calldata:** Read-only function input data.
-   **Call stack:** Nested execution context.
-   **`msg.sender`:** Immediate caller of the current call.
-   **`tx.origin`:** Original externally owned account that initiated
    the transaction.
-   **`msg.value`:** Native currency sent with the call.
-   **`delegatecall`:** Executes another contract's code using the
    caller's storage and address context.
-   **Revert:** Aborts the current call frame and propagates failure
    unless handled.
-   **Logs/events:** Observable receipts; not readable by contracts as
    ordinary storage.

### `call`, `delegatecall`, and `staticcall`

  -----------------------------------------------------------------------
  Operation         Code executed     Storage context   Typical use
  ----------------- ----------------- ----------------- -----------------
  `call`            Target contract   Target contract   External
                                                        interaction

  `delegatecall`    Target's code     Calling contract  Libraries and
                                                        proxies

  `staticcall`      Target contract   Target contract,  Read-only
                                      read-only         external query
  -----------------------------------------------------------------------

`delegatecall` is especially sensitive. A storage-layout mismatch or
untrusted implementation can corrupt the caller's state or take control
of its assets.

## 1.5 The core invariant principle

An invariant is a property that must remain true after every valid state
transition.

Examples:

``` solidity
// Total user liabilities must never exceed assets held.
totalLiabilities <= address(this).balance;

// A user cannot withdraw more than their recorded credit.
withdrawalAmount <= credit[msg.sender];

// A completed payment cannot be completed again.
payment[paymentId].status != Status.Completed;
```

The exact invariant depends on the protocol. Write invariants before
writing tests. A test suite that checks only expected examples can miss
entire classes of invalid state transitions.

------------------------------------------------------------------------

# 2. Threat modeling

Threat modeling identifies what must be protected, who may attack it,
how an attack could work, and which controls reduce the risk.

## 2.1 Identify assets

Examples:

-   Native currency and ERC-20 balances.
-   NFTs and other tokenized assets.
-   User deposits and withdrawal claims.
-   Ownership and administrative privileges.
-   Governance voting power.
-   Oracle values and accounting records.
-   Upgrade permissions and implementation addresses.
-   User identity, authorization, or private metadata.
-   Protocol solvency and the ability to exit.

## 2.2 Identify trust boundaries

Mark every point where control or data crosses a boundary:

-   User to contract.
-   Contract to token.
-   Contract to arbitrary recipient.
-   Contract to oracle.
-   Contract to bridge or messaging system.
-   Proxy to implementation.
-   Protocol to administrator or multisig.
-   On-chain contract to off-chain service.
-   One protocol module to another.

Every external call is a potential control-transfer point. Every
external data source is a potential trust assumption.

## 2.3 Identify actors

  Actor                    Possible capabilities
  ------------------------ ----------------------------------------------
  Ordinary user            Calls public functions and supplies inputs
  Malicious user           Crafts adversarial sequences and values
  Contract attacker        Uses callbacks and reentrancy
  Token issuer             Can change token behavior or pause/blacklist
  Oracle operator          Supplies or influences reported prices
  Administrator            Changes parameters or permissions
  Governance participant   Votes or proposes changes
  Relayer / keeper         Submits transactions on behalf of users
  Bridge / validator set   Verifies cross-chain messages
  Searcher / MEV actor     Competes for transaction ordering

## 2.4 Write attack scenarios

Use a consistent structure:

1.  **Asset:** What can be lost or corrupted?
2.  **Precondition:** What must be true before the attack?
3.  **Entry point:** Which function or external interaction is involved?
4.  **Attacker action:** What sequence does the attacker execute?
5.  **Broken invariant:** Which rule becomes false?
6.  **Impact:** What can the attacker gain or prevent?
7.  **Mitigation:** What control prevents or limits it?
8.  **Test:** What test demonstrates the mitigation?

Example: withdrawal reentrancy

-   Asset: Contract-held ETH.
-   Precondition: A user has a recorded balance.
-   Entry point: `withdraw`.
-   Attacker action: Calls `withdraw`; its receiver callback calls
    `withdraw` again before the balance is updated.
-   Broken invariant: Total withdrawals exceed the user's credit.
-   Impact: Unauthorized drain.
-   Mitigation: Checks-Effects-Interactions, reentrancy guard, and
    correct accounting.
-   Test: Use a malicious receiver contract that attempts recursive
    withdrawal.

## 2.5 Risk prioritization

Prioritize by realistic impact and exploitability, not by how
complicated the code looks.

High-priority review areas usually include:

-   Unauthorized asset transfers.
-   Incorrect balance or share accounting.
-   Reentrancy around state-changing external calls.
-   Broken signature verification.
-   Upgrade and initialization vulnerabilities.
-   Oracle manipulation.
-   Liquidation and pricing errors.
-   Bridge message verification and replay.
-   Incorrect access control.
-   Denial of service affecting withdrawals or critical operations.

------------------------------------------------------------------------
# 3. Secure Solidity development

## 3.1 Use explicit compiler versions

Pin a tested compiler version in the project configuration. Avoid
floating compiler ranges in production projects unless the build process
intentionally supports and tests them.

Review compiler release notes when upgrading. A compiler upgrade can
change generated bytecode or expose previously unnoticed warnings.

Example:

``` solidity
// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
```

The version above is illustrative; select a currently supported version
appropriate to the project and test it.

## 3.2 Understand checked arithmetic

Solidity 0.8 and later revert on ordinary integer overflow and underflow
by default.

``` solidity
uint256 x = type(uint256).max;
// x + 1 reverts in Solidity 0.8+
```

`unchecked` disables these checks inside its block. Use it only when the
bounds are proven.

``` solidity
function decrement(uint256 value) internal pure returns (uint256) {
    require(value > 0, "ZERO");
    unchecked {
        return value - 1;
    }
}
```

Do not use `unchecked` merely to save gas. First establish a
mathematical bound and test it.

## 3.3 Validate inputs

Validate:

-   Zero addresses.
-   Zero amounts where they are invalid.
-   Values above protocol limits.
-   Invalid enum values or state transitions.
-   Array lengths and matching array relationships.
-   Deadlines and expiry.
-   Slippage limits.
-   Decimal assumptions.
-   Duplicate IDs.
-   Unsupported tokens or chains.

Prefer custom errors for gas-efficient, readable failures:

``` solidity
error ZeroAddress();
error InvalidAmount(uint256 amount);

function setRecipient(address recipient) external {
    if (recipient == address(0)) revert ZeroAddress();
    // ...
}
```

Input validation is not a substitute for correct authorization or
accounting.

## 3.4 Checks-Effects-Interactions (CEI)

Perform validation first, update internal state second, and make
external calls last.

Unsafe pattern:

``` solidity
function withdraw(uint256 amount) external {
    require(credit[msg.sender] >= amount, "INSUFFICIENT");
    (bool ok,) = msg.sender.call{value: amount}("");
    require(ok, "TRANSFER_FAILED");
    credit[msg.sender] -= amount;
}
```

Safer ordering:

``` solidity
function withdraw(uint256 amount) external {
    uint256 userCredit = credit[msg.sender];
    require(amount > 0 && userCredit >= amount, "INVALID_AMOUNT");

    credit[msg.sender] = userCredit - amount;

    (bool ok,) = msg.sender.call{value: amount}("");
    require(ok, "TRANSFER_FAILED");
}
```

If the external call fails, the revert rolls back the state update. CEI
reduces reentrancy risk but does not automatically protect complex
cross-function or read-only reentrancy scenarios. Analyze the full call
graph.

## 3.5 Avoid `tx.origin` for authorization

Do not use `tx.origin` to establish ownership or permission. A malicious
intermediary contract can trick a user into initiating a transaction
that reaches the vulnerable contract.

Use `msg.sender`, explicit signatures, or a carefully designed
account-abstraction authorization flow.

## 3.6 Avoid unsafe low-level calls

Low-level calls return a success flag and return data. Check the success
flag and handle return data deliberately.

``` solidity
(bool success, bytes memory returndata) = target.call(data);
if (!success) {
    // Bubble up the revert reason where appropriate.
    assembly {
        revert(add(returndata, 32), mload(returndata))
    }
}
```

Do not call arbitrary targets with arbitrary calldata unless that
behavior is intentional and constrained.

## 3.7 Handle ETH transfers carefully

`transfer` and `send` impose a fixed gas stipend and can fail for
legitimate contract recipients. A common pattern is `call`, combined
with CEI and appropriate reentrancy protection.

``` solidity
(bool success,) = recipient.call{value: amount}("");
require(success, "ETH_TRANSFER_FAILED");
```

A successful low-level call does not prove the recipient behaved
honestly. It only indicates that the call did not revert.

## 3.8 Avoid unbounded loops

A loop over a growing array can eventually exceed the block gas limit
and make a function unusable.

Risky:

``` solidity
function distribute() external {
    for (uint256 i; i < users.length; ++i) {
        // transfer to every user
    }
}
```

Safer design options:

-   Let each user claim individually.
-   Process a bounded batch.
-   Use Merkle proofs for large distributions.
-   Maintain a cursor for resumable processing.
-   Avoid requiring a global loop for withdrawals or emergency exits.

## 3.9 Storage and data layout

Understand storage slots, packing, inheritance layout, and mapping
derivation.

Security considerations:

-   Do not assume changing variable order is harmless.
-   Do not reorder or change types of proxy storage variables without a
    validated migration.
-   Reserve storage gaps only according to the chosen upgrade pattern.
-   Use namespaced storage where supported by the architecture.
-   Review assembly that reads or writes storage slots.
-   Treat user-controlled storage indices and slot calculations as
    security-sensitive.

## 3.10 Events and state

Events support off-chain indexing; they are not a replacement for
contract state. Emit events after successful state changes and include
enough indexed identifiers for monitoring.

Do not assume an event proves that an off-chain process completed. An
event only proves that the emitting execution reached that log operation
in a successful transaction.

------------------------------------------------------------------------
# 4. Common vulnerability classes

## 4.1 Reentrancy

**Definition:** An external call transfers control to another contract,
which calls back into the original contract before the original
operation has completed.

### Vulnerable example

``` solidity
mapping(address => uint256) public balances;

function withdraw() external {
    uint256 amount = balances[msg.sender];
    require(amount > 0, "NO_BALANCE");

    (bool ok,) = msg.sender.call{value: amount}("");
    require(ok, "SEND_FAILED");

    balances[msg.sender] = 0;
}
```

A malicious receiver can call `withdraw` again during its receive
callback while the balance is still nonzero.

### Defenses

-   Follow Checks-Effects-Interactions.
-   Use a reentrancy guard where appropriate.
-   Minimize external calls.
-   Review cross-function reentrancy, not only recursion into the same
    function.
-   Avoid exposing inconsistent intermediate state to external
    contracts.
-   Consider read-only reentrancy where another protocol reads
    manipulated intermediate values.

### Foundry test idea

Create an attacker contract whose `receive()` function calls
`withdraw()` again. Assert that the total amount received never exceeds
the attacker's entitlement and that the contract's accounting remains
valid.

## 4.2 Access-control failure

Examples:

-   Missing `onlyOwner` or role modifier.
-   Incorrect role-admin configuration.
-   Public initialization function.
-   Unprotected upgrade function.
-   Privileged function callable through an unintended path.
-   Ownership transfer to zero address.
-   Incorrect assumption that an address is trusted.

Defense: define roles and authority boundaries explicitly; test both
authorized and unauthorized callers.

## 4.3 Integer and precision errors

Solidity 0.8 checks overflow, but it does not prevent:

-   Incorrect rounding.
-   Truncation during division.
-   Decimal mismatches.
-   Loss of precision from operation order.
-   Incorrect signed/unsigned conversion.
-   Overflow inside `unchecked`.
-   Incorrect scaling in financial formulas.

For fixed-point calculations, document units and scaling factors. Test
minimum, maximum, and boundary values.

Example:

``` solidity
uint256 fee = amount * feeBps / 10_000;
```

This calculation floors the result. If the protocol needs different
rounding behavior, implement it deliberately. Also ensure
`amount * feeBps` cannot overflow under the accepted bounds.



