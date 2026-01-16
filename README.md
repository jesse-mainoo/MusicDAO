# MusicDAO

A fan-driven music governance protocol built on the Stacks blockchain, enabling collaborative playlist creation, token-weighted song ranking, and automated reward distribution to music creators.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions](#contract-functions)
- [Deployment Guide](#deployment-guide)
- [Security Notes](#security-notes)
- [License](#license)

## Overview

MusicDAO is a decentralized autonomous organization (DAO) designed to revolutionize how fans interact with music. By leveraging blockchain technology, MusicDAO creates a transparent, fair ecosystem where:

- Music creators can register their songs and earn rewards based on community engagement
- Fans can stake governance tokens to vote for their favorite songs
- Collaborative playlists can be created and curated by the community
- Rewards are automatically calculated and distributed to creators based on voting activity

## Features

### Governance Token System
- Native fungible token (`music-token`) for voting and rewards
- Token staking mechanism for governance participation
- Stake-weighted voting ensures engaged participants have proportional influence

### Song Registry
- Creators can register songs with metadata (title, artist, URI)
- Each song tracks total votes received
- Songs can be deactivated by their creators
- Automatic creator profile management

### Collaborative Playlist Management
- Users can create named playlists with descriptions
- Add songs to playlists (up to 100 songs per playlist)
- Track song positions within playlists
- Playlist ownership and deactivation controls

### Token-Weighted Voting
- Users vote using their staked token balance
- Votes are cumulative per song
- Voting power directly tied to stake amount
- Transparent vote tracking per user per song

### Automated Reward Distribution
- 10% of vote amounts allocated to creator rewards
- Creators accumulate pending rewards automatically
- On-demand reward claiming mechanism
- Complete reward history tracking

## Technical Specifications

| Specification | Value |
|--------------|-------|
| Blockchain | Stacks |
| Smart Contract Language | Clarity |
| Contract Version | 1.0.0 |
| Initial Token Supply | 1,000,000,000,000 (1 trillion) |
| Reward Pool Percentage | 10% |
| Max Playlist Size | 100 songs |

### Data Structures

**Songs Map:**
- `creator`: Principal address of the song creator
- `title`: UTF-8 string (max 100 chars)
- `artist`: UTF-8 string (max 100 chars)
- `uri`: UTF-8 string (max 256 chars) - link to song metadata/content
- `total-votes`: Cumulative votes received
- `created-at`: Block height at creation
- `active`: Boolean status flag

**Playlists Map:**
- `owner`: Principal address of playlist owner
- `name`: UTF-8 string (max 100 chars)
- `description`: UTF-8 string (max 256 chars)
- `song-count`: Number of songs in playlist
- `created-at`: Block height at creation
- `active`: Boolean status flag

**Creator Profiles Map:**
- `total-songs`: Number of songs registered
- `total-votes-received`: Cumulative votes across all songs
- `pending-rewards`: Unclaimed reward balance
- `claimed-rewards`: Historical claimed rewards

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller lacks permission for this action |
| u101 | ERR-SONG-NOT-FOUND | Referenced song ID does not exist |
| u102 | ERR-PLAYLIST-NOT-FOUND | Referenced playlist ID does not exist |
| u103 | ERR-ALREADY-VOTED | Deprecated - cumulative voting now allowed |
| u104 | ERR-INSUFFICIENT-TOKENS | Insufficient staked tokens for operation |
| u105 | ERR-INVALID-AMOUNT | Amount must be greater than zero |
| u106 | ERR-SONG-ALREADY-IN-PLAYLIST | Song already exists in target playlist |
| u107 | ERR-CREATOR-NOT-FOUND | Creator profile does not exist |
| u108 | ERR-PLAYLIST-FULL | Playlist has reached maximum capacity |
| u109 | ERR-INVALID-SONG-ID | Invalid song identifier |
| u110 | ERR-INVALID-PLAYLIST-ID | Invalid playlist identifier |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for deployment

### Setup

1. Clone the repository:
```bash
git clone https://github.com/your-org/MusicDAO.git
cd MusicDAO
```

2. Install dependencies:
```bash
cd MusicDAO_contract
npm install
```

3. Run tests:
```bash
clarinet test
```

4. Start local development console:
```bash
clarinet console
```

## Usage Examples

### Token Operations

**Mint tokens (contract owner only):**
```clarity
(contract-call? .MusicDAO mint-tokens 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u1000000)
```

**Transfer tokens:**
```clarity
(contract-call? .MusicDAO transfer-tokens u500 tx-sender 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

**Stake tokens for voting:**
```clarity
(contract-call? .MusicDAO stake-tokens u10000)
```

**Unstake tokens:**
```clarity
(contract-call? .MusicDAO unstake-tokens u5000)
```

### Song Management

**Register a new song:**
```clarity
(contract-call? .MusicDAO register-song u"My Awesome Track" u"Artist Name" u"ipfs://QmHash...")
```

**Vote for a song:**
```clarity
(contract-call? .MusicDAO vote-for-song u1 u100)
```

**Deactivate a song:**
```clarity
(contract-call? .MusicDAO deactivate-song u1)
```

### Playlist Management

**Create a playlist:**
```clarity
(contract-call? .MusicDAO create-playlist u"Summer Vibes" u"Best tracks for summer 2024")
```

**Add song to playlist:**
```clarity
(contract-call? .MusicDAO add-song-to-playlist u1 u1)
```

**Deactivate a playlist:**
```clarity
(contract-call? .MusicDAO deactivate-playlist u1)
```

### Rewards

**Claim accumulated rewards:**
```clarity
(contract-call? .MusicDAO claim-rewards)
```

### Query Functions

**Get song details:**
```clarity
(contract-call? .MusicDAO get-song u1)
```

**Get playlist details:**
```clarity
(contract-call? .MusicDAO get-playlist u1)
```

**Get song at playlist position:**
```clarity
(contract-call? .MusicDAO get-playlist-song u1 u0)
```

**Check staked balance:**
```clarity
(contract-call? .MusicDAO get-staked-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Get creator profile:**
```clarity
(contract-call? .MusicDAO get-creator-profile 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions

### Public Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `mint-tokens` | `recipient: principal, amount: uint` | Mint new tokens (owner only) |
| `transfer-tokens` | `amount: uint, sender: principal, recipient: principal` | Transfer tokens between accounts |
| `stake-tokens` | `amount: uint` | Stake tokens for governance voting |
| `unstake-tokens` | `amount: uint` | Withdraw staked tokens |
| `register-song` | `title: string-utf8, artist: string-utf8, uri: string-utf8` | Register a new song |
| `create-playlist` | `name: string-utf8, description: string-utf8` | Create a new playlist |
| `add-song-to-playlist` | `playlist-id: uint, song-id: uint` | Add song to playlist |
| `vote-for-song` | `song-id: uint, vote-amount: uint` | Vote for a song using staked tokens |
| `claim-rewards` | None | Claim accumulated creator rewards |
| `deactivate-song` | `song-id: uint` | Deactivate a song (creator only) |
| `deactivate-playlist` | `playlist-id: uint` | Deactivate a playlist (owner only) |

### Read-Only Functions

| Function | Parameters | Returns |
|----------|------------|---------|
| `get-song` | `song-id: uint` | Song details or none |
| `get-playlist` | `playlist-id: uint` | Playlist details or none |
| `get-playlist-song` | `playlist-id: uint, position: uint` | Song ID at position |
| `is-song-in-playlist` | `playlist-id: uint, song-id: uint` | Boolean |
| `get-user-vote` | `voter: principal, song-id: uint` | Vote amount |
| `get-creator-profile` | `creator: principal` | Creator profile or none |
| `get-staked-balance` | `account: principal` | Staked token amount |
| `get-token-balance` | `account: principal` | Token balance |
| `get-total-songs` | None | Total registered songs |
| `get-total-playlists` | None | Total created playlists |
| `get-reward-pool` | None | Current reward pool balance |
| `get-contract-owner` | None | Contract owner principal |

## Deployment Guide

### Local Development (Devnet)

1. Ensure Clarinet is installed and configured
2. Navigate to the contract directory:
```bash
cd MusicDAO_contract
```

3. Check contract syntax:
```bash
clarinet check
```

4. Deploy to local devnet:
```bash
clarinet integrate
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Ensure you have testnet STX for deployment fees

3. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

4. Verify deployment on the [Stacks Explorer](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Ensure you have sufficient STX for deployment

3. Review contract thoroughly before deployment

4. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

5. After deployment, mint initial token supply:
```clarity
(contract-call? .MusicDAO mint-tokens <treasury-address> u1000000000000)
```

## Security Notes

### Access Control
- **Contract Owner**: Only the deploying address can mint new tokens. This address is immutably set at deployment time.
- **Song Creators**: Only the original creator can deactivate their songs.
- **Playlist Owners**: Only the playlist creator can add songs or deactivate playlists.
- **Token Transfers**: Only the token owner can initiate transfers of their tokens.

### Token Security
- Staked tokens are held by the contract and cannot be accessed by other users
- Unstaking requires the caller to be the original staker
- Vote amounts are validated against staked balances

### Voting Integrity
- Votes require staked tokens, preventing Sybil attacks
- Vote amounts cannot exceed staked balance
- All votes are recorded on-chain for transparency

### Reward System
- Rewards are calculated deterministically (10% of vote amounts)
- Reward claims transfer tokens from the contract's balance
- Only creators with pending rewards can claim

### Best Practices
1. **Audit**: Have the contract audited before mainnet deployment
2. **Gradual Rollout**: Test thoroughly on testnet before mainnet
3. **Monitoring**: Monitor contract events and state changes
4. **Token Distribution**: Plan token distribution carefully to avoid centralization
5. **Upgrades**: This contract is immutable once deployed; plan accordingly

### Known Limitations
- Playlists have a maximum capacity of 100 songs
- Songs cannot be removed from playlists (only deactivated)
- Votes are cumulative and cannot be withdrawn
- Contract cannot be upgraded after deployment

## Project Structure

```
MusicDAO/
├── README.md
├── .gitignore
└── MusicDAO_contract/
    ├── Clarinet.toml          # Clarinet configuration
    ├── package.json           # Node.js dependencies
    ├── tsconfig.json          # TypeScript configuration
    ├── vitest.config.js       # Test configuration
    ├── contracts/
    │   └── MusicDAO.clar      # Main smart contract
    ├── tests/                 # Test files
    └── settings/              # Network configurations
```

## License

This project is open source. See the LICENSE file for details.

## Contributing

Contributions are welcome. Please submit pull requests with clear descriptions of changes and ensure all tests pass.

## Support

For questions and support, please open an issue in the repository.
