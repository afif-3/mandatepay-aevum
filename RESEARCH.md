# RESEARCH — Aevum / QDay (verified 2026-11-28)

Sources:
- Starter kit docs: https://aevum-starter-kit.vercel.app/docs
- QDay official links: https://qday.io/official-links
- QDay builder challenge: https://qday.io/builder-challenge
- QDay wiki network config: https://wiki.qday.info/Knowledge/technical/developer-guide/network-configuration/
- DoraHacks: https://dorahacks.io/hackathon/qday/detail

## Network
- Network: QDay Aevum Testnet, Chain ID 44005 (0xABE5)
- RPC: https://rpc-test.qday.info (HTTPS only, no WebSocket per starter kit; wiki lists wss same host)
- Explorer: https://explorer-test.qday.info (Blockscout)
- Verifier API: https://explorer-test.qday.info/api
- Gas token: tQDAY, 18 decimals, ~1 gwei. 1 tQDAY covers hundreds of calls.
- EVM version: Shanghai ONLY. Cancun opcodes (MCOPY/TSTORE/TLOAD) revert. Set evm_version="shanghai" in foundry.toml, legacy (type 0) transactions for scripts.
- eth_getLogs limit: 1000 blocks per query — dashboard/agent must chunk.
- Multicall3: 0xcA11bde05977b3631167028862bE2a173976CA11

## Tokens
- tUSD8: 0x456569838f1d43009A91ebA4263147Afd7233483 — 6 decimals, USDC-style, EIP-2612 permit, EIP-3009. EIP-712 domain name "tUSD8", version "2".
- QDayFaucet contract: 0xE5074CBbd046AFb491EB8692abD6cF7ECCC6dEE5 (listed on qday.io/official-links)

## Faucet mechanisms
1. Web faucet: https://faucet.qday.info — paste wallet address, claim 5 tQDAY once every 24h per address (per qday.io/builder-challenge step 2). Also dispenses tUSD8 per builder-challenge FAQ ("Paste your wallet address on the faucet to claim tQDAY for gas and tUSD8 for testing"). This is a WEB PAGE flow — from this VM, direct curl to rpc-test.qday.info returned empty/timeout on 2026-11-28, and the web faucet likely requires a browser interaction.
2. Discord faucet (recommended for participants): join QDay Discord, react ✅ in #verify for Verified role, then `/faucet <address>` in #faucet — gives 1 tQDAY + 5 tUSD8, once per Discord account AND once per address.
3. Local fork only: starter kit `make deal` gives 100 tUSD8 + 10 tQDAY on a local fork (chain 440050) — does NOT count for judging, which requires real testnet activity.

## Source verification
- Starter kit docs state explicitly: "Contract verification on the explorer isn't working yet, so `forge verify-contract` fails for now. Put your contract addresses and a link to the exact commit in your README and submission instead."
- Also in Differences table: "Explorer verification — Not working yet."
- Plan: attempt `forge verify-contract` against https://explorer-test.qday.info/api anyway, record the failure, and ship flattened source + deployed bytecode comparison in the repo (VERIFICATION.md).

## Starter kit
- GitHub: https://github.com/qday-io/aevum-starter-kit (git clone --recursive), MIT licensed.
- Judging counts activity on Aevum only; contracts/payments must be on chain 44005.
