# 🌳 Urban Green Space Voting DAO

A decentralized autonomous organization (DAO) smart contract for community-driven decision making on urban green space development and management.

## 🌟 Overview

The Urban Green Space Voting DAO enables communities to democratically propose, vote on, and fund urban green space projects. Members stake STX tokens to participate in governance, ensuring aligned incentives for sustainable urban development.

## ✨ Key Features

🗳️ **Democratic Governance**: Stake-weighted voting system for fair decision making
🌱 **Green Space Management**: Track and manage green space projects from proposal to execution
💰 **Community Treasury**: Decentralized funding mechanism for approved projects
⏰ **Time-bound Voting**: Configurable voting periods for structured decision making
🔐 **Stake-based Participation**: Minimum stake requirements ensure committed participation

## 🚀 Quick Start

### Prerequisites

- [Clarinet](https://docs.hiro.so/stacks/clarinet) installed
- Stacks wallet with STX tokens

### Installation

1. Clone the repository
2. Run `clarinet check` to verify the contract
3. Deploy using `clarinet console` or your preferred deployment method

## 📋 Contract Functions

### 🔐 Staking Functions

#### `stake-tokens`
Stake STX tokens to participate in governance.
```clarity
(stake-tokens (amount uint))
```

#### `unstake-tokens`
Withdraw previously staked tokens.
```clarity
(unstake-tokens (amount uint))
```

### 📝 Proposal Functions

#### `create-proposal`
Create a new green space development proposal.
```clarity
(create-proposal 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (location (string-ascii 200))
  (budget uint)
  (stake-amount uint))
```

#### `vote`
Vote on an active proposal (true = support, false = against).
```clarity
(vote (proposal-id uint) (support bool))
```

#### `execute-proposal`
Execute a passed proposal and create the corresponding green space.
```clarity
(execute-proposal (proposal-id uint))
```

### 🌳 Green Space Management

#### `update-space-status`
Update the status of a green space project (maintainer only).
```clarity
(update-space-status (space-id uint) (new-status (string-ascii 50)))
```

#### `fund-space`
Contribute additional funding to a green space project.
```clarity
(fund-space (space-id uint) (amount uint))
```

### 👑 Admin Functions

#### `set-min-stake`
Update minimum stake requirement (owner only).
```clarity
(set-min-stake (new-amount uint))
```

#### `set-voting-duration`
Update voting period duration in blocks (owner only).
```clarity
(set-voting-duration (new-duration uint))
```

#### `withdraw-funds`
Withdraw funds from DAO treasury (owner only).
```clarity
(withdraw-funds (recipient principal) (amount uint))
```

## 🔍 Read-Only Functions

### Query Functions

- `get-proposal(proposal-id)` - Get proposal details
- `get-vote(proposal-id, voter)` - Get specific vote information
- `get-member-stake(member)` - Get member's stake amount
- `get-green-space(space-id)` - Get green space details
- `get-proposal-count()` - Get total number of proposals
- `get-space-count()` - Get total number of green spaces
- `get-dao-treasury()` - Get current treasury balance
- `is-proposal-active(proposal-id)` - Check if proposal is currently active
- `get-proposal-result(proposal-id)` - Get voting results and statistics

## 📊 Usage Example

```clarity
;; 1. Stake tokens to participate
(contract-call? .urban-green-space-voting-dao stake-tokens u5000)

;; 2. Create a proposal for a community garden
(contract-call? .urban-green-space-voting-dao create-proposal
  "Community Garden Downtown"
  "A sustainable community garden with native plants and composting facilities"
  "123 Main Street, Downtown"
  u50000
  u1000)

;; 3. Vote on the proposal
(contract-call? .urban-green-space-voting-dao vote u1 true)

;; 4. Execute proposal after voting period ends (if passed)
(contract-call? .urban-green-space-voting-dao execute-proposal u1)
```

## 🏗️ Contract Architecture

### Data Structures

- **Proposals**: Store proposal details, voting results, and execution status
- **Votes**: Track individual votes with stake amounts and timestamps  
- **Member Stakes**: Track STX tokens staked by each member
- **Green Spaces**: Store information about created green space projects

### Key Constants

- **Minimum Stake**: Default 1000 STX tokens (configurable)
- **Voting Duration**: Default 1440 blocks (~10 days, configurable)
- **Error Codes**: Comprehensive error handling for all failure scenarios

## 🔒 Security Features

- ✅ Stake-based voting prevents spam and ensures commitment
- ✅ Time-bound voting periods prevent manipulation
- ✅ Owner-only admin functions for critical parameters
- ✅ Comprehensive input validation and error handling
- ✅ Prevention of double voting
- ✅ Execution guards to ensure proposals meet requirements

## 🌐 Governance Model

1. **Proposal Creation**: Members with minimum stake can create proposals
2. **Voting Period**: Fixed-duration voting with stake-weighted influence
3. **Execution**: Proposers can execute passed proposals after voting ends
4. **Green Space Creation**: Successful proposals automatically create managed spaces
5. **Ongoing Management**: Space maintainers can update project status

## 🤝 Contributing

This DAO is designed to be community-driven. Participate by:

- 🗳️ Staking tokens and voting on proposals
- 📝 Creating thoughtful green space proposals
- 💰 Contributing to project funding
- 🌱 Helping maintain approved green spaces

## 📜 License

This project is open source and available under the MIT License.

## 🔗 Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Clarinet Documentation](https://docs.hiro.so/stacks/clarinet)

---

*Building sustainable communities through decentralized governance* 🌳✨
