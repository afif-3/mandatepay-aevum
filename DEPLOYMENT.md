# DEPLOYMENT — status & blockers (honest record, 2026-11-28)

## Status: NOT YET DEPLOYED ON AEVUM — two external blockers, both documented with the exact unblock step.

### Blocker 1 — Faucet requires a human step (funding)
Deployer `0xd2Ab0D39d137187C21D93F43652F298f2e645Cb9` balance on Aevum: **0 tQDAY, 0 tUSD8** (verified via explorer API: `https://explorer-test.qday.info/api?module=account&action=balance&address=0xd2Ab0D39d137187C21D93F43652F298f2e645Cb9` → result 0).
- Web faucet https://faucet.qday.info : connect a wallet + "quick bot check" (captcha-style), then it sends 5 tQDAY. It also enforces a **mainnet-balance check on the recipient** (~0.0001 ETH or 1 USDT or 1 USDC on Ethereum mainnet) — a testnet-only burner EOA may fail this check.
- Discord faucet: join QDay Discord, react ✅ in #verify, run `/faucet 0xd2Ab0D39d137187C21D93F43652F298f2e645Cb9` in #faucet → 1 tQDAY + 5 tUSD8, no mainnet check. **This is the recommended unblock (one human action).** Repeat for the agent address `0x5FE1CdF6D47eD4E0254286380094B234B53EAFFC` for its gas (or the owner can send it 0.05 tQDAY after funding).
- Note: 5 tUSD8 from Discord is enough for a scaled demo (caps 2.00 / total 4.00, invoices 0.50 + 1.00, over-cap 3.00); the web faucet's tUSD8 amount, if larger, allows the 50/120 terms in the README.

### Blocker 2 — Aevum RPC unreachable from the build VM
From this VM, `https://rpc-test.qday.info` accepts TLS but never returns a JSON-RPC body (POST eth_chainId timed out at 50s; GET also empty; cast chain-id timed out). The Blockscout explorer (same operator) responds normally, and the deployer address is visible there with balance 0 — the chain is up; the RPC endpoint appears to block/hang for this egress. Deployment must be run from a network where the RPC answers (e.g. the user's phone/desktop, or retry from this VM later).

### What happens the moment both clear (single scripted sequence, ~5 minutes)
1. `forge script script/Deploy.s.sol --rpc-url aevum --broadcast --legacy --private-key $DEPLOYER_KEY` → PaymentMandate address + deploy tx.
2. Owner: approve 200 tUSD8 (or scaled amount), `createMandate(agent=0x5FE1CdF6D47eD4E0254286380094B234B53EAFFC, perPayCap, totalCap, now+7d)`, `fund(1, amount)`.
3. Agent: `node pay-invoices.js invoices.json` → 2 paid + 1 over-cap revert; owner `revoke(1)`; agent `pay-invoices.js invoices-after-revoke.json` → revert.
4. Record every hash here + in README, open `app/index.html?contract=<address>`.

### Local rehearsal (already done, real execution of the exact flow)
Anvil `--hardfork shanghai`, same contract bytecode: see REHEARSAL_LOG.txt —
deploy, mint, createMandate, fund 200, pay 12.50 ✅, pay 30.00 ✅, pay 75.00 ❌ PerPaymentCapExceeded, revoke ✅, pay 10.00 ❌ MandateNotActive, final spent 42.5 / funded 200 / active=false.

### Demo addresses (testnet, no real value)
- Owner/deployer: 0xd2Ab0D39d137187C21D93F43652F298f2e645Cb9
- Agent (pinned, distinct from owner): 0x5FE1CdF6D47eD4E0254286380094B234B53EAFFC (keypair held mode-600 outside this repo)
- tUSD8: 0x456569838f1d43009A91ebA4263147Afd7233483
