# Next Pro Vista (NPV) Token

[![Tests](https://github.com/rucryptowhale/Next-Pro-Vista-Token/actions/workflows/test.yml/badge.svg)](https://github.com/rucryptowhale/Next-Pro-Vista-Token/actions/workflows/test.yml)

**Utility Type**: Non-monetary community token  
**Blockchain**: Ethereum (ERC-20 UUPS Proxy)  
**Max Total Supply**: 381,654,729 NPV (Fixed, Immutable)  

## Contract Architecture
### Proxy (Main Address)
[![Etherscan Proxy](https://img.shields.io/badge/Etherscan-Proxy%20Contract-brightgreen)](https://etherscan.io/address/0xeD5a617F1f513DCaA7e81279eF9C5C450A8466eC)  
`0xeD5a617F1f513DCaA7e81279eF9C5C450A8466eC`

### Implementation
[![Etherscan Implementation](https://img.shields.io/badge/Etherscan-Implementation%20Contract-blue)](https://etherscan.io/address/0xC2DC257f6533Fa18954E12F8aADcF498D6C569Cb)  
`0xC2DC257f6533Fa18954E12F8aADcF498D6C569Cb`

### Deployment
- **TX Hash**: [0x9ef...9ef9](https://etherscan.io/tx/0x9efaa5741b318e1556d831357c50d280A07e5930262af26879e32c6cb23e9ef9)
- **Block**: #22152908
- **Deployer**: [`0x46c...865a`](https://etherscan.io/address/0x46cAAb92BD6834d4533f82A33F74585dF734865a)

## Community Links
- 🌐 [Official Community](https://vk.link/netpresentvalue)
- 💬 Telegram: [@Netpresentvalue](https://t.me/Netpresentvalue)
- 📘 VKontakte: [@Netpresentvalue](https://vk.com/netpresentvalue)
- 🐦 Twitter: [@NPVproject](https://x.com/NPVproject)
- 🎮 Discord: [Net Present Value](https://discord.gg/WcuumfuUen)
- 📝 Medium: [Net Present Value](https://medium.com/@netpresentvalue)
- 📸 Instagram: [@npvproject](https://www.instagram.com/npvproject)
- 📘 Facebook: [@NPVproject](https://www.facebook.com/NPVproject)

## Key Features
- 🛠️ UUPS Upgradeable Proxy
- 🔒 Fixed Supply (No Mint/Burn)
- 🗳️ Governance Participation
- ⚠️ **Non-Financial Utility Only**
  - _Technical DEX compatibility ≠ Investment Purpose_

## Technical Specification
```solidity
// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.0.0
pragma solidity ^0.8.22;
```

## Tests

13 Foundry tests cover mint/supply, transfers, approve/transferFrom, permit (EIP-2612),
votes/delegation, initialization protection and UUPS upgrade authorization.
CI runs them automatically on every push to `main` (see the badge above).

Run locally:

```bash
forge install foundry-rs/forge-std
forge install OpenZeppelin/openzeppelin-contracts-upgradeable@v5.2.0
forge install OpenZeppelin/openzeppelin-contracts@v5.2.0
forge test
```
