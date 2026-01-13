# WorkFlow

Remote work infrastructure oracle aggregating collaboration tech adoption and distributed workforce trends into synthetic trading positions.

## Overview

WorkFlow is a decentralized oracle system built on the Stacks blockchain that tracks remote work infrastructure metrics and enables users to create synthetic trading positions based on collaboration technology adoption and distributed workforce trends. The contract allows authorized oracles to submit real-world data about remote work patterns, which users can leverage to open long or short positions on various workforce metrics.

## Features

- **Oracle Registry System**: Decentralized network of data providers with reputation tracking
- **Collaboration Metrics Tracking**: Real-time monitoring of remote work collaboration tool adoption
- **Workforce Trend Analysis**: Aggregation of distributed workforce data with growth rate calculations
- **Synthetic Trading Positions**: Create long/short positions based on oracle-provided data
- **Collateral Management**: Secure deposit and withdrawal system for position backing
- **Position Value Updates**: Oracle-driven price feeds for position valuation
- **Ownership Verification**: Secure tracking of position ownership and authorization
- **Total Value Locked (TVL) Monitoring**: Real-time tracking of protocol collateral

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Epoch**: Latest
- **Contract Name**: WorkFlow

### Data Structures

#### Oracle Registry
- **registered**: Boolean flag for oracle authorization
- **reputation-score**: Numeric score (initial: 100)
- **submissions**: Count of data submissions

#### Collaboration Metrics
- **metric-type**: Category identifier (max 50 chars)
- **timestamp**: Block height or time reference
- **value**: Numeric metric value
- **oracle**: Submitting oracle address
- **verified**: Verification status

#### Workforce Trends
- **trend-type**: Trend category identifier (max 50 chars)
- **period**: Time period reference
- **adoption-rate**: Percentage or rate value
- **growth-rate**: Signed integer for positive/negative growth
- **data-points**: Number of contributing data points

#### Synthetic Positions
- **owner**: Position holder address
- **position-type**: Category (max 20 chars)
- **entry-value**: Initial position value
- **current-value**: Real-time position value
- **collateral**: Locked collateral amount
- **is-long**: Boolean (true = long, false = short)
- **created-at**: Block height at creation
- **active**: Position status

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- Node.js (for testing framework)
- Git

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd WorkFlow
```

2. Navigate to the contract directory:
```bash
cd WorkFlow_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
clarinet test
```

5. Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### Oracle Registration

Register as an authorized oracle to submit data:

```clarity
(contract-call? .WorkFlow register-oracle)
```

Expected response: `(ok true)`

### Submit Collaboration Metrics

Submit remote work collaboration data (oracles only):

```clarity
(contract-call? .WorkFlow submit-collaboration-metric
    "slack-adoption"
    u85
    u1000)
```

Parameters:
- `metric-type`: "slack-adoption", "zoom-usage", "github-activity", etc.
- `value`: Numeric metric value
- `timestamp`: Block height or timestamp

### Submit Workforce Trends

Submit distributed workforce trend data (oracles only):

```clarity
(contract-call? .WorkFlow submit-workforce-trend
    "remote-workers"
    u202401
    u65
    5)
```

Parameters:
- `trend-type`: "remote-workers", "hybrid-adoption", "office-return", etc.
- `period`: Period identifier (e.g., 202401 for January 2024)
- `adoption-rate`: Percentage value
- `growth-rate`: Signed integer (positive = growth, negative = decline)

### Deposit Collateral

Deposit collateral to back synthetic positions:

```clarity
(contract-call? .WorkFlow deposit-collateral u1000)
```

### Open Trading Position

Create a synthetic position based on workforce trends:

```clarity
(contract-call? .WorkFlow open-position
    "remote-growth"
    u500
    true)
