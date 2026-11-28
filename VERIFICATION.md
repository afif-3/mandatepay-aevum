# Source verification

## Status (updated 2026-11-28, after the live deployment)
Explorer contract verification is **not functional on Aevum yet** — this is a platform limitation stated in the official starter-kit docs (quoted below), not a gap in this submission. Verification for this contract is therefore provided by **exact-source publication + bytecode comparison**:

- Deployed contract: `0xdE4915f4D072bA20dB01A1A7F6f92c1D8c5a0433` (deploy tx in DEPLOYMENT.md).
- Deployed source = this repo at commit **`1a595a9`**: `src/PaymentMandate.sol`, with its flattened form at `flattened/PaymentMandate.flattened.sol`. The contract source is **unchanged since deployment** (diff of `src/`, `flattened/`, `test/`, `script/`, `foundry.toml` between `1a595a9` and HEAD is empty).
- Anyone can verify: `forge build` (solc 0.8.24, optimizer 200 runs, Shanghai), then compare `out/PaymentMandate.sol/PaymentMandate.json` (`deployedBytecode`) against `cast code 0xdE4915f4D072bA20dB01A1A7F6f92c1D8c5a0433 --rpc-url https://rpc-test.qday.info`.
- If explorer verification becomes available before judging, running `forge verify-contract 0xdE4915f4D072bA20dB01A1A7F6f92c1D8c5a0433 src/PaymentMandate.sol:PaymentMandate --chain 44005 --verifier-url https://explorer-test.qday.info/api` against the same source is the only remaining step.

## Background (starter-kit guidance)
The Aevum starter-kit docs state: "Contract verification on the explorer isn't working yet, so `forge verify-contract` fails for now. Put your contract addresses and a link to the exact commit in your README and submission instead."
Plan once deployed: (1) attempt `forge verify-contract <addr> src/PaymentMandate.sol:PaymentMandate --chain 44005 --verifier-url https://explorer-test.qday.info/api` and record the outcome here; (2) regardless, this repo ships `flattened/PaymentMandate.flattened.sol` (output of `forge flatten`) and the exact git commit used for deployment will be recorded in DEPLOYMENT.md, so anyone can rebuild with `forge build` (solc 0.8.24, optimizer 200 runs, Shanghai) and compare the deployed bytecode (`cast code <addr> --rpc-url https://rpc-test.qday.info`) against `out/PaymentMandate.sol/PaymentMandate.json` (`deployedBytecode`).
Local rehearsal bytecode was produced from commit: see git log of this repo (rehearsal used the same source as the final build).
