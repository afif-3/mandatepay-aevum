# MandatePay — scoped payment mandates for AI agents

**Built for the Aevum Builder Challenge #1 (QDay) on DoraHacks. Solo entry by afif-3. All code written in the build window (16 Nov – 11 Dec 2026). Test tokens only.**

## The problem
AI agents are starting to pay for things — APIs, hosting, freelancers, data. Giving an agent a normal wallet is all-or-nothing: one prompt injection, one buggy loop, and the whole balance is gone. Merchants and users need the opposite: an agent that can pay, but *only* inside rails a human set in advance — and that a human can switch off instantly.

## The solution
MandatePay turns a wallet authorization into an **on-chain payment mandate** on QDay Aevum Testnet:

- The **owner** deposits tUSD8 and creates a mandate pinning **one agent address** to three hard limits: a **per-payment cap**, a **total cap**, and an **expiry timestamp**.
- The **agent** (a script, an AI assistant, any program holding the agent key) pays invoices with `pay(mandateId, to, amount, memo)`. Every check is enforced by the contract, not by the agent's good behaviour: wrong caller, expired, over per-payment cap, over total cap, or revoked → the transaction reverts on-chain with a named error.
- The owner can **revoke instantly** (`revoke`) and **withdraw unspent funds** at any time (`withdraw`, capped at `funded − spent`, which also shrinks what an active agent can still spend).
- Every payment emits `PaymentExecuted(mandateId, to, amount, memo, timestamp)` — a permanent, public **audit trail** any third party can read from the explorer or the dashboard.

This is a payment primitive in the same family as smart-account session keys and scoped spending permissions — implemented as one small, auditable contract that works today with plain EOAs on Aevum.

## Architecture
```
Owner (EOA) ──createMandate / fund / revoke / withdraw──▶ PaymentMandate.sol ──holds──▶ tUSD8
Agent (EOA, pinned) ──pay(invoice)──▶ PaymentMandate.sol ──transfer──▶ Payee
Dashboard (static HTML) ──read-only eth_call / eth_getLogs (chunked ≤1000 blocks)──▶ Aevum RPC
```
- `src/PaymentMandate.sol` — the mandate contract (Shanghai EVM, Solidity 0.8.24, no external dependencies).
- `src/MockUSD8.sol` — local test token only (never deployed to Aevum; the live contract uses real tUSD8).
- `agent/pay-invoices.js` — Node/ethers invoice-payer agent: reads `invoices.json`, pays each, prints tx hash + explorer link, and reports expected reverts (over-cap / revoked) as first-class demo outcomes.
- `app/index.html` — single-page read-only dashboard: mandate terms, spent-vs-cap progress, full `PaymentExecuted` history with explorer links. Open it in any browser (optionally `?contract=0x…`), no build step, no backend.
- `test/PaymentMandate.t.sol` — Foundry tests: happy path, per-payment cap, total cap, expiry, revocation, non-agent caller, non-owner revoke, withdraw-after-revoke. **9/9 passing.**
- `script/Deploy.s.sol` — deployment script.

## Network (Aevum Testnet)
| Item | Value |
|---|---|
| Chain ID | 44005 |
| RPC | https://rpc-test.qday.info |
| Explorer | https://explorer-test.qday.info |
| tUSD8 | `0x456569838f1d43009A91ebA4263147Afd7233483` (6 decimals) |
| Gas token | tQDAY — web faucet https://faucet.qday.info (5 tQDAY / 24h / address) or Discord `/faucet` (1 tQDAY + 5 tUSD8) |
| PaymentMandate | `0xdE4915f4D072bA20dB01A1A7F6f92c1D8c5a0433` — **LIVE** (deployed 2026-11-28, tx `0x3aeac0d32fa4341c7b7f64c5e2c1d7ca439317bc1995c9a9010cbc7aa391511f`) |

Aevum specifics handled: `evm_version = "shanghai"`, legacy (type-0) transactions in scripts/agent, `eth_getLogs` chunked to ≤1000 blocks in the dashboard.

