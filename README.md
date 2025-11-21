# TidalTrade

A comprehensive smart contract protocol for tokenizing and managing marine economy assets on the Stacks blockchain. TidalTrade enables on-chain tracking of fisheries, shipping logistics, and blue sector innovation projects through asset tokenization and performance metrics.

## Overview

TidalTrade creates a synthetic protocol for the marine economy, allowing stakeholders to tokenize real-world marine assets and track their performance through transparent, immutable on-chain data. The protocol supports three primary asset categories:

- **Fishery Operations**: Tokenize fishing operations with sustainability metrics
- **Shipping Logistics**: Track maritime shipping routes and efficiency
- **Blue Economy Innovation**: Fund and monitor ocean technology projects

## Features

### Asset Tokenization
- Register marine economy assets as tokenized on-chain entities
- Fractional ownership through transferable asset tokens
- Initial supply distribution to asset creators
- Asset valuation tracking and updates

### Multi-Asset Support
- **Fisheries**: Track catch volume, sustainability scores, and vessel counts
- **Shipping**: Monitor cargo capacity, route networks, and efficiency metrics
- **Innovation Projects**: Manage funding goals, raised capital, and impact scores

### Access Control
- Owner-based asset management
- Delegated manager authorization system
- Granular permissions for metric updates

### Protocol Tokens
- Native Tidal fungible token for ecosystem transactions
- Separate tokenized shares for each registered asset
- Balance tracking and transfer functionality

### Performance Metrics
- Real-time tracking of asset-specific KPIs
- Block-height timestamped updates
- Transparent performance history

### Asset Lifecycle Management
- Asset activation and deactivation controls
- Metadata URI storage for off-chain data linkage
- Total asset registry and supply tracking

## Technical Specifications

### Blockchain
- **Platform**: Stacks Blockchain
- **Language**: Clarity (v3)
- **Epoch**: Latest
- **Token Standard**: Fungible Token (SIP-010 compatible)

### Contract Architecture

#### Data Structures

**Marine Assets Registry**
```clarity
{
  asset-id: uint,
  owner: principal,
  asset-type: uint (1=Fishery, 2=Shipping, 3=Innovation),
  name: string-ascii 64,
  valuation: uint,
  is-active: bool,
  created-at: uint,
  metadata-uri: string-ascii 256
}
```

**Fishery Metrics**
```clarity
{
  catch-volume: uint,
  sustainability-score: uint,
  vessel-count: uint,
  last-updated: uint
}
```

**Shipping Metrics**
```clarity
{
  cargo-capacity: uint,
  routes-count: uint,
  efficiency-score: uint,
  last-updated: uint
}
```

**Innovation Metrics**
```clarity
{
  funding-goal: uint,
  funding-raised: uint,
  milestone-count: uint,
  impact-score: uint,
  last-updated: uint
}
```

#### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-authorized | Caller lacks required authorization |
| u102 | err-asset-not-found | Asset ID does not exist |
| u103 | err-invalid-amount | Invalid numerical value provided |
| u104 | err-already-exists | Resource already initialized |
| u105 | err-insufficient-balance | Insufficient token balance |
| u106 | err-asset-not-active | Asset is deactivated |

#### Constants

- **Protocol Fee**: 2.5% (250 basis points)
- **Asset Types**: FISHERY (1), SHIPPING (2), INNOVATION (3)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0.0 or higher
- Node.js v18 or higher
- npm or yarn package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd TidalTrade
```

2. Navigate to the contract directory:
```bash
cd TidalTrade_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests:
```bash
npm test
```

## Usage Examples

### Registering a Fishery Asset

```clarity
(contract-call? .TidalTrade register-marine-asset
  u1  ;; ASSET-TYPE-FISHERY
  "Pacific Sustainable Fishery"
  u1000000  ;; valuation in micro-units
  "ipfs://QmX...metadata"
  u100000  ;; initial supply
)
;; Returns: (ok u1)  ;; asset-id
```

### Updating Fishery Metrics

```clarity
(contract-call? .TidalTrade update-fishery-metrics
  u1  ;; asset-id
  u5000  ;; catch-volume
  u85  ;; sustainability-score (0-100)
  u12  ;; vessel-count
)
;; Returns: (ok true)
```

### Transferring Asset Tokens

```clarity
(contract-call? .TidalTrade transfer-asset-tokens
  u1  ;; asset-id
  u1000  ;; amount
  'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC  ;; recipient
)
;; Returns: (ok true)
```

### Registering a Shipping Asset

```clarity
(contract-call? .TidalTrade register-marine-asset
  u2  ;; ASSET-TYPE-SHIPPING
  "Trans-Pacific Cargo Network"
  u5000000  ;; valuation
  "ipfs://QmY...shipping-data"
  u50000  ;; initial supply
)
```

### Setting Innovation Funding Goal

```clarity
(contract-call? .TidalTrade set-innovation-funding-goal
  u3  ;; asset-id
  u100000  ;; funding-goal
)
;; Returns: (ok true)
```

### Authorizing Additional Managers

```clarity
(contract-call? .TidalTrade authorize-manager
  u1  ;; asset-id
  'ST2REHHS5J3CERCRBEPMGH7921Q6PYKAADT7JP2VB  ;; manager-address
)
;; Returns: (ok true)
```

## Contract Functions Documentation

### Public Functions

#### Asset Management

**register-marine-asset**
```clarity
(register-marine-asset (asset-type uint) (name (string-ascii 64))
  (valuation uint) (metadata-uri (string-ascii 256)) (initial-supply uint))
```
Registers a new marine economy asset and creates its tokenized representation.

