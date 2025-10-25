# SkillVault - Decentralized Learning Achievement Platform

## Introduction

SkillVault revolutionizes online education by creating an immutable record of learning achievements on the Stacks blockchain. Students earn verifiable experience points (XP) for completed courses, building a permanent portfolio of their educational journey.

## Why SkillVault?

Traditional online learning platforms centralize student data and achievements. SkillVault decentralizes this:
- **Permanent Records**: Your achievements live forever on-chain
- **Portable Credentials**: Take your XP anywhere in the crypto ecosystem
- **Transparent Progress**: Anyone can verify your learning history
- **Earn While Learning**: XP tokens have real value and utility

## Core Mechanics

### Course Enrollment
Pay the course fee in STX and receive equivalent XP tokens immediately. Each enrollment is recorded permanently with optional subject categorization.

### Learning Momentum
The platform tracks your consistency. Enroll in courses within 720 blocks (~5 days) of your last enrollment to maintain and grow your momentum streak.

### Milestone Rewards
Invest 20x the base course fee (total, across all enrollments) to unlock a special milestone bonus: 8% additional XP of your total investment.

## Technical Architecture

### Token Economics
- **experience-points**: Fungible token representing verified learning
- 1 STX course fee = 1 XP token minted
- Bonus XP awarded at milestones
- No token burning mechanism (rewards persist)

### Data Storage

**learner-progress Map**
```clarity
{
  total-invested: uint,        // Cumulative STX spent
  courses-completed: uint,     // Number of enrollments
  last-session-block: uint,    // Last enrollment block
  milestone-unlocked: bool,    // Bonus claim status
  learning-momentum: uint      // Consecutive session count
}
```

**enrollment-records Map**
```clarity
{
  learner: principal,          // Student address
  payment: uint,               // STX amount paid
  enrolled-at: uint,           // Block height
  badge-number: uint,          // Unique enrollment ID
  subject-area: string         // Optional course category
}
```

## Usage Guide

### For Learners

**Enroll in a Course**
```clarity
(contract-call? .skill-vault enroll-course u2000000 (some "blockchain-development"))
```

Subject areas might include:
- "blockchain-development"
- "web3-security"
- "smart-contract-auditing"
- "defi-protocols"
- "nft-creation"

**Check Your Progress**
```clarity
(contract-call? .skill-vault fetch-learner-stats 'SP...)
```

**Claim Milestone Reward**
```clarity
(contract-call? .skill-vault unlock-milestone-reward)
```

### For Administrators

**Update Course Fee**
```clarity
(contract-call? .skill-vault adjust-course-fee u3000000)
```

**Emergency Lock**
```clarity
(contract-call? .skill-vault toggle-lock)
```

**Withdraw Revenue**
```clarity
(contract-call? .skill-vault extract-funds u10000000)
```

## Error Reference

| Error Code | Meaning | Resolution |
|------------|---------|------------|
| u300 | Unauthorized access | Only admin can perform this action |
| u301 | Payment below minimum | Send at least the base course fee |
| u303 | Milestone already claimed | Can only claim once per address |
| u305 | Platform locked | Wait for admin to unlock system |
| u307 | Insufficient XP | Need 20x base fee total investment |
| u309 | Learner not found | Address has no enrollment history |
| u310 | Empty value | Amount must be greater than zero |

## Platform Configuration

### Default Settings
- **Base Course Fee**: 2 STX (2,000,000 microSTX)
- **Milestone Threshold**: 20x base fee (40 STX total)
- **XP Bonus Rate**: 8% of total investment
- **Momentum Window**: 720 blocks (~5 days)

### Adjustable Parameters
Only the platform administrator can modify:
- Base course fee amount
- Platform lock status (for maintenance)

## Integration Examples

### DApp Integration
```javascript
import { openContractCall } from '@stacks/connect';

const enrollInCourse = async () => {
  await openContractCall({
    contractAddress: 'SP...',
    contractName: 'skill-vault',
    functionName: 'enroll-course',
    functionArgs: [
      uintCV(2000000),
      someCV(stringAsciiCV('blockchain-development'))
    ],
  });
};
```

### Reading Platform Stats
```javascript
import { callReadOnlyFunction } from '@stacks/transactions';

const getStats = await callReadOnlyFunction({
  contractAddress: 'SP...',
  contractName: 'skill-vault',
  functionName: 'platform-metrics',
});
```

## Use Cases

### Professional Development
Build a blockchain-native credential portfolio. Employers can verify your learning history without intermediaries.

### Educational DAOs
Integrate SkillVault as a credentialing layer for decentralized universities and bootcamps.

### Corporate Training
Companies can sponsor employee learning with transparent tracking of professional development investments.

### Scholarship Programs
Create smart contracts that unlock funding based on SkillVault XP thresholds.

## Security Model

- **Immutable Ownership**: Admin address set at deployment
- **One-Time Bonuses**: Milestone rewards claimed once per address
- **Transparent Operations**: All enrollments publicly verifiable
- **Emergency Stops**: Lock mechanism for critical situations

## Development Roadmap

### Phase 1 (Current)
- ✅ Core enrollment and XP system
- ✅ Momentum tracking
- ✅ Milestone bonuses

### Phase 2 (Q1 2026)
- NFT completion certificates
- Course creator marketplace
- XP staking for governance

### Phase 3 (Q2 2026)
- Cross-platform credential verification
- Integration with major learning platforms
- DAO governance transition

### Phase 4 (Q3 2026)
- Mobile app with wallet integration
- AR/VR learning experiences
- Enterprise B2B solutions

## Testing

Run the test suite:
```bash
clarinet test
```

Coverage includes:
- Enrollment flow validation
- Momentum calculation accuracy
- Milestone eligibility logic
- Administrative access controls
- Edge case handling

## Contributing

We're building the future of educational credentials! Contributions welcome:

1. Fork the repo
2. Create feature branch (`git checkout -b feature/course-nfts`)
3. Commit with clear messages (`git commit -m 'add NFT minting for course completion'`)
4. Push to your branch
5. Submit pull request with detailed description