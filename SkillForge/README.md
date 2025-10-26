# SkillForge 🔨💡

A decentralized skills marketplace built on the Stacks blockchain, enabling peer-to-peer connections between clients and specialists with Bitcoin-secured escrow payments.

## Overview

SkillForge transforms how skilled professionals connect with clients by leveraging blockchain technology to eliminate intermediaries. Clients post opportunities with escrowed compensation, specialists submit applications with competitive rates, and payments are automatically distributed upon completion—all anchored to Bitcoin's security.

## Features

### For Clients
- **Post Opportunities** - Create detailed position listings with compensation pools
- **Automatic Escrow** - Funds securely locked in smart contract at posting
- **Review Submissions** - Evaluate specialist applications and quoted rates
- **Engage Specialists** - Select the best match for your needs
- **Finalize & Pay** - Mark work complete and trigger automatic payment
- **Void & Refund** - Cancel open opportunities and receive immediate refund

### For Specialists
- **Register Profile** - Create your on-chain professional identity
- **Browse Opportunities** - Discover engagements matching your expertise
- **Submit Applications** - Send pitches with custom quoted rates
- **Earn STX** - Receive payments directly in STX tokens
- **Build Reputation** - Track completed engagements and lifetime earnings on-chain

### Platform Features
- **Trustless Escrow** - Smart contract custody eliminates payment risk
- **Transparent Commission** - 2.5% platform commission (adjustable by controller)
- **On-Chain Metrics** - Track engagements completed, earnings, and reputation points
- **Bitcoin Security** - Immutable transaction records via Stacks
- **Peer-to-Peer** - Direct connections without intermediaries

## Smart Contract Functions

### Specialist Management
- `register-specialist` - Create profile with name and bio
- `query-specialist-profile` - Retrieve specialist information

### Opportunity Lifecycle
- `post-opportunity` - Create new opportunity with escrow
- `query-opportunity` - Fetch opportunity details
- `void-opportunity` - Cancel opportunity and refund escrow (accepting status only)
- `finalize-opportunity` - Complete work and distribute payment

### Submission System
- `submit-application` - Send application with pitch and rate
- `query-submission` - Retrieve submission details
- `check-has-submitted` - Verify specialist has submitted
- `engage-specialist` - Select winning specialist (clients only)

### Platform Operations
- `query-platform-commission` - View current platform commission
- `modify-platform-commission` - Adjust commission (controller only)

## Opportunity Workflow

1. **Client posts opportunity** → STX locked in escrow
2. **Specialists submit applications** → Pitches with custom quoted rates
3. **Client engages specialist** → Opportunity status changes to "Engaged"
4. **Work is delivered** → Client finalizes opportunity
5. **Funds distributed** → Specialist receives earnings minus 2.5% commission
6. **Profile updated** → Specialist's metrics updated on-chain

## Opportunity Statuses

- `STATUS-ACCEPTING (1)` - Accepting specialist submissions
- `STATUS-ENGAGED (2)` - Specialist engaged, work in progress
- `STATUS-FULFILLED (3)` - Work completed, payment distributed
- `STATUS-VOIDED (4)` - Opportunity cancelled by client

## Security Considerations

- **Escrow Protection** - Funds locked in contract until work completion
- **Authorization Guards** - Only clients can finalize/void their opportunities
- **Duplicate Prevention** - Specialists cannot submit multiple applications per opportunity
- **Commission Limits** - Platform commission capped at 10%
- **Immutable Records** - All transactions permanently recorded on Bitcoin

## Roadmap

- [ ] Milestone-based payment releases
- [ ] Decentralized dispute resolution system
- [ ] Specialist rating and review mechanism
- [ ] Skill verification and badges
- [ ] Portfolio showcase with IPFS integration
- [ ] NFT-based achievement credentials
- [ ] Native Bitcoin (L1) payment support
- [ ] DAO governance for platform parameters

## Contributing

We welcome contributions! To contribute:

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request
