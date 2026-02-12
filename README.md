# Productivity Tool Productivity Sink

A blockchain-based system that ironically tracks the time and effort wasted configuring productivity tools instead of actually being productive. Built on the Stacks blockchain using Clarity smart contracts.

## Overview

Ever found yourself spending hours perfecting your Notion workspace, rebuilding your "second brain" in Obsidian for the third time this month, or watching endless productivity YouTube videos instead of doing actual work? This project is for you.

The Productivity Tool Productivity Sink system uses smart contracts to track two key metrics:

1. **Note-Taking App Migration Frequency**: Counts how many times you've rebuilt your productivity system from scratch
2. **Perfect Workflow Fantasy Index**: Measures the gap between hours spent optimizing your workflow versus actually producing anything

## Smart Contracts

### note-taking-app-migration-frequency.clar

Tracks your journey through the endless cycle of productivity tool switching. Features include:

- Record each migration event with timestamp and tool names
- Track total migration count per user
- Calculate migration velocity (migrations per time period)
- Store regret levels and justification notes
- Query migration history and statistics

### perfect-workflow-fantasy-index.clar

Measures the disparity between productivity preparation and actual output. Features include:

- Log optimization time vs. productive time
- Calculate the fantasy index ratio
- Track video watching sessions and their topics
- Monitor tool customization hours
- Generate reality check scores
- Store and retrieve historical productivity data

## Architecture

The system consists of two independent smart contracts that operate on the Stacks blockchain:

- **Separation of Concerns**: Each contract handles a specific aspect of productivity procrastination
- **User-Centric Design**: All data is stored per user principal
- **Immutable Records**: Blockchain ensures your procrastination history cannot be erased
- **Privacy-Preserving**: Only users can update their own data

## Technical Details

### Data Structures

Both contracts use maps to store user-specific data, ensuring efficient lookups and updates. The contracts maintain:

- Counter variables for tracking metrics
- Timestamp records for temporal analysis
- Descriptive strings for context
- Calculated indices and scores

### Access Control

- Read operations are public (anyone can view statistics)
- Write operations are restricted to the data owner
- Error handling for unauthorized access and invalid inputs

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Basic understanding of Clarity and Stacks blockchain

### Installation

```bash
# Clone the repository
git clone https://github.com/lokohamad310-svg/Productivity-Tool-Productivity-Sink.git

# Navigate to project directory
cd Productivity-Tool-Productivity-Sink

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Usage Examples

#### Recording a Migration

```clarity
;; Record switching from Notion to Obsidian
(contract-call? .note-taking-app-migration-frequency record-migration
  "Notion" 
  "Obsidian" 
  u8 
  "Obsidian has better markdown support")
```

#### Logging Optimization Time

```clarity
;; Log 3 hours of workflow optimization
(contract-call? .perfect-workflow-fantasy-index log-optimization-time
  u180 ;; minutes
  "Configuring Vim plugins"
  "text editor customization")
```

#### Checking Your Stats

```clarity
;; Get your total migration count
(contract-call? .note-taking-app-migration-frequency get-migration-count tx-sender)

;; Calculate your fantasy index
(contract-call? .perfect-workflow-fantasy-index calculate-fantasy-index tx-sender)
```

## Development

### Project Structure

```
Productivity-Tool-Productivity-Sink/
├── contracts/
│   ├── note-taking-app-migration-frequency.clar
│   └── perfect-workflow-fantasy-index.clar
├── tests/
│   ├── note-taking-app-migration-frequency_test.ts
│   └── perfect-workflow-fantasy-index_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

### Testing

The project includes comprehensive test suites for both contracts. Run tests using:

```bash
clarinet test
```

### Deployment

Deploy to different networks using Clarinet:

```bash
# Deploy to devnet
clarinet integrate

# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Contributing

Contributions are welcome! If you have ideas for tracking other forms of productivity procrastination, please:

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Built with [Clarity](https://clarity-lang.org/) smart contract language
- Powered by [Stacks blockchain](https://www.stacks.co/)
- Inspired by every developer who has spent more time setting up their development environment than actually developing

## Disclaimer

This project is meant to be humorous and self-reflective. If you find yourself actually using these contracts, it might be time to step away from the productivity tools and just... produce something. Anything.

---

**Co-Authored-By: Warp <agent@warp.dev>**
