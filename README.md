# Workshop Methods

A Clarity smart contract for registering, managing, and licensing educational workshop and training methodologies on the Stacks blockchain. This contract enables creators to establish intellectual property ownership of their educational content and monetize their methodologies through a decentralized licensing system.

## Description

Workshop Methods is an IP registry smart contract that provides a trustless system for educational content creators to register their workshop methodologies, maintain ownership records, and license their intellectual property to other educators and trainers. The contract handles the complete lifecycle of educational IP management, from registration through licensing and ownership transfers.

## Features

- **Methodology Registration**: Register educational workshop methodologies with comprehensive metadata including title, description, and license type
- **Ownership Management**: Track and transfer ownership of registered methodologies with full transparency
- **Licensing System**: Set up paid licensing for methodologies with customizable pricing
- **License Tracking**: Monitor all license holders and purchase history for each methodology
- **Status Control**: Activate or deactivate methodologies as needed
- **Marketplace Functions**: List methodologies for sale or remove them from the marketplace
- **Ownership Verification**: Query functions to verify ownership and licensing status
- **Immutable Registry**: All registrations and transactions are permanently recorded on the blockchain

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Name**: workshop-methods
- **Version**: 1.0.0

### Data Structures

The contract maintains four primary data maps:

1. **methodologies**: Core registry storing methodology information
2. **owner-methodologies**: Ownership tracking for efficient queries
3. **methodology-licenses**: Licensing configuration and sales tracking
4. **license-holders**: Records of all license purchases and holders

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime packaged as a CLI
- [Stacks Wallet](https://www.hiro.so/wallet) - For deployment and interaction

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd workshop-methods
```

2. Navigate to the contract directory:
```bash
cd workshop-methods_contract
```

3. Check the contract:
```bash
clarinet check
```

4. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Registering a Methodology

```clarity
(contract-call? .workshop-methods register-methodology
    "Design Thinking Workshop"
    "A comprehensive 3-day design thinking methodology for product teams including ideation, prototyping, and user testing phases"
    "commercial")
```

### Updating Methodology Details

```clarity
(contract-call? .workshop-methods update-methodology
    u1
    "Advanced Design Thinking Workshop"
    "Updated methodology with additional stakeholder mapping and journey mapping modules"
    "commercial")
```

### Setting a Methodology for Sale

```clarity
(contract-call? .workshop-methods set-license-for-sale
    u1
    u1000000) ;; Price in microSTX (1 STX = 1,000,000 microSTX)
```

### Purchasing a License

```clarity
(contract-call? .workshop-methods purchase-license u1)
```

### Transferring Ownership

```clarity
(contract-call? .workshop-methods transfer-methodology
    u1
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Querying Methodology Information

```clarity
(contract-call? .workshop-methods get-methodology u1)
```

### Checking License Status

```clarity
(contract-call? .workshop-methods has-license
    u1
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Contract Functions Documentation

### Public Functions

#### register-methodology
Registers a new workshop methodology in the registry.

**Parameters:**
- `title` (string-ascii 100): Methodology title
- `description` (string-utf8 500): Detailed description
- `license-type` (string-ascii 50): Type of license (e.g., "commercial", "educational", "open-source")

**Returns:** `(ok uint)` with the new methodology ID or error code

**Errors:**
- `u104`: Invalid input (empty title or description)

#### transfer-methodology
Transfers ownership of a methodology to a new owner.

**Parameters:**
- `methodology-id` (uint): ID of the methodology to transfer
- `new-owner` (principal): Address of the new owner

**Returns:** `(ok true)` on success or error code

**Errors:**
- `u101`: Methodology not found
- `u103`: Caller is not the owner

#### update-methodology
Updates the details of an existing methodology.

**Parameters:**
- `methodology-id` (uint): ID of the methodology to update
- `title` (string-ascii 100): New title
- `description` (string-utf8 500): New description
- `license-type` (string-ascii 50): New license type

**Returns:** `(ok true)` on success or error code

**Errors:**
- `u101`: Methodology not found
- `u103`: Caller is not the owner
- `u104`: Invalid input

#### set-methodology-status
Activates or deactivates a methodology.

**Parameters:**
- `methodology-id` (uint): ID of the methodology
- `is-active` (bool): Active status (true/false)

**Returns:** `(ok true)` on success or error code

**Errors:**
- `u101`: Methodology not found
- `u103`: Caller is not the owner

#### set-license-for-sale
Lists a methodology for licensing with a specified price.

**Parameters:**
- `methodology-id` (uint): ID of the methodology
- `price` (uint): License price in microSTX

**Returns:** `(ok true)` on success or error code

**Errors:**
- `u101`: Methodology not found
- `u103`: Caller is not the owner

#### remove-license-from-sale
Removes a methodology from the licensing marketplace.

**Parameters:**
- `methodology-id` (uint): ID of the methodology

**Returns:** `(ok true)` on success or error code

**Errors:**
- `u101`: Methodology not found
- `u103`: Caller is not the owner

#### purchase-license
Purchases a license for a methodology.

**Parameters:**
- `methodology-id` (uint): ID of the methodology to license

**Returns:** `(ok true)` on success or error code

**Errors:**
- `u101`: Methodology not found
- `u104`: Invalid input (price is 0)
- `u105`: Methodology is not for sale
- STX transfer errors if insufficient balance

### Read-Only Functions

#### get-methodology
Retrieves complete information about a methodology.

**Parameters:**
- `methodology-id` (uint): ID of the methodology

**Returns:** `(optional {...})` with methodology data or none

#### get-license-info
Retrieves licensing information for a methodology.

**Parameters:**
- `methodology-id` (uint): ID of the methodology

**Returns:** `(optional {...})` with license data or none

#### is-methodology-owner
Checks if an address owns a specific methodology.

**Parameters:**
- `methodology-id` (uint): ID of the methodology
- `address` (principal): Address to check

**Returns:** `bool` (true if owner, false otherwise)

#### has-license
Checks if an address has a license for a methodology.

**Parameters:**
- `methodology-id` (uint): ID of the methodology
- `address` (principal): Address to check

**Returns:** `bool` (true if licensed, false otherwise)

#### get-license-holder-info
Retrieves license information for a specific licensee.

**Parameters:**
- `methodology-id` (uint): ID of the methodology
- `licensee` (principal): Address of the licensee

**Returns:** `(optional {...})` with license holder data or none

#### get-total-methodologies
Returns the total number of registered methodologies.

**Returns:** `(ok uint)` with the count

#### check-owner-methodology
Verifies if an owner has registered a specific methodology.

**Parameters:**
- `owner` (principal): Owner address
- `methodology-id` (uint): ID of the methodology

**Returns:** `bool` (true if registered by owner, false otherwise)

## Error Codes

- `u100`: Owner-only operation
- `u101`: Methodology not found
- `u102`: Already registered
- `u103`: Unauthorized access
- `u104`: Invalid input
- `u105`: Methodology not for sale
- `u106`: Insufficient payment

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and configure mainnet settings in `settings/Mainnet.toml`

2. Thoroughly test on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

### Post-Deployment

After deployment, note the contract identifier which will be in the format:
```
<deployer-address>.workshop-methods
```

This identifier is required for all contract interactions.

## Security Notes

### Ownership Verification
All ownership-sensitive functions include strict ownership checks. Only the methodology owner can:
- Update methodology details
- Transfer ownership
- Set or remove licensing availability
- Change methodology status

### Payment Security
The `purchase-license` function uses `stx-transfer?` which is a protected native function that:
- Atomically transfers STX tokens
- Reverts the entire transaction if the transfer fails
- Prevents double-spending and ensures payment integrity

### Input Validation
- All user inputs are validated before processing
- Empty titles and descriptions are rejected
- Sale price must be greater than 0 for licensing

### Access Control
- No administrative privileges beyond initial contract owner constant
- No backdoors or emergency withdrawal functions
- All state changes are transparent and auditable on-chain

### Best Practices

1. **Test Thoroughly**: Always test on devnet and testnet before mainnet deployment
2. **Verify Prices**: Double-check license prices (remember 1 STX = 1,000,000 microSTX)
3. **Backup Data**: Keep off-chain backups of methodology IDs and important transaction hashes
4. **Monitor Events**: Track your methodologies and licenses using the read-only functions
5. **Immutable Data**: Remember that blockchain data is permanent; review all information before registering

### Known Limitations

- Methodology data cannot be deleted, only deactivated
- License expiration is tracked but not automatically enforced
- No built-in dispute resolution mechanism
- Maximum field lengths are enforced by contract (title: 100 chars, description: 500 chars)

## License

This project is provided as-is for educational and commercial use. Users are responsible for compliance with applicable laws and regulations regarding intellectual property and blockchain technology in their jurisdiction.

## Contributing

When contributing to this project:
1. Test all changes thoroughly on devnet
2. Follow Clarity best practices and style guidelines
3. Document all new functions and features
4. Include test cases for new functionality

## Support

For questions, issues, or contributions, please refer to the project repository or contact the maintainers.
