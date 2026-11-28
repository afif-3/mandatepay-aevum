# DEPLOYMENT — status & record (2026-11-28)

## Status: ✅ DEPLOYED AND DEMOED LIVE ON AEVUM TESTNET — 2026-11-28

**PaymentMandate: `0xdE4915f4D072bA20dB01A1A7F6f92c1D8c5a0433`** · explorer: https://explorer-test.qday.info/address/0xdE4915f4D072bA20dB01A1A7F6f92c1D8c5a0433
Deploy tx: `0x3aeac0d32fa4341c7b7f64c5e2c1d7ca439317bc1995c9a9010cbc7aa391511f`

### Live demo record (mandate #1 — all hashes verifiable on the explorer)
Terms: agent `0x5FE1CdF6D47eD4E0254286380094B234B53EAFFC` pinned · per-payment cap 2.00 tUSD8 · total cap 4.00 · funded 4.00 · expiry 2026-12-05.

| Step | Tx / proof |
|---|---|
| Owner → agent gas (0.05 tQDAY) | `0xb553f1f98420c9c64b9a192db37d45b714199d703280cc91758948d12f7fb011` |
| tUSD8 approve (4.00) | `0x1d94988134042d7df4041c8d2f38fc3a7879efbe4da6c3b529722cb44a6ead89` |
| createMandate #1 | `0x82fb612f144495ae4c67a3be167442e4b3e1e258e0eac873402d7751796bac8f` |
| fund(1, 4.00) | `0xbc3f896579f4d6c030272cd503475431905cd9010b3fae886a5646c86483b7cd` |
| Agent pays INV-L02 — 2.00 tUSD8 ✅ | `0x7223b37f13cbee1adabc324fbbd69a367337ef8147a57be93d27406aad671d0f` (block 4328447) |
| Agent pays INV-L01 — 1.25 tUSD8 ✅ | `0xe781693d9805420cf6eff1c7ec96e16d7f4d84e3dffeab2f4d0206d8cd1a22d2` (block 4328470) |
| Agent attempts INV-L03 — 2.50 ❌ | Reverts `PerPaymentCapExceeded(2500000, 2000000)` — verified by `eth_call` decode (reverting calls are rejected at gas estimation, so no broadcast hash exists; the named error with arguments is the on-chain proof) |
| Owner revokes mandate | `0xd70fd116b56f1ea46a61cd251f8b8644618b3f05bc6ee029fe92f6a12c46c588` |
| Agent attempts INV-L04 — 1.00 after revoke ❌ | Reverts `MandateNotActive` — verified by `eth_call` decode |
| Owner withdraws unspent 0.75 | `0x80291b289d25c5e5d40db476f6ec9229ae4dea22e8cb624815612b8db14194ab` |

Final on-chain state (read back after the run): spent 3.25 · funded (net) 3.25 · active = false · owner tUSD8 balance 1.75 (5.00 faucet − 4.00 funded + 0.75 withdrawn). Dashboard: open `app/index.html?contract=0xdE4915f4D072bA20dB01A1A7F6f92c1D8c5a0433`.

---

## Historical record — the two blockers that delayed this deployment (both resolved 2026-11-28)

### Blocker 1 — Faucet requires a human step (funding) — RESOLVED: the owner ran the Discord `/faucet`; deployer received 1 tQDAY + 5 tUSD8.
Deployer `0xd2Ab0D39d137187C21D93F43652F298f2e645Cb9` balance on Aevum: **0 tQDAY, 0 tUSD8** (verified via explorer API: `https://explorer-test.qday.info/api?module=account&action=balance&address=0xd2Ab0D39d137187C21D93F43652F298f2e645Cb9` → result 0).
- Web faucet https://faucet.qday.info : connect a wallet + "quick bot check" (captcha-style), then it sends 5 tQDAY. It also enforces a **mainnet-balance check on the recipient** (~0.0001 ETH or 1 USDT or 1 USDC on Ethereum mainnet) — a testnet-only burner EOA may fail this check.
- Discord faucet: join QDay Discord, react ✅ in #verify, run `/faucet 0xd2Ab0D39d137187C21D93F43652F298f2e645Cb9` in #faucet → 1 tQDAY + 5 tUSD8, no mainnet check. **This is the recommended unblock (one human action).** Repeat for the agent address `0x5FE1CdF6D47eD4E0254286380094B234B53EAFFC` for its gas (or the owner can send it 0.05 tQDAY after funding).
- Note: 5 tUSD8 from Discord is enough for a scaled demo (caps 2.00 / total 4.00, invoices 0.50 + 1.00, over-cap 3.00); the web faucet's tUSD8 amount, if larger, allows the 50/120 terms in the README.

### Blocker 2 — Aevum RPC unreachable from the build VM — RESOLVED: the RPC answers normally again (eth_chainId → 44005); the deployment above was executed from this VM.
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
