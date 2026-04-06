# Simple Auction UUPS

An upgradeable English auction contract using OpenZeppelin UUPS proxy pattern.

## Overview

A secure auction system where users can bid on items. The contract uses UUPS (Universal Upgradeable Proxy Standard) for upgradeability.

## Architecture

```
SimpleAuctionV1 (Implementation)
    │
    ├── initialize(owner, startingPrice, duration) 
    ├── bid() - Place bids
    ├── withdrawRefund() - Claim refunded bids
    └── endAuction() - End auction and transfer funds
        │
        ▼
SimpleAuctionV2 (Upgrade)
    ├── version()
    ├── initializeV2(extensionPeriod)
    └── deposit()
```

## Key Design Decisions

- **No constructor parameters** - Use `initialize()` via proxy instead
- **`_disableInitializers()`** - Prevents direct initialization of implementation contract
- **`onlyAuctionOwner` modifier** - Custom modifier (not Ownable) for auction-specific ownership

## Build & Test

```bash
# Build
forge build

# Test
forge test
```

## Usage

```solidity
// Deploy proxy
address proxy = Upgrades.deployUUPSProxy(
    "auctionV1.sol:SimpleAuctionV1",
    abi.encodeCall(SimpleAuctionV1.initialize, (owner, 1 ether, 1 days))
);

// Upgrade to V2
Upgrades.upgradeProxy(proxy, "auctionV2.sol:SimpleAuctionV2", "");
```

## Files

- `src/auctionV1.sol` - Initial auction contract
- `src/auctionV2.sol` - Upgraded version with additional features
- `test/auctionV1.t.sol` - V1 tests
- `test/auctionv2.t.sol` - Upgrade tests
