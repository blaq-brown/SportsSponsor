# SportsSponsor

A multi-signature wallet smart contract for sports sponsorship management on the Stacks blockchain, requiring team, sponsor, and league approval for fund disbursement.

## Overview

SportsSponsor is a Clarity smart contract that implements a three-party approval system for managing sports sponsorship funds. The contract ensures that all spending proposals require approval from three distinct parties (team, sponsor, and league) before funds can be disbursed, providing transparency and accountability in sports sponsorship agreements.

## Features

- **Three-Party Multi-Signature System**: Requires approval from team, sponsor, and league representatives
- **Proposal-Based Fund Management**: All fund transfers must go through a proposal and approval workflow
- **STX Deposit Support**: Anyone can deposit STX tokens into the sponsorship wallet
- **Approval Revocation**: Signers can revoke their approval before execution
- **Transparent Proposal Tracking**: All proposals are tracked with complete metadata
- **Signer Management**: Contract owner can update authorized signers
- **Balance Verification**: Ensures sufficient funds before executing proposals
- **Execution Protection**: Prevents double-execution and unauthorized access

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Contract Version**: 1.0.0
- **Token Support**: STX (native Stacks token)

### Contract Architecture

The contract maintains:
- Three authorized signer principals (team, sponsor, league)
- Proposal registry with unique IDs
- Approval tracking per proposal per signer
- Transaction history and execution status

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- Node.js (v14 or higher)
- Stacks wallet for testnet/mainnet deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd SportsSponsor
```

2. Navigate to the contract directory:
```bash
cd SportsSponsor_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Initializing the Contract

The contract owner must initialize the wallet with the three authorized signers:

```clarity
(contract-call? .SportsSponsor initialize
  'ST1TEAM_ADDRESS
  'ST1SPONSOR_ADDRESS
  'ST1LEAGUE_ADDRESS
)
```

### Depositing Funds

Anyone can deposit STX into the sponsorship wallet:

```clarity
(contract-call? .SportsSponsor deposit u1000000) ;; Deposit 1 STX (1,000,000 microSTX)
```

### Creating a Proposal

Any of the three authorized signers can create a spending proposal:

```clarity
(contract-call? .SportsSponsor create-proposal
  'ST1RECIPIENT_ADDRESS
  u500000  ;; 0.5 STX
  u"Payment for Q1 marketing campaign"
)
```

### Approving a Proposal

Each authorized signer must approve the proposal:

```clarity
;; Team approval
(contract-call? .SportsSponsor approve-proposal u0)

;; Sponsor approval
(contract-call? .SportsSponsor approve-proposal u0)

;; League approval
(contract-call? .SportsSponsor approve-proposal u0)
```

### Executing a Proposal

Once all three parties have approved, any authorized signer can execute:

```clarity
(contract-call? .SportsSponsor execute-proposal u0)
```

### Revoking Approval

A signer can revoke their approval before execution:

```clarity
(contract-call? .SportsSponsor revoke-approval u0)
```

## Contract Functions Documentation

### Read-Only Functions

#### get-team-signer
Returns the current team signer principal.
```clarity
(get-team-signer) -> (response principal)
```

#### get-sponsor-signer
Returns the current sponsor signer principal.
```clarity
(get-sponsor-signer) -> (response principal)
```

#### get-league-signer
Returns the current league signer principal.
```clarity
(get-league-signer) -> (response principal)
```

#### get-proposal
Retrieves proposal details by ID.
```clarity
(get-proposal (proposal-id uint)) -> (response (optional proposal-data))
```

#### get-proposal-nonce
Returns the current proposal counter (next proposal ID).
```clarity
(get-proposal-nonce) -> (response uint)
```

#### get-contract-balance
Returns the current STX balance of the contract.
```clarity
(get-contract-balance) -> (response uint)
```

#### has-approved
Checks if a specific signer has approved a proposal.
```clarity
(has-approved (proposal-id uint) (signer principal)) -> bool
```

#### is-fully-approved
Checks if a proposal has all three required approvals.
```clarity
(is-fully-approved (proposal-id uint)) -> (response bool)
```

### Public Functions

