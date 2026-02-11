
PayEdu is a transparent, blockchain-based payroll management system designed specifically for educational institutions. It enables fair and automated payment distribution to teachers and educators using tokenized payments on the Stacks blockchain.

## Features

### Core Functionality
- **Teacher Registration**: Register teachers with their wallet addresses and employment details
- **Salary Management**: Set base salaries, bonuses, and deductions for each teacher
- **Payment Distribution**: Automated monthly payment processing with full transparency
- **Payment History**: Complete audit trail of all payments made
- **Institutional Controls**: Admin roles for school administrators
- **Bonus System**: Performance-based bonus allocation
- **Deduction Management**: Handle deductions for taxes, benefits, etc.

### Key Benefits
- **Transparency**: All payment records on-chain and verifiable
- **Fairness**: Automated calculations eliminate human bias
- **Efficiency**: Batch processing of monthly payroll
- **Accountability**: Immutable payment history
- **Security**: Smart contract-based payment logic

## Smart Contract Structure

### Data Structures
- **Teachers Map**: Stores teacher profiles (address, name, salary, status)
- **Payment Records**: Historical record of all payments
- **Bonuses and Deductions**: Flexible adjustment system

### Key Functions

#### Administrative
- `initialize-contract`: Set up contract with admin
- `register-teacher`: Add new teacher to the system
- `update-teacher-salary`: Modify base salary
- `deactivate-teacher`: Remove teacher from active payroll
- `add-bonus`: Award performance bonuses
- `add-deduction`: Record deductions

#### Payment Processing
- `process-monthly-payment`: Execute payment to a teacher
- `process-batch-payments`: Process multiple payments in one transaction

#### Query Functions
- `get-teacher-info`: Retrieve teacher details
- `get-payment-history`: View payment records
- `calculate-net-pay`: Compute final payment amount

## Usage

### Deploying the Contract
```bash
clarinet check
clarinet test
```

### Administrative Setup
1. Initialize contract with admin address
2. Register teachers with their details
3. Set base salaries for each teacher

### Monthly Payroll
1. Add any bonuses or deductions
2. Calculate net pay for verification
3. Process payments (individual or batch)
4. Verify payment records

## Technology Stack
- **Language**: Clarity
- **Blockchain**: Stacks
- **Development Tool**: Clarinet
- **Testing Framework**: Clarinet Test Harness

## Security Considerations
- Only contract admin can register teachers and process payments
- Teacher addresses are validated before registration
- Payment amounts are calculated with proper checks
- All state changes emit verifiable events

## Future Enhancements
- Multi-signature payment approval
- Automated payment scheduling
- Integration with timesheet systems
- Tax calculation modules
- Direct bank integration via oracles

## License
MIT License

## Contact
For questions or contributions, please open an issue on the project repository.
