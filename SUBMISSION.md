# DoraHacks BUIDL submission — ready to paste (submit at https://dorahacks.io/hackathon/qday — BEFORE 11 Dec 2026 08:00 UTC)

**⚠️ Before submitting: complete the live deployment in DEPLOYMENT.md (Discord /faucet for 0xd2Ab0D39d137187C21D93F43652F298f2e645Cb9, then run the deploy sequence from a network where https://rpc-test.qday.info answers), fill the contract address + live tx hashes below, and upload demo.mp4 to YouTube (unlisted) and paste its link.**

## Name
MandatePay

## Tagline
Scoped payment mandates for AI agents: an agent that can pay your invoices in tUSD8 — but only inside on-chain rails you set, and that you can switch off in one transaction.

## Description
**Problem.** AI agents are beginning to spend money — APIs, hosting, freelancers, data. Handing an agent a normal wallet is all-or-nothing: one prompt injection or buggy loop can drain it. Users and merchants need bounded, revocable, auditable spending authority.

**What MandatePay does.** On QDay Aevum Testnet (chain 44005), an owner deposits tUSD8 into `PaymentMandate` and creates a mandate pinning ONE agent address to a per-payment cap, a total cap, and an expiry. The agent pays invoices via `pay(mandateId, to, amount, memo)`; the contract — not the agent — enforces every limit, reverting with named errors for over-cap, over-total, expired, revoked, or wrong-caller attempts. The owner can revoke instantly and withdraw unspent funds at any time. Every payment emits `PaymentExecuted`, a public on-chain audit trail rendered by our read-only dashboard with explorer links.

**Demo flow (reproducible, see repo README + DEPLOYMENT.md).** Create mandate (per-pay cap 50 tUSD8, total cap 120, 7 days) → fund 200 → agent pays INV-001 12.50 ✅ and INV-002 30.00 ✅ → agent's 75.00 invoice reverts (PerPaymentCapExceeded) → owner revokes → agent's next payment reverts (MandateNotActive). A full local Shanghai rehearsal of this exact flow is in the repo (REHEARSAL_LOG.txt); live Aevum tx hashes: [FILL AFTER DEPLOYMENT].

**How it maps to the judging criteria**
1. UX/presentation — clean single-page dashboard: mandate terms, spent-vs-cap progress bar, status, payment history with explorer links; agent CLI prints tx hash + explorer link per invoice.
2. Demo clarity — scripted end-to-end walkthrough incl. two edge cases that must fail on-chain (over-cap, post-revoke), each with hashes/explorer links and verifiable state (spent, active flag).
3. Documentation — README with architecture diagram, env vars, testnet addresses, step-by-step reproduction; RESEARCH.md (platform facts + sources), DEPLOYMENT.md, VERIFICATION.md.
4. Innovation — an agentic payment primitive: scoped, expiring, revocable payment mandates for AI agents (session-key-style delegation for plain EOAs), invoice-memo audit events.
5. Technical quality — dependency-free Solidity 0.8.24 (Shanghai), 9 Foundry tests covering happy path + every rail, legacy-tx and 1000-block log-chunking Aevum specifics handled.
6. Real-world utility — merchant/agency ops budgets paid by an AI bookkeeper inside a pre-approved mandate; mainnet path is a token-address change (tUSD8 → USD8), roadmap: ERC-4337 session keys, payee allowlists, x402 micropayment mandates.
7. Safety/trust — least privilege by construction: pinned agent, caps, expiry, instant revocation, owner withdrawals shrink spendable balance, no admin keys/upgrades, full event audit trail.
8. Ecosystem contribution — MIT, modular single contract + reusable agent script + dashboard any Aevum builder can fork for scoped agent payments.

## Links / fields
- GitHub repo: https://github.com/afif-3/mandatepay-aevum
- Contract (Aevum testnet): [FILL AFTER DEPLOYMENT] — explorer: https://explorer-test.qday.info/address/[FILL]
- Deploy tx: [FILL]
- Demo payment txs: [FILL — pay INV-001, pay INV-002, revoke]
- tUSD8: 0x456569838f1d43009A91ebA4263147Afd7233483
- Owner: 0xd2Ab0D39d137187C21D93F43652F298f2e645Cb9 · Agent: 0x5FE1CdF6D47eD4E0254286380094B234B53EAFFC
- Demo video: [YouTube link — upload ~/workspace/aevum-qday/demo.mp4, see VIDEO.md]
- Team: solo — afif-3
