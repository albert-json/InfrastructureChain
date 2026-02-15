# InfrastructureChain Smart Contract

## Overview
A municipal coordination platform for infrastructure and civic works initiatives featuring transparent proposals, multi-phase authorizations, and escrow-managed initiative funding.

## Key Features

### 1. Multi-Phase Proposal System
Proposals progress through 7 distinct phases:
- **Phase 1 - Proposed**: Initial submission
- **Phase 2 - Community Review**: Community voting phase
- **Phase 3 - Technical Review**: Expert technical assessment
- **Phase 4 - Funding Approved**: Ready to receive funding
- **Phase 5 - In Progress**: Work is underway
- **Phase 6 - Completed**: Successfully finished
- **Phase 7 - Rejected**: Proposal rejected

### 2. Democratic Community Approval
- Community members can vote to approve proposals
- Configurable minimum approval threshold (default: 5 approvals)
- One vote per address per proposal
- Automatic phase progression when threshold is met

### 3. Technical Review System
- Authorized technical reviewers provide expert evaluation
- Reviewers can add notes with their approval
- Requires majority of technical reviewers to approve
- Owner-managed reviewer authorization

### 4. Escrow-Managed Funding
- STX funds are held in smart contract escrow
- Funds released based on milestone completion
- Transparent tracking of funded vs. released amounts
- Prevents misuse of public funds

### 5. Milestone-Based Execution
- Proposers can define project milestones
- Each milestone has a description and funding amount
- Technical reviewers approve milestone completion
- Funds automatically released upon approval

## Main Functions

### Public Functions

#### Proposal Management
- `submit-proposal`: Create a new infrastructure proposal
- `complete-proposal`: Mark a proposal as finished
- `reject-proposal`: Owner can reject problematic proposals

#### Voting & Approval
- `community-approve-proposal`: Community members vote to approve
- `technical-approve-proposal`: Technical reviewers provide approval

#### Funding
- `fund-proposal`: Transfer STX to escrow for approved proposals
- `add-milestone`: Define project milestones
- `approve-milestone`: Approve milestone and release funds

#### Administration
- `add-technical-reviewer`: Authorize new technical reviewers (owner only)
- `remove-technical-reviewer`: Remove reviewer authorization (owner only)
- `set-min-community-approvals`: Configure approval threshold (owner only)

### Read-Only Functions
- `get-proposal`: Retrieve proposal details
- `get-proposal-escrow`: Check escrow status
- `get-community-vote`: Check if an address voted
- `get-technical-review`: View technical review details
- `is-technical-reviewer`: Verify reviewer status
- `get-milestone`: Get milestone information
- `get-milestone-count`: Count milestones for a proposal
- `get-proposal-nonce`: Total proposals created
- `get-min-community-approvals`: Current approval threshold
- `get-technical-reviewer-count`: Number of authorized reviewers

## Typical Workflow

1. **Submission**: Citizen submits infrastructure proposal with requested funding
2. **Community Review**: Community members vote to approve (min 5 votes)
3. **Technical Review**: Technical experts evaluate feasibility (majority approval)
4. **Funding**: Citizens/government fund the approved proposal via escrow
5. **Execution**: Proposer defines milestones and begins work
6. **Milestone Approval**: Technical reviewers approve completed milestones
7. **Fund Release**: Escrow automatically releases funds for approved milestones
8. **Completion**: Proposer marks project as complete

## Security Features

- Multi-signature authorization (community + technical review)
- Escrow prevents fund misappropriation
- Milestone-based fund release
- Owner oversight with rejection capability
- Duplicate vote prevention
- Phase-based access control

## Contract Information

- **Language**: Clarity 3
- **Blockchain**: Stacks
- **Compiled**: ✓ Successfully (20 standard warnings)

## Next Steps

1. Write comprehensive unit tests
2. Deploy to testnet for community testing
3. Add event logging for better transparency
4. Consider adding proposal amendment functionality
5. Implement refund mechanism for excess funding