## Live run on Aevum (2026-11-28 — real transactions, explorer-verifiable)
Mandate #1 on the live contract: per-pay cap 2.00 tUSD8 · total cap 4.00 · funded 4.00.
Agent paid **2.00** (`0x7223b37f13cbee1adabc324fbbd69a367337ef8147a57be93d27406aad671d0f`) and **1.25** (`0xe781693d9805420cf6eff1c7ec96e16d7f4d84e3dffeab2f4d0206d8cd1a22d2`); a **2.50** attempt reverted `PerPaymentCapExceeded`; owner revoked (`0xd70fd116b56f1ea46a61cd251f8b8644618b3f05bc6ee029fe92f6a12c46c588`); a post-revoke **1.00** attempt reverted `MandateNotActive`; owner withdrew the unspent **0.75** (`0x80291b289d25c5e5d40db476f6ec9229ae4dea22e8cb624815612b8db14194ab`). Final state: spent 3.25, active = false. Full record: DEPLOYMENT.md. Live invoice sets: `agent/invoices-live.json`, `agent/invoices-live-after-revoke.json`.

**Demo video:** the video linked from the DoraHacks submission is a rendered walkthrough of the LIVE Aevum run above — every transaction hash, amount and block number it shows is the real live record from DEPLOYMENT.md (it is a rendered explainer, not a screen capture). An earlier rehearsal cut exists for comparison; the local rehearsal itself is in REHEARSAL_LOG.txt.

## Reproduce the demo (live contract above — see DEPLOYMENT.md)
```bash
# contracts + tests
forge test

# owner side (cast): create + fund a mandate
cast send <TUSD8> "approve(address,uint256)" <MANDATE> 200000000 --rpc-url https://rpc-test.qday.info --legacy --private-key $OWNER_KEY
cast send <MANDATE> "createMandate(address,uint256,uint256,uint256)" <AGENT> 50000000 120000000 <EXPIRY_UNIX> --rpc-url https://rpc-test.qday.info --legacy --private-key $OWNER_KEY
cast send <MANDATE> "fund(uint256,uint256)" 1 200000000 --rpc-url https://rpc-test.qday.info --legacy --private-key $OWNER_KEY

# agent side: pays invoices.json (2 succeed, the 75 tUSD8 one reverts over the 50 cap)
cd agent && npm install
MANDATE_ADDRESS=<MANDATE> MANDATE_ID=1 AGENT_PRIVATE_KEY=$AGENT_KEY node pay-invoices.js invoices.json

# owner revokes, agent tries again — reverts
cast send <MANDATE> "revoke(uint256)" 1 --rpc-url https://rpc-test.qday.info --legacy --private-key $OWNER_KEY
MANDATE_ADDRESS=<MANDATE> MANDATE_ID=1 AGENT_PRIVATE_KEY=$AGENT_KEY node pay-invoices.js invoices-after-revoke.json
```
A complete local rehearsal of exactly this flow (Anvil, Shanghai hardfork) is in `REHEARSAL_LOG.txt`: 2 payments confirmed, over-cap payment reverted, revocation confirmed, post-revoke payment reverted, final spent 42.5 / funded 200.

## Environment variables
`RPC_URL`, `EXPLORER_URL`, `MANDATE_ADDRESS`, `MANDATE_ID`, `AGENT_PRIVATE_KEY` (agent), `DEPLOYER_KEY` / `OWNER_KEY` (deploy/owner scripts), `TUSD8_ADDRESS` (optional override in Deploy script). No keys are ever committed — see `.gitignore`.

## Safety model (least privilege by construction)
- Agent address is **pinned** in the mandate; nobody else can call `pay`.
- **Per-payment cap + total cap + expiry** are enforced on-chain on every payment.
- **Instant revocation** by the owner; revocation is final for that mandate.
- Owner withdrawals shrink the agent's spendable balance immediately.
- No admin keys, no upgradeability, no external calls except the tUSD8 token itself.
- Full audit trail: `MandateCreated`, `MandateFunded`, `PaymentExecuted`, `MandateRevoked`, `Withdrawn` events.

## Real-world fit & path to mainnet
Merchant/agency workflows map directly: a business pre-approves a monthly ops budget, an AI bookkeeper pays supplier invoices inside it, finance revokes or tops up in one transaction, and auditors read the event log instead of trusting screenshots. On QDay mainnet the same contract works unchanged (tUSD8 → USD8); natural next steps are ERC-4337 session-key integration (Aevum's smart accounts already advertise spending caps + time locks), multi-agent mandates, payee allowlists, and x402 pay-per-request mandates for API micropayments.

## Tech
Solidity 0.8.24 · Foundry (forge/cast/anvil, Shanghai) · Node 24 + ethers v6 · vanilla HTML/JS + ethers (CDN) dashboard · Aevum Testnet (chain 44005) · tUSD8.

## License
MIT. Starter-kit facts (RPC, token address, faucet rules) come from the official Aevum Starter Kit docs (MIT) — https://aevum-starter-kit.vercel.app/docs — see RESEARCH.md.
