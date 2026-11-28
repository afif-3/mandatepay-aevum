# Source verification

## Status (updated 2026-11-28, after the live deployment)
**✅ VERIFIED ON THE EXPLORER — 2026-11-28 ~16:31 WIB.** `forge verify-contract` was run against the live contract and the explorer accepted it: the Blockscout API now serves the full source (`GET /api/v2/smart-contracts/0xdE4915f4D072bA20dB01A1A7F6f92c1D8c5a0433` returns `source_code` for `src/PaymentMandate.sol`, and `getsourcecode` returns the compiler settings: solc 0.8.24, optimizer 200 runs, Shanghai). One quirk: `forge verify-check` could not read the status back (the explorer's status endpoint returned HTTP 400), but the source is live on the explorer, which is what matters. The exact-source publication + bytecode comparison below remains as a second, independent verification path:

- Deployed contract: `0xdE4915f4D072bA20dB01A1A7F6f92c1D8c5a0433` (deploy tx in DEPLOYMENT.md).
- Deployed source = this repo at commit **`1a595a9`**: `src/PaymentMandate.sol`, with its flattened form at `flattened/PaymentMandate.flattened.sol`. The contract source is **unchanged since deployment** (diff of `src/`, `flattened/`, `test/`, `script/`, `foundry.toml` between `1a595a9` and HEAD is empty).
- Anyone can verify: `forge build` (solc 0.8.24, optimizer 200 runs, Shanghai), then compare `out/PaymentMandate.sol/PaymentMandate.json` (`deployedBytecode`) against `cast code 0xdE4915f4D072bA20dB01A1A7F6f92c1D8c5a0433 --rpc-url https://rpc-test.qday.info`.

## Background (starter-kit guidance)
The Aevum starter-kit docs state: "Contract verification on the explorer isn't working yet, so `forge verify-contract` fails for now. Put your contract addresses and a link to the exact commit in your README and submission instead."
Plan once deployed: (1) attempt `forge verify-contract <addr> src/PaymentMandate.sol:PaymentMandate --chain 44005 --verifier-url https://explorer-test.qday.info/api` and record the outcome here; (2) regardless, this repo ships `flattened/PaymentMandate.flattened.sol` (output of `forge flatten`) and the exact git commit used for deployment will be recorded in DEPLOYMENT.md, so anyone can rebuild with `forge build` (solc 0.8.24, optimizer 200 runs, Shanghai) and compare the deployed bytecode (`cast code <addr> --rpc-url https://rpc-test.qday.info`) against `out/PaymentMandate.sol/PaymentMandate.json` (`deployedBytecode`).
Local rehearsal bytecode was produced from commit: see git log of this repo (rehearsal used the same source as the final build).