#### initialize
Initializes the multi-sig wallet with three authorized signers. Only callable by contract owner.
```clarity
(initialize (team principal) (sponsor principal) (league principal)) -> (response bool)
```

#### set-team-signer
Updates the team signer. Only callable by contract owner.
```clarity
(set-team-signer (new-signer principal)) -> (response bool)
```

#### set-sponsor-signer
Updates the sponsor signer. Only callable by contract owner.
```clarity
(set-sponsor-signer (new-signer principal)) -> (response bool)
```

#### set-league-signer
Updates the league signer. Only callable by contract owner.
```clarity
(set-league-signer (new-signer principal)) -> (response bool)
```

#### deposit
Deposits STX into the sponsorship wallet.
```clarity
(deposit (amount uint)) -> (response bool)
```

#### create-proposal
Creates a new spending proposal. Only callable by authorized signers.
```clarity
(create-proposal (recipient principal) (amount uint) (memo (string-utf8 256))) -> (response uint)
```

#### approve-proposal
Approves a proposal. Only callable by authorized signers who haven't already approved.
```clarity
(approve-proposal (proposal-id uint)) -> (response bool)
```

#### execute-proposal
Executes a fully approved proposal. Only callable by authorized signers.
```clarity
(execute-proposal (proposal-id uint)) -> (response bool)
```

#### revoke-approval
Revokes a previous approval. Only callable by the signer who previously approved.
```clarity
(revoke-approval (proposal-id uint)) -> (response bool)
```

## Deployment Guide

### Devnet Deployment

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .SportsSponsor initialize
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p testnet
```

3. Initialize the contract with testnet addresses

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Ensure thorough testing on testnet before mainnet deployment

3. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply -p mainnet
```

4. Initialize the contract with production addresses

5. Verify contract deployment on [Stacks Explorer](https://explorer.stacks.co/)

## Security Notes

### Access Control
- **Contract Owner**: Can initialize the contract and update authorized signers
- **Authorized Signers**: Can create proposals, approve/revoke approvals, and execute approved proposals
- **Anyone**: Can deposit funds into the contract

### Safety Features
- **Three-Party Approval Required**: All fund transfers require unanimous approval
- **Double-Execution Prevention**: Proposals can only be executed once
- **Approval Tracking**: Individual approvals are tracked to prevent duplicate approvals
- **Balance Verification**: Contract verifies sufficient balance before execution
- **Revocation Capability**: Signers can revoke approval before execution

### Error Codes
- `u100`: Owner-only function called by non-owner
- `u101`: Unauthorized caller (not an authorized signer)
- `u102`: Invalid proposal (non-existent or invalid parameters)
- `u103`: Already approved by this signer
- `u104`: Proposal already executed
- `u105`: Not approved or approval not found
- `u106`: Insufficient funds
- `u107`: Invalid signer

### Best Practices

1. **Initial Setup**: Carefully verify all three signer addresses during initialization
2. **Proposal Creation**: Always include descriptive memos for transparency
3. **Approval Process**: Ensure all parties review proposal details before approving
4. **Key Management**: Use hardware wallets or secure key management for signer accounts
5. **Regular Audits**: Periodically review pending and executed proposals
6. **Balance Monitoring**: Monitor contract balance to ensure sufficient funds for approved proposals
7. **Testnet Testing**: Thoroughly test all workflows on testnet before mainnet deployment

### Known Limitations

- No proposal expiration mechanism (proposals remain valid indefinitely)
- Signers cannot be removed, only replaced
- No built-in dispute resolution mechanism
- STX is the only supported token (no SIP-010 fungible token support)
- Memo field limited to 256 UTF-8 characters

### Audit Status

This contract has not undergone a professional security audit. Users should conduct their own security review and audit before using in production with significant funds.

## Development

### Testing

Create test cases in the `tests/` directory:

```bash
clarinet test
```

### Console Testing

Launch interactive console for manual testing:

```bash
clarinet console
```

## License

Please refer to the LICENSE file in the repository for licensing information.

## Contributing

Contributions are welcome! Please submit pull requests or open issues for bugs, features, or improvements.

## Support

For questions, issues, or support, please open an issue in the repository.

---

**Version**: 1.0.0
**Last Updated**: 2024