**update-asset-valuation**
```clarity
(update-asset-valuation (asset-id uint) (new-valuation uint))
```
Updates the valuation of an existing asset (owner or manager only).

**deactivate-asset** / **reactivate-asset**
```clarity
(deactivate-asset (asset-id uint))
(reactivate-asset (asset-id uint))
```
Controls asset active status (owner only).

#### Token Operations

**mint-tidal-tokens**
```clarity
(mint-tidal-tokens (amount uint) (recipient principal))
```
Mints Tidal protocol tokens (contract owner only).

**transfer-asset-tokens**
```clarity
(transfer-asset-tokens (asset-id uint) (amount uint) (recipient principal))
```
Transfers tokenized asset shares between holders.

#### Metrics Updates

**update-fishery-metrics**
```clarity
(update-fishery-metrics (asset-id uint) (catch-volume uint)
  (sustainability-score uint) (vessel-count uint))
```
Updates performance metrics for fishery assets.

**update-shipping-metrics**
```clarity
(update-shipping-metrics (asset-id uint) (cargo-capacity uint)
  (routes-count uint) (efficiency-score uint))
```
Updates performance metrics for shipping assets.

**update-innovation-metrics**
```clarity
(update-innovation-metrics (asset-id uint) (funding-raised uint)
  (milestone-count uint) (impact-score uint))
```
Updates progress metrics for innovation projects.

**set-innovation-funding-goal**
```clarity
(set-innovation-funding-goal (asset-id uint) (funding-goal uint))
```
Initializes funding goal for innovation projects (one-time only).

#### Access Control

**authorize-manager** / **revoke-manager**
```clarity
(authorize-manager (asset-id uint) (manager principal))
(revoke-manager (asset-id uint) (manager principal))
```
Manages authorized managers for asset operations.

### Read-Only Functions

**get-asset-details**
```clarity
(get-asset-details (asset-id uint))
```
Returns complete asset information.

**get-fishery-metrics** / **get-shipping-metrics** / **get-innovation-metrics**
```clarity
(get-fishery-metrics (asset-id uint))
(get-shipping-metrics (asset-id uint))
(get-innovation-metrics (asset-id uint))
```
Retrieves asset-specific performance metrics.

**get-asset-balance**
```clarity
(get-asset-balance (asset-id uint) (holder principal))
```
Returns token balance for a specific asset holder.

**get-asset-supply**
```clarity
(get-asset-supply (asset-id uint))
```
Returns total supply of asset tokens.

**is-authorized-manager**
```clarity
(is-authorized-manager (asset-id uint) (manager principal))
```
Checks if an address is an authorized manager.

**get-total-assets**
```clarity
(get-total-assets)
```
Returns total number of registered assets.

**get-tidal-balance**
```clarity
(get-tidal-balance (account principal))
```
Returns Tidal token balance for an account.

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Test contract interactions in the REPL.

### Testnet Deployment

1. Configure network settings in `settings/Testnet.toml`.

2. Deploy to testnet:
```bash
clarinet integrate --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Review and configure `settings/Mainnet.toml`.

2. Ensure thorough testing on testnet.

3. Deploy to mainnet:
```bash
clarinet integrate --mainnet
```

4. Verify contract deployment on [Stacks Explorer](https://explorer.stacks.co/).

### Post-Deployment Steps

1. Mint initial Tidal tokens:
```clarity
(contract-call? .TidalTrade mint-tidal-tokens u1000000 tx-sender)
```

2. Register initial marine assets.

3. Authorize trusted managers for asset operations.

4. Set up off-chain metadata storage (IPFS recommended).

## Testing

### Run Unit Tests
```bash
npm test
```

### Run Tests with Coverage
```bash
npm run test:report
```

### Watch Mode
```bash
npm run test:watch
```

### Manual Testing in Console
```bash
clarinet console
```

Example test sequence:
```clarity
;; Register a fishery
(contract-call? .TidalTrade register-marine-asset u1 "Test Fishery" u1000 "ipfs://test" u100)

;; Update metrics
(contract-call? .TidalTrade update-fishery-metrics u1 u500 u90 u5)

;; Check balance
(contract-call? .TidalTrade get-asset-balance u1 tx-sender)
```

## Security Notes

### Access Control
- Contract owner has exclusive rights to mint Tidal tokens
- Asset owners can authorize/revoke managers independently
- Only authorized managers can update asset metrics
- Asset transfers require sufficient balance and active status

### Best Practices
- Validate all input parameters before calling functions
- Use metadata URIs to store detailed asset information off-chain
- Implement proper key management for asset owner accounts
- Monitor asset valuations and metrics for accuracy
- Regular audits of manager authorizations

### Known Limitations
- Asset IDs are sequential and predictable
- No built-in price discovery mechanism
- Metadata URIs are immutable after asset creation
- No native support for asset fractionalization beyond initial supply
- Protocol fee is defined but not actively collected in current version

### Recommendations
- Store sensitive asset documentation in decentralized storage (IPFS)
- Implement off-chain verification for metric updates
- Use multi-signature wallets for high-value asset ownership
- Establish governance processes for manager authorization
- Monitor blockchain for unauthorized transfer attempts

### Audit Status
This contract has not undergone a formal security audit. Users should exercise caution and conduct their own security review before deploying to mainnet with significant value.

## License

[Specify your license here]

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with detailed description

## Support

For questions and support:
- Open an issue on GitHub
- Review the Clarity documentation: https://docs.stacks.co/clarity
- Join the Stacks Discord community

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Developed with Clarinet development toolkit from Hiro Systems.
