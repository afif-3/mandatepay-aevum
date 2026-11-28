# DoraHacks BUIDL submission — ready to paste (submit at https://dorahacks.io/hackathon/qday — BEFORE 11 Dec 2026 08:00 UTC)

**✅ LIVE ON AEVUM TESTNET — deployed and demoed end-to-end on 2026-11-28 (see DEPLOYMENT.md for the full tx record). Demo video: upload ~/workspace/aevum-qday/demo.mp4 (unlisted) and paste its link below.**

## Name
MandatePay

## Tagline
Scoped payment mandates for AI agents: an agent that can pay your invoices in tUSD8 — but only inside on-chain rails you set, and that you can switch off in one transaction.

## Description
**Problem.** AI agents are beginning to spend money — APIs, hosting, freelancers, data. Handing an agent a normal wallet is all-or-nothing: one prompt injection or buggy loop can drain it. Users and merchants need bounded, revocable, auditable spending authority.

**What MandatePay does.** On QDay Aevum Testnet (chain 44005), an owner deposits tUSD8 into `PaymentMandate` and creates a mandate pinning ONE agent address to a per-payment cap, a total cap, and an expiry. The agent pays invoices via `pay(mandateId, to, amount, memo)`; the contract — not the agent — enforces every limit, reverting with named errors for over-cap, over-total, expired, revoked, or wrong-caller attempts. The owner can revoke instantly and withdraw unspent funds at any time. Every payment emits `PaymentExecuted`, a public on-chain audit trail rendered by our read-only dashboard with explorer links.

**Demo flow — EXECUTED LIVE on Aevum testnet, 2026-11-28.** Owner created mandate #1 (agent pinned, per-pay cap 2.00 tUSD8, total cap 4.00, 7-day expiry) and funded 4.00 tUSD8 → agent paid INV-L02 2.00 ✅ and INV-L01 1.25 ✅ → agent's 2.50 invoice reverted `PerPaymentCapExceeded(2.50, 2.00)` → owner revoked → agent's next payment reverted `MandateNotActive` → owner withdrew the unspent 0.75. Final on-chain state: spent 3.25, active = false. Every step carries an explorer-linked tx hash in DEPLOYMENT.md / README.md. (A full local Shanghai rehearsal of the same flow at 200 tUSD8 scale is in REHEARSAL_LOG.txt.)

**About the demo video — full disclosure.** The video is a rendered walkthrough of the **live Aevum run itself**: every transaction hash, amount, and block number shown is the real live record (the same hashes listed in DEPLOYMENT.md and the Links section below), including the two edge cases that fail on-chain (over-cap, post-revoke). It is a rendered explainer rather than a screen capture, and each step it shows is independently verifiable on the explorer. (An earlier cut walked through the local Shanghai rehearsal of the identical flow; it has been replaced by this live cut.)

**How it maps to the judging criteria**
1. UX/presentation — the interface has three pieces, each doing what it is best at: a read-only dashboard (mandate terms, spent-vs-cap progress bar, status, payment history with explorer links), the agent CLI that executes payments and prints a tx hash + explorer link per invoice, and owner actions (create / fund / revoke / withdraw) as documented, copy-paste cast commands in the README. Status and errors are plain-language throughout, including named on-chain revert reasons surfaced by the agent script.
2. Demo clarity — scripted end-to-end walkthrough incl. two edge cases that must fail on-chain (over-cap, post-revoke), each with hashes/explorer links and verifiable state (spent, active flag).
3. Documentation — README with architecture diagram, env vars, testnet addresses, step-by-step reproduction; RESEARCH.md (platform facts + sources), DEPLOYMENT.md, VERIFICATION.md.
4. Innovation — an agentic payment primitive: scoped, expiring, revocable payment mandates for AI agents (session-key-style delegation for plain EOAs), invoice-memo audit events.
5. Technical quality — dependency-free Solidity 0.8.24 (Shanghai), 9 Foundry tests covering happy path + every rail, legacy-tx and 1000-block log-chunking Aevum specifics handled.
6. Real-world utility — merchant/agency ops budgets paid by an AI bookkeeper inside a pre-approved mandate; mainnet path is a token-address change (tUSD8 → USD8), roadmap: ERC-4337 session keys, payee allowlists, x402 micropayment mandates.
7. Safety/trust — least privilege by construction: pinned agent, caps, expiry, instant revocation, owner withdrawals shrink spendable balance, no admin keys/upgrades, full event audit trail.
8. Ecosystem contribution — MIT, modular single contract + reusable agent script + dashboard any Aevum builder can fork for scoped agent payments.

## Links / fields
- GitHub repo: https://github.com/afif-3/mandatepay-aevum
- Contract (Aevum testnet): 0xdE4915f4D072bA20dB01A1A7F6f92c1D8c5a0433 — explorer: https://explorer-test.qday.info/address/0xdE4915f4D072bA20dB01A1A7F6f92c1D8c5a0433
- Source verification: **verified on the explorer 2026-11-28** (`forge verify-contract` accepted; full source served by the explorer API — see VERIFICATION.md). The repo additionally ships the exact flattened source (`flattened/PaymentMandate.flattened.sol`) and rebuild-and-compare instructions in VERIFICATION.md. Deployed source = repo commit `1a595a9`; the contract source is unchanged since deployment (diff-verified against HEAD).
- Deploy tx: 0x3aeac0d32fa4341c7b7f64c5e2c1d7ca439317bc1995c9a9010cbc7aa391511f
- Demo txs: createMandate 0x82fb612f144495ae4c67a3be167442e4b3e1e258e0eac873402d7751796bac8f · fund 0xbc3f896579f4d6c030272cd503475431905cd9010b3fae886a5646c86483b7cd · pay 2.00 0x7223b37f13cbee1adabc324fbbd69a367337ef8147a57be93d27406aad671d0f · pay 1.25 0xe781693d9805420cf6eff1c7ec96e16d7f4d84e3dffeab2f4d0206d8cd1a22d2 · revoke 0xd70fd116b56f1ea46a61cd251f8b8644618b3f05bc6ee029fe92f6a12c46c588 · withdraw 0x80291b289d25c5e5d40db476f6ec9229ae4dea22e8cb624815612b8db14194ab (over-cap 2.50 and post-revoke 1.00 attempts revert with named errors — proof in DEPLOYMENT.md)
- tUSD8: 0x456569838f1d43009A91ebA4263147Afd7233483
- Owner: 0xd2Ab0D39d137187C21D93F43652F298f2e645Cb9 · Agent: 0x5FE1CdF6D47eD4E0254286380094B234B53EAFFC
- Demo video: https://www.youtube.com/watch?v=uNCFxd2Sdyg (unlisted, live cut) · BUIDL: https://dorahacks.io/build/52273 (submitted 2026-11-28, Under Review, track Invoice Payments) (video = rendered walkthrough of the LIVE run; every hash shown is the live record — see the disclosure note in the Description)
- Team: solo — afif-3
