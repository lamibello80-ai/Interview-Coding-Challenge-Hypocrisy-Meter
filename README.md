# Interview Coding Challenge Hypocrisy Meter

## Overview

The **Interview Coding Challenge Hypocrisy Meter** is a Clarity smart contract system that tracks and measures the disconnect between interview technical assessments and actual job requirements. This project satirically quantifies the gap between what companies test candidates on (complex algorithms, whiteboard coding) versus the daily reality of the work (CRUD operations, jQuery maintenance).

## Concept

This system provides a decentralized, immutable record of the hypocrisy between interview processes and actual job functions. It allows companies, candidates, and observers to document and measure:

- **Algorithm Complexity vs Job Simplicity**: Track how often LeetCode-hard questions are asked for positions that primarily involve basic CRUD operations
- **Whiteboard Anxiety**: Measure the awkwardness and impracticality of coding without IDE assistance
- **Interview Question Self-Awareness**: Record whether interviewers can solve their own questions without Google

## Smart Contracts

The system consists of two main contracts:

### 1. `leetcode-hard-vs-actual-job-relevance`

Tracks the correlation between algorithmic interview questions and actual job responsibilities. This contract:
- Records interview challenges and their complexity levels
- Maps challenges to actual job tasks performed
- Calculates hypocrisy scores based on the mismatch
- Maintains a permanent record of correlation data (r = 0.0 by default, representing zero correlation)

### 2. `whiteboard-coding-cringe-factor`

Measures the impracticality and awkwardness of whiteboard coding interviews. This contract:
- Records whiteboard interview sessions
- Tracks whether interviewers can solve their own questions
- Measures the "cringe factor" based on interviewer performance
- Provides transparency into interview question difficulty vs interviewer competence

## Features

- **Immutable Record Keeping**: All hypocrisy data is stored permanently on the Stacks blockchain
- **Transparency**: Public visibility into interview practices and their disconnect from reality
- **Scoring System**: Algorithmic calculation of hypocrisy metrics
- **Community Reporting**: Allow candidates and interviewers to submit observations
- **Statistical Analysis**: Track correlation coefficients and aggregate metrics

## Technical Stack

- **Blockchain**: Stacks (Layer-1 Bitcoin)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest (TypeScript)

## Project Structure

```
Interview-Coding-Challenge-Hypocrisy-Meter/
├── contracts/
│   ├── leetcode-hard-vs-actual-job-relevance.clar
│   └── whiteboard-coding-cringe-factor.clar
├── tests/
│   ├── leetcode-hard-vs-actual-job-relevance.test.ts
│   └── whiteboard-coding-cringe-factor.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js v16 or higher
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/lamibello80-ai/Interview-Coding-Challenge-Hypocrisy-Meter.git
cd Interview-Coding-Challenge-Hypocrisy-Meter
```

2. Install dependencies:
```bash
npm install
```

### Development

Check contract syntax:
```bash
clarinet check
```

Run tests:
```bash
clarinet test
```

Run in console mode:
```bash
clarinet console
```

## Usage Examples

### Recording an Interview Challenge

```clarity
(contract-call? .leetcode-hard-vs-actual-job-relevance record-challenge 
  u1 
  "Invert Binary Tree" 
  u10 
  "Update jQuery selectors")
```

### Recording Whiteboard Session

```clarity
(contract-call? .whiteboard-coding-cringe-factor record-session 
  u1 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 
  false 
  u95)
```

## Smart Contract Functions

### leetcode-hard-vs-actual-job-relevance

- `record-challenge`: Submit a new interview/job mismatch
- `get-challenge`: Retrieve challenge details
- `calculate-hypocrisy-score`: Compute mismatch score
- `get-correlation`: Get overall correlation coefficient

### whiteboard-coding-cringe-factor

- `record-session`: Log a whiteboard interview
- `get-session`: Retrieve session data
- `calculate-cringe`: Compute cringe factor
- `update-interviewer-stats`: Track interviewer performance

## Data Models

The contracts store structured data including:
- Company identifiers
- Interview question details
- Actual job task descriptions
- Complexity ratings
- Performance metrics
- Correlation statistics

## Contributing

Contributions welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Submit a pull request with clear description

## Disclaimer

This project is satirical in nature and designed to highlight real issues in technical hiring practices. While the contracts are functional and deployment-ready, the primary purpose is educational and commentary-driven.

## License

MIT License - See LICENSE file for details

## Acknowledgments

Built with Clarity and Clarinet by Hiro Systems
Inspired by countless developers who've experienced the disconnect between interview theater and actual software development work

## Contact

- GitHub: [@lamibello80-ai](https://github.com/lamibello80-ai)
- Email: lamibello80@gmail.com

---

*"Testing candidates on algorithms you haven't used since college while codebase is jQuery spaghetti."*
