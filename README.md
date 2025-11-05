# Career Switch Exploration Sandbox

A smart contract system designed to help aspiring career switchers organize bootcamp research and track portfolio development progress through blockchain technology.

## Overview

This project provides two interconnected smart contracts that transform career exploration chaos into structured, verifiable progress tracking:

- **Bootcamp Syllabus Triangulator**: Aligns your impulse career decisions with educational curricula, helping you map time requirements and course alignment
- **Portfolio Placeholder Generator**: Creates and tracks portfolio project placeholders with metadata, ensuring you document aspirational projects before they fade away

## Features

### Bootcamp Syllabus Triangulator
- Register bootcamp programs with detailed curriculum information
- Track time commitment requirements (hours needed)
- Record program status and completion tracking
- Query bootcamps by ID and track total registered programs

### Portfolio Placeholder Generator
- Create portfolio project placeholders with descriptions
- Track project status (Coming Soon, In Progress, Completed)
- Add hover effects and visual elements
- Manage project visibility and updates
- Query projects by creator and track totals

## Smart Contracts

### `bootcamp-syllabus-triangulator.clar`
Manages bootcamp program data and helps users triangulate their learning path decisions.

**Key Functions:**
- `register-bootcamp`: Add new bootcamp programs
- `update-bootcamp-status`: Modify program completion status
- `get-bootcamp`: Retrieve bootcamp details
- `get-user-bootcamp-count`: Track programs per user

### `portfolio-placeholder-generator.clar`
Handles portfolio project placeholders with rich metadata and status tracking.

**Key Functions:**
- `create-placeholder`: Initialize new portfolio projects
- `update-project-status`: Change project state
- `add-hover-effect`: Customize visual interactions
- `get-project`: Retrieve project information
- `get-user-projects`: List all user projects

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for contract deployment

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Career-Switch-Exploration-Sandbox

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development

```bash
# Create a new contract
clarinet contract new <contract-name>

# Check contracts
clarinet check

# Run clarinet console for testing
clarinet console
```

## Usage Examples

### Register a Bootcamp
```clarity
(contract-call? .bootcamp-syllabus-triangulator register-bootcamp
  "Full Stack Bootcamp"
  "Complete web development curriculum"
  u500
  "https://bootcamp.example.com")
```

### Create Portfolio Placeholder
```clarity
(contract-call? .portfolio-placeholder-generator create-placeholder
  "E-commerce Platform"
  "Modern shop with React and Node.js"
  "https://example.com")
```

## Testing

Run the test suite:
```bash
npm test
```

Run specific contract tests:
```bash
clarinet test tests/bootcamp-syllabus-triangulator_test.ts
```

## Project Structure

```
Career-Switch-Exploration-Sandbox/
├── contracts/
│   ├── bootcamp-syllabus-triangulator.clar
│   └── portfolio-placeholder-generator.clar
├── tests/
│   ├── bootcamp-syllabus-triangulator_test.ts
│   └── portfolio-placeholder-generator_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Contract Deployment

Deploy to devnet:
```bash
clarinet integrate
```

Deploy to testnet/mainnet:
1. Update settings in respective `.toml` files
2. Use Clarinet deployment plans
3. Verify contracts on explorer

## Security Considerations

- All functions validate caller authorization
- Data maps prevent unauthorized modifications
- Error handling for invalid inputs
- No cross-contract dependencies for security isolation

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

## License

MIT License - Feel free to use this project for your career exploration journey!

## Acknowledgments

Built with Clarinet and Clarity for the Stacks blockchain ecosystem.

## Support

For issues and questions, please open a GitHub issue or reach out to the community.

---

*Turning career exploration dreams into blockchain-verified reality, one placeholder at a time.*