```

Parameters:
- `position-type`: Position category
- `collateral-amount`: Amount to lock
- `is-long`: `true` for long position, `false` for short

Returns: `(ok position-id)`

### Close Position

Close an active position and reclaim collateral:

```clarity
(contract-call? .WorkFlow close-position u0)
```

Returns: `(ok final-value)`

### Query Functions

Check oracle status:
```clarity
(contract-call? .WorkFlow get-oracle-info 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

Get position details:
```clarity
(contract-call? .WorkFlow get-position u0)
```

Check user balance:
```clarity
(contract-call? .WorkFlow get-user-balance 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

Get total value locked:
```clarity
(contract-call? .WorkFlow get-total-value-locked)
```

## Contract Functions Documentation

### Read-Only Functions

#### `get-oracle-info`
```clarity
(define-read-only (get-oracle-info (oracle principal)))
```
Returns oracle registration data including reputation score and submission count.

#### `get-collaboration-metric`
```clarity
(define-read-only (get-collaboration-metric (metric-type (string-ascii 50)) (timestamp uint)))
```
Retrieves specific collaboration metric data by type and timestamp.

#### `get-workforce-trend`
```clarity
(define-read-only (get-workforce-trend (trend-type (string-ascii 50)) (period uint)))
```
Fetches workforce trend data for a specific trend type and period.

#### `get-position`
```clarity
(define-read-only (get-position (position-id uint)))
```
Returns complete position data for a given position ID.

#### `get-user-balance`
```clarity
(define-read-only (get-user-balance (user principal)))
```
Returns the collateral balance for a specific user.

#### `get-total-value-locked`
```clarity
(define-read-only (get-total-value-locked))
```
Returns the total amount of collateral locked in the protocol.

#### `get-position-count`
```clarity
(define-read-only (get-position-count))
```
Returns the total number of positions created.

#### `is-oracle`
```clarity
(define-read-only (is-oracle (address principal)))
```
Checks if an address is a registered oracle.

#### `owns-position`
```clarity
(define-read-only (owns-position (user principal) (position-id uint)))
```
Verifies if a user owns a specific position.

### Public Functions - Oracle Management

#### `register-oracle`
```clarity
(define-public (register-oracle))
```
Registers the caller as an oracle with initial reputation score of 100.

**Returns**: `(ok true)` on success, `err-already-registered` if already registered.

#### `revoke-oracle`
```clarity
(define-public (revoke-oracle (oracle principal)))
```
Revokes oracle status (owner only).

**Access**: Contract owner only

### Public Functions - Data Submission

#### `submit-collaboration-metric`
```clarity
(define-public (submit-collaboration-metric
    (metric-type (string-ascii 50))
    (value uint)
    (timestamp uint)))
```
Submits collaboration technology adoption metrics.

**Access**: Registered oracles only

**Increments**: Oracle submission count

#### `submit-workforce-trend`
```clarity
(define-public (submit-workforce-trend
    (trend-type (string-ascii 50))
    (period uint)
    (adoption-rate uint)
    (growth-rate int)))
```
Submits distributed workforce trend data with growth rates.

**Access**: Registered oracles only

**Updates**: Data point counter for aggregation

### Public Functions - Position Management

#### `deposit-collateral`
```clarity
(define-public (deposit-collateral (amount uint)))
```
Deposits collateral into user balance.

**Validations**: Amount must be greater than 0

**Updates**: User balance and TVL

#### `withdraw-collateral`
```clarity
(define-public (withdraw-collateral (amount uint)))
```
Withdraws available collateral from user balance.

**Validations**: Sufficient balance required

#### `open-position`
```clarity
(define-public (open-position
    (position-type (string-ascii 20))
    (collateral-amount uint)
    (is-long bool)))
```
Opens a new synthetic position.

**Validations**:
- Sufficient user balance
- Collateral amount > 0

**Returns**: Position ID

#### `close-position`
```clarity
(define-public (close-position (position-id uint)))
```
Closes an active position and returns collateral.

**Validations**:
- Position exists
- Caller is position owner
- Position is active

**Returns**: Final position value

#### `update-position-value`
```clarity
(define-public (update-position-value (position-id uint) (new-value uint)))
```
Updates position value based on oracle data.

**Access**: Registered oracles only

**Validations**: Position must be active

### Administrative Functions

#### `update-oracle-reputation`
```clarity
(define-public (update-oracle-reputation (oracle principal) (new-score uint)))
```
Updates oracle reputation score.

**Access**: Contract owner only

## Deployment Guide

### Local Deployment (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
(contract-call? .WorkFlow register-oracle)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments apply -p testnet
```

3. Verify deployment:
```bash
clarinet deployments get-contracts -p testnet
```

### Mainnet Deployment

1. Review and configure `settings/Mainnet.toml`

2. Perform security audit (see Security Notes)

3. Deploy to mainnet:
```bash
clarinet deployments apply -p mainnet
```

4. Register initial trusted oracles:
```clarity
(contract-call? .WorkFlow register-oracle)
```

## Security Notes

### Access Control

- **Owner Functions**: `revoke-oracle` and `update-oracle-reputation` are restricted to contract owner
- **Oracle Functions**: Data submission and position value updates require oracle registration
- **Position Management**: Only position owners can close their positions
- **Balance Checks**: All withdrawals and position operations verify sufficient balances

### Error Codes

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Unauthorized action (not registered oracle or not position owner)
- `u102`: Invalid metric type or data
- `u103`: Position not found or inactive
- `u104`: Insufficient balance for operation
- `u105`: Invalid amount (zero or negative)
- `u106`: Oracle not registered
- `u107`: Oracle already registered

### Best Practices

1. **Oracle Registration**: Carefully vet oracles before allowing data submission
2. **Reputation Monitoring**: Regularly review oracle reputation scores and submission quality
3. **Collateral Management**: Ensure sufficient collateral before opening positions
4. **Data Validation**: Validate all oracle-submitted data for reasonableness
5. **Position Monitoring**: Regularly check position values and close unprofitable positions
6. **Owner Key Security**: Protect contract owner private key with hardware wallet
7. **Oracle Revocation**: Promptly revoke malicious or unreliable oracles

### Known Considerations

- Position value updates depend on oracle integrity and accuracy
- No automated liquidation mechanism - positions require manual closing
- Collateral is denominated in protocol units, not STX
- Oracle reputation system requires manual updates by contract owner
- No built-in dispute resolution for oracle data
- Position profitability calculations must be performed off-chain

### Audit Recommendations

Before mainnet deployment:
- Conduct formal security audit of smart contract code
- Test oracle data submission and validation mechanisms
- Verify position lifecycle (open, update, close) under various scenarios
- Test boundary conditions and error handling
- Review access control and authorization logic
- Simulate oracle attacks and collusion scenarios
- Verify arithmetic operations for overflow/underflow protection

## Development

### Project Structure

```
WorkFlow/
├── README.md
└── WorkFlow_contract/
    ├── Clarinet.toml
    ├── contracts/
    │   └── WorkFlow.clar
    ├── settings/
    │   ├── Devnet.toml
    │   ├── Testnet.toml
    │   └── Mainnet.toml
    ├── tests/
    ├── package.json
    └── tsconfig.json
```

### Testing

Run the test suite:
```bash
cd WorkFlow_contract
clarinet test
```

### Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

See LICENSE file for details.

## Support

For questions, issues, or contributions, please open an issue in the repository.

## Disclaimer

This smart contract is provided as-is. Users should conduct their own security audits and risk assessments before deploying to mainnet or using with real value. The contract involves financial risk through synthetic positions and should be thoroughly tested before production use.
