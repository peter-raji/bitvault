# BitVault Pro

## Institutional Bitcoin Capital Markets Protocol

[![Clarity Version](https://img.shields.io/badge/Clarity-3.0-blue)](https://docs.stacks.co/clarity)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)
[![Tests](https://img.shields.io/badge/Tests-Vitest-yellow)](package.json)

## 🚀 Overview

BitVault Pro is an enterprise-grade decentralized finance infrastructure that transforms Bitcoin holdings into productive capital through sophisticated collateral management and algorithmic lending mechanisms on Stacks Layer 2. The protocol revolutionizes Bitcoin-based lending by creating a trustless financial ecosystem where Bitcoin holders can unlock liquidity without selling their digital assets.

Built on Stacks Layer 2, BitVault Pro delivers institutional-grade performance while maintaining Bitcoin's inherent security and decentralization principles.

## 🏗️ Architecture

### Core Components

- **Collateral Management System**: Secure deposit and withdrawal of sBTC collateral
- **Interest Calculation Engine**: Block-based compound interest calculation
- **Liquidation Management**: Automated liquidation system with customizable thresholds
- **Oracle Integration**: Real-time Bitcoin price feeds for accurate valuation
- **Access Control**: Multi-tier authorization system for protocol governance
- **Emergency Controls**: Circuit breakers and pause mechanisms for risk management

### Smart Contract Structure

```
contracts/
├── bitvault.clar          # Main protocol contract
└── interfaces/            # External contract interfaces (planned)
    ├── oracle.clar
    ├── dex.clar
    └── tokens.clar
```

## 🔧 Features

### Lending & Borrowing

- **Over-Collateralized Loans**: Minimum 150% collateralization ratio
- **Competitive Interest Rates**: Dynamic block-based interest calculation
- **Flexible Repayment**: Partial and full loan repayment options
- **No Fixed Terms**: Borrow and repay at your convenience

### Risk Management

- **Liquidation Protection**: 125% liquidation threshold with 10% penalty
- **Real-Time Monitoring**: Continuous collateral ratio tracking
- **Oracle Price Feeds**: Integrated Bitcoin price oracles
- **Protocol Fees**: Transparent 1% fee structure on interest

### Governance & Security

- **Multi-Signature Control**: Authorized address management
- **Emergency Pause**: Protocol-wide pause capability
- **Parameter Updates**: Dynamic risk parameter adjustments
- **Comprehensive Error Handling**: Detailed error codes and messages

## 📋 Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0+
- [Node.js](https://nodejs.org/) v18+
- [Stacks CLI](https://docs.stacks.co/stacks-cli) (optional)

## 🚀 Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/peter-raji/bitvault.git
   cd bitvault
   ```

2. **Install dependencies**

   ```bash
   npm install
   ```

3. **Verify installation**

   ```bash
   clarinet check
   ```

## 🧪 Testing

### Run Test Suite

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch mode for development
npm run test:watch
```

### Manual Testing with Clarinet Console

```bash
clarinet console
```

```clarity
;; Initialize the protocol
(contract-call? .bitvault initialize 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.sbtc-token
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.usda-token
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.btc-oracle
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.dex)

;; Deposit collateral
(contract-call? .bitvault deposit-collateral u1000000)

;; Borrow against collateral
(contract-call? .bitvault borrow u300000)

;; Check user loan status
(contract-call? .bitvault get-user-loan tx-sender)
```

## 📖 Usage Guide

### Protocol Initialization

The protocol must be initialized before use:

```clarity
(contract-call? .bitvault initialize 
  sbtc-token-contract
  stablecoin-token-contract
  oracle-contract-address
  dex-contract-address)
```

### Deposit Collateral

Users can deposit sBTC as collateral:

```clarity
(contract-call? .bitvault deposit-collateral amount)
```

### Borrow Stablecoins

Borrow against deposited collateral (minimum 150% ratio):

```clarity
(contract-call? .bitvault borrow amount)
```

### Repay Loans

Repay borrowed amounts plus accrued interest:

```clarity
(contract-call? .bitvault repay amount)
```

### Withdraw Collateral

Withdraw excess collateral (maintaining minimum ratio):

```clarity
(contract-call? .bitvault withdraw-collateral amount)
```

## 🔍 Protocol Parameters

| Parameter | Default Value | Description |
|-----------|---------------|-------------|
| Minimum Collateral Ratio | 150% | Required collateralization level |
| Liquidation Threshold | 125% | Liquidation trigger point |
| Liquidation Penalty | 10% | Penalty applied during liquidation |
| Interest Rate | 0.01% per block | Borrowing interest rate |
| Protocol Fee | 1% | Fee on interest payments |

## 🛡️ Security Considerations

### Risk Factors

- **Price Volatility**: Bitcoin price fluctuations affect collateral values
- **Liquidation Risk**: Loans may be liquidated if collateral ratio falls below threshold
- **Smart Contract Risk**: Inherent risks in smart contract execution
- **Oracle Dependency**: Reliance on external price feeds

### Security Measures

- **Over-Collateralization**: Protects against moderate price volatility
- **Liquidation Buffers**: 25% buffer between minimum ratio and liquidation
- **Emergency Controls**: Protocol pause functionality
- **Access Control**: Restricted administrative functions

## 🤝 Contributing

We welcome contributions to BitVault Pro! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### Development Workflow

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

### Code Style

- Follow [Clarity best practices](https://docs.stacks.co/clarity/security)
- Use descriptive variable and function names
- Include comprehensive error handling
- Add inline documentation for complex logic

## 📄 API Reference

### Public Functions

#### Protocol Management

- `initialize(sbtc-contract, stablecoin-contract, oracle-contract, dex-contract)` - Initialize protocol
- `pause-protocol()` - Emergency pause (authorized only)
- `unpause-protocol()` - Resume protocol (authorized only)

#### Collateral Operations

- `deposit-collateral(amount)` - Deposit sBTC collateral
- `withdraw-collateral(amount)` - Withdraw excess collateral

#### Lending Operations

- `borrow(amount)` - Borrow stablecoins against collateral
- `repay(amount)` - Repay borrowed amount plus interest

#### Liquidation

- `check-liquidation(user)` - Check if user can be liquidated
- `liquidate(user)` - Execute liquidation

#### Parameter Updates (Authorized Only)

- `update-minimum-collateral-ratio(new-ratio)`
- `update-liquidation-threshold(new-threshold)`
- `update-liquidation-penalty(new-penalty)`
- `update-interest-rate(new-rate)`
- `update-protocol-fee(new-fee)`

### Read-Only Functions

- `get-user-collateral(user)` - Get user's collateral balance
- `get-user-loan(user)` - Get user's loan details
- `get-collateral-ratio(user)` - Calculate user's collateral ratio
- `get-protocol-stats()` - Get protocol statistics
- `get-sbtc-price()` - Get current sBTC price

### Error Codes

| Code | Error | Description |
|------|-------|-------------|
| 1000 | ERR-NOT-AUTHORIZED | Insufficient permissions |
| 1001 | ERR-INSUFFICIENT-BALANCE | Insufficient balance for operation |
| 1002 | ERR-COLLATERAL-RATIO-TOO-LOW | Collateral ratio below minimum |
| 1003 | ERR-BORROW-LIMIT-REACHED | Maximum borrow limit exceeded |
| 1004 | ERR-NOT-LIQUIDATABLE | Position cannot be liquidated |
| 1005 | ERR-ALREADY-INITIALIZED | Protocol already initialized |
| 1006 | ERR-NOT-INITIALIZED | Protocol not initialized |
| 1007 | ERR-INVALID-AMOUNT | Invalid amount specified |
| 1008 | ERR-INSUFFICIENT-COLLATERAL | Insufficient collateral for operation |
| 1009 | ERR-REPAY-EXCEEDS-DEBT | Repayment exceeds debt amount |
| 1010 | ERR-ORACLE-ERROR | Oracle price feed error |
| 1011 | ERR-PAUSED | Protocol is paused |
| 1012 | ERR-LOAN-DOES-NOT-EXIST | Loan not found for user |

## 🗺️ Roadmap

### Phase 1: Core Protocol (Current)

- [x] Basic lending and borrowing
- [x] Collateral management
- [x] Liquidation system
- [x] Interest calculation
- [ ] Oracle integration
- [ ] Comprehensive testing

### Phase 2: Advanced Features

- [ ] Multi-collateral support
- [ ] Variable interest rates
- [ ] Governance token
- [ ] Yield farming mechanisms
- [ ] Cross-chain bridges

### Phase 3: Institutional Features

- [ ] Institutional vaults
- [ ] Risk assessment tools
- [ ] Compliance frameworks
- [ ] Advanced analytics
- [ ] API endpoints

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
