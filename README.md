# InfrastructureChain

A municipal coordination platform for infrastructure and civic works initiatives built on the Stacks blockchain. InfrastructureChain enables transparent proposal submission, multi-phase community and technical review, and secure escrow-managed funding for infrastructure projects.

## Overview

InfrastructureChain provides a decentralized governance framework for managing municipal infrastructure projects. The platform ensures accountability through a multi-phase approval process, community participation, technical oversight, and milestone-based fund disbursement.

## Features

- **Transparent Proposal System**: Submit and track infrastructure proposals with detailed descriptions and funding requirements
- **Multi-Phase Authorization**: Seven-stage proposal lifecycle from submission to completion
- **Community Voting**: Democratic approval process requiring minimum community support
- **Technical Review**: Expert oversight by authorized technical reviewers
- **Escrow Management**: Secure fund custody with milestone-based release mechanism
- **Milestone Tracking**: Break projects into measurable milestones with individual funding allocations
- **Role-Based Access Control**: Segregated permissions for proposers, community members, technical reviewers, and contract owners
- **Immutable Audit Trail**: All votes, reviews, and transactions permanently recorded on-chain

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Clarity Version**: 3
- **Contract Name**: InfrastructureChain
- **Version**: 1.0.0

## Proposal Lifecycle

Proposals progress through seven distinct phases:

1. **Proposed** (phase 1): Initial submission, awaiting community review
2. **Community Review** (phase 2): Accumulating community approvals
3. **Technical Review** (phase 3): Under evaluation by technical reviewers
4. **Funding Approved** (phase 4): Approved and accepting funding contributions
5. **In Progress** (phase 5): Fully funded and actively being implemented
6. **Completed** (phase 6): Successfully finished
7. **Rejected** (phase 7): Rejected by contract owner

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v14.0.0 or higher (for testing)
- [Stacks CLI](https://docs.stacks.co/docs/stacks-cli) (for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd InfrastructureChain
```

2. Navigate to the contract directory:
```bash
cd InfrastructureChain_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Submit a Proposal

```clarity
(contract-call? .InfrastructureChain submit-proposal
  "Main Street Bridge Repair"
  "Complete structural assessment and repairs to Main Street Bridge including resurfacing and safety upgrades"
  u100000000) ;; 100 STX requested
```

### Community Approval

```clarity
(contract-call? .InfrastructureChain community-approve-proposal u1)
```

### Technical Review

```clarity
(contract-call? .InfrastructureChain technical-approve-proposal
  u1
  "Structural plans reviewed and approved. Meets safety standards.")
```

### Fund a Proposal

```clarity
(contract-call? .InfrastructureChain fund-proposal u1 u50000000) ;; Fund 50 STX
```

### Add Milestone

```clarity
(contract-call? .InfrastructureChain add-milestone
  u1
  "Phase 1: Structural Assessment Complete"
  u25000000) ;; 25 STX milestone
```

### Approve Milestone and Release Funds

```clarity
(contract-call? .InfrastructureChain approve-milestone u1 u1)
```

### Complete a Proposal

```clarity
(contract-call? .InfrastructureChain complete-proposal u1)
```

## Contract Functions

### Public Functions

#### Proposal Management

**`submit-proposal`**
- **Parameters**: `title` (string-ascii 100), `description` (string-ascii 500), `requested-amount` (uint)
- **Returns**: `(response uint uint)` - Proposal ID on success
- **Description**: Creates a new infrastructure proposal
- **Authorization**: Any principal

**`complete-proposal`**
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(response bool uint)`
- **Description**: Marks a proposal as completed
- **Authorization**: Proposal creator only

**`reject-proposal`**
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(response bool uint)`
- **Description**: Rejects a proposal (dispute resolution)
- **Authorization**: Contract owner only

#### Approval Functions

**`community-approve-proposal`**
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(response bool uint)`
- **Description**: Registers community approval vote
- **Authorization**: Any principal (one vote per address)

**`technical-approve-proposal`**
- **Parameters**: `proposal-id` (uint), `notes` (string-ascii 200)
- **Returns**: `(response bool uint)`
- **Description**: Registers technical reviewer approval
- **Authorization**: Authorized technical reviewers only

#### Funding Functions

**`fund-proposal`**
- **Parameters**: `proposal-id` (uint), `amount` (uint)
- **Returns**: `(response bool uint)`
- **Description**: Transfers STX to proposal escrow
- **Authorization**: Any principal

#### Milestone Functions

**`add-milestone`**
- **Parameters**: `proposal-id` (uint), `description` (string-ascii 200), `amount` (uint)
- **Returns**: `(response uint uint)` - Milestone ID on success
- **Description**: Creates a new milestone for a proposal
- **Authorization**: Proposal creator only

**`approve-milestone`**
- **Parameters**: `proposal-id` (uint), `milestone-id` (uint)
- **Returns**: `(response bool uint)`
- **Description**: Approves milestone completion and releases funds to proposer
- **Authorization**: Authorized technical reviewers only

#### Administrative Functions

**`add-technical-reviewer`**
- **Parameters**: `reviewer` (principal)
- **Returns**: `(response bool uint)`
- **Description**: Authorizes a new technical reviewer
- **Authorization**: Contract owner only

**`remove-technical-reviewer`**
- **Parameters**: `reviewer` (principal)
- **Returns**: `(response bool uint)`
- **Description**: Removes technical reviewer authorization
- **Authorization**: Contract owner only

**`set-min-community-approvals`**
- **Parameters**: `min-approvals` (uint)
- **Returns**: `(response bool uint)`
- **Description**: Updates minimum community approvals required
- **Authorization**: Contract owner only

### Read-Only Functions

**`get-proposal`**
- **Parameters**: `proposal-id` (uint)
- **Returns**: Proposal details including title, description, phase, and funding status

**`get-proposal-escrow`**
- **Parameters**: `proposal-id` (uint)
- **Returns**: Escrow balance and released amount

**`get-community-vote`**
- **Parameters**: `proposal-id` (uint), `voter` (principal)
- **Returns**: Vote status and timestamp

**`get-technical-review`**
- **Parameters**: `proposal-id` (uint), `reviewer` (principal)
- **Returns**: Review approval status, notes, and timestamp

**`is-technical-reviewer`**
- **Parameters**: `reviewer` (principal)
- **Returns**: Boolean indicating reviewer authorization status

**`get-milestone`**
- **Parameters**: `proposal-id` (uint), `milestone-id` (uint)
- **Returns**: Milestone details including completion status

**`get-milestone-count`**
- **Parameters**: `proposal-id` (uint)
- **Returns**: Total number of milestones for a proposal

**`get-proposal-nonce`**
- **Parameters**: None
- **Returns**: Total number of proposals created

**`get-min-community-approvals`**
- **Parameters**: None
- **Returns**: Current minimum community approvals required

**`get-technical-reviewer-count`**
- **Parameters**: None
- **Returns**: Current number of authorized technical reviewers

**`get-contract-owner`**
- **Parameters**: None
- **Returns**: Contract owner principal

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Action restricted to contract owner |
| u101 | `err-not-found` | Requested resource does not exist |
| u102 | `err-unauthorized` | Caller lacks required authorization |
| u103 | `err-already-exists` | Resource already exists |
| u104 | `err-invalid-phase` | Action not permitted in current phase |
| u105 | `err-insufficient-funds` | Insufficient funds in escrow |
| u106 | `err-proposal-not-active` | Proposal is not active |
| u107 | `err-already-voted` | Voter has already voted on this proposal |
| u108 | `err-invalid-amount` | Invalid amount specified |
| u109 | `err-phase-not-completed` | Previous phase not completed |
| u110 | `err-already-approved` | Already approved by this reviewer |

## Deployment

### Testnet Deployment

1. Configure your Stacks testnet account in Clarinet:
```bash
clarinet integrate
```

2. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Review and update mainnet configuration:
```bash
cat InfrastructureChain_contract/settings/Mainnet.toml
```

2. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

3. Configure initial parameters:
   - Add technical reviewers using `add-technical-reviewer`
   - Set minimum community approvals using `set-min-community-approvals`

### Post-Deployment Configuration

After deployment, the contract owner should:

1. Add authorized technical reviewers:
```clarity
(contract-call? .InfrastructureChain add-technical-reviewer 'SP...)
```

2. Set minimum community approvals (default is 5):
```clarity
(contract-call? .InfrastructureChain set-min-community-approvals u10)
```

## Security Considerations

### Access Control

- **Contract Owner**: Has exclusive rights to add/remove technical reviewers, reject proposals, and update configuration
- **Technical Reviewers**: Can approve proposals and milestones, releasing escrowed funds
- **Proposers**: Can create proposals, add milestones, and mark their own proposals as complete
- **Community Members**: Can vote once per proposal

### Fund Safety

- **Escrow Protection**: All funds are held in contract escrow until milestone approval
- **Milestone-Based Release**: Funds released incrementally upon technical reviewer approval
- **Sufficient Balance Checks**: Contract verifies sufficient escrow balance before releasing funds
- **Immutable Records**: All transactions permanently recorded on blockchain

### Best Practices

1. **Technical Reviewer Management**: Carefully vet all technical reviewers before authorization
2. **Community Threshold**: Set minimum approvals high enough to prevent manipulation but low enough to enable legitimate proposals
3. **Milestone Granularity**: Break large projects into multiple milestones for better oversight
4. **Review Transparency**: Technical reviewers should provide detailed notes explaining their decisions
5. **Dispute Resolution**: Contract owner rejection capability serves as final dispute resolution mechanism

### Known Limitations

- No automatic refund mechanism for overfunded proposals
- Milestone approval requires manual technical reviewer action
- Once funds are released to proposer, they cannot be clawed back
- Community votes cannot be changed or withdrawn once cast
- No built-in mechanism for proposal amendments after submission

## Development

### Running Tests

```bash
clarinet test
```

### Console Testing

Launch Clarinet console for interactive testing:
```bash
clarinet console
```

Example console commands:
```clarity
;; Submit a test proposal
(contract-call? .InfrastructureChain submit-proposal "Test" "Description" u1000000)

;; Check proposal details
(contract-call? .InfrastructureChain get-proposal u1)
```

### Code Analysis

Run static analysis:
```bash
clarinet check
```

## Project Structure

```
InfrastructureChain/
├── InfrastructureChain_contract/
│   ├── contracts/
│   │   └── InfrastructureChain.clar    # Main smart contract
│   ├── settings/
│   │   ├── Devnet.toml                  # Development network config
│   │   ├── Testnet.toml                 # Testnet config
│   │   └── Mainnet.toml                 # Mainnet config
│   ├── tests/                           # Test files
│   ├── Clarinet.toml                    # Clarinet configuration
│   └── package.json                     # Node dependencies
└── README.md                            # This file
```

## License

This project is provided as-is for municipal infrastructure coordination purposes.

## Contributing

Contributions are welcome. Please ensure all tests pass and code follows Clarity best practices before submitting pull requests.

## Support

For issues, questions, or suggestions, please open an issue in the repository.

## Changelog

### Version 1.0.0
- Initial release
- Multi-phase proposal system
- Community voting mechanism
- Technical review process
- Escrow-managed funding
- Milestone tracking and fund release
- Role-based access control
