// MandatePay invoice-payer agent.
// Reads invoices JSON, calls PaymentMandate.pay() for each, prints tx hash + explorer link.
// Expected reverts (over-cap, revoked, expired) are caught, decoded, and reported — they are
// part of the demo: the rails work precisely because these payments FAIL on-chain.
//
// Env: RPC_URL, EXPLORER_URL, MANDATE_ADDRESS, MANDATE_ID, AGENT_PRIVATE_KEY, INVOICES (path)
import { ethers } from "ethers";
import fs from "node:fs";

const RPC = process.env.RPC_URL || "https://rpc-test.qday.info";
const EXPLORER = (process.env.EXPLORER_URL || "https://explorer-test.qday.info").replace(/\/$/, "");
const MANDATE = process.env.MANDATE_ADDRESS;
const MANDATE_ID = BigInt(process.env.MANDATE_ID || "1");
const KEY = process.env.AGENT_PRIVATE_KEY;
const FILE = process.argv[2] || process.env.INVOICES || "invoices.json";
if (!MANDATE || !KEY) { console.error("Set MANDATE_ADDRESS and AGENT_PRIVATE_KEY"); process.exit(1); }

const ABI = [
  "function pay(uint256 mandateId, address to, uint256 amount, string memo) external",
  "function getMandate(uint256) view returns (tuple(address owner,address agent,uint256 perPaymentCap,uint256 totalCap,uint256 expiresAt,uint256 spent,uint256 funded,bool active))",
  "event PaymentExecuted(uint256 indexed mandateId, address indexed to, uint256 amount, string memo, uint256 timestamp)",
  "error PerPaymentCapExceeded(uint256 amount, uint256 cap)",
  "error TotalCapExceeded(uint256 spent, uint256 amount, uint256 cap)",
  "error MandateNotActive()",
  "error MandateExpired()",
  "error NotAgent()"
];

const provider = new ethers.JsonRpcProvider(RPC);
const wallet = new ethers.Wallet(KEY, provider);
const contract = new ethers.Contract(MANDATE, ABI, wallet);

console.log(`Agent: ${wallet.address}`);
console.log(`Mandate contract: ${MANDATE}  id=${MANDATE_ID}`);
console.log(`Explorer: ${EXPLORER}/address/${MANDATE}`);
const m = await contract.getMandate(MANDATE_ID);
console.log(`Mandate: agent=${m.agent} perPaymentCap=${ethers.formatUnits(m.perPaymentCap,6)} totalCap=${ethers.formatUnits(m.totalCap,6)} spent=${ethers.formatUnits(m.spent,6)} funded=${ethers.formatUnits(m.funded,6)} active=${m.active} expiresAt=${new Date(Number(m.expiresAt)*1000).toISOString()}`);

const invoices = JSON.parse(fs.readFileSync(FILE, "utf8"));
for (const inv of invoices) {
  const amount = ethers.parseUnits(inv.amount, 6);
  console.log(`\n-> Paying ${inv.amount} tUSD8 to ${inv.payee} — "${inv.memo}"`);
  try {
    const tx = await contract.pay(MANDATE_ID, inv.payee, amount, inv.memo, { type: 0 }); // legacy tx, per Aevum kit guidance
    console.log(`   tx: ${tx.hash}`);
    console.log(`   explorer: ${EXPLORER}/tx/${tx.hash}`);
    const rcpt = await tx.wait();
    console.log(`   CONFIRMED in block ${rcpt.blockNumber} (status ${rcpt.status})`);
  } catch (e) {
    const reason = e?.revert?.name || e?.shortMessage || e?.message || String(e);
    console.log(`   REVERTED on-chain (expected for out-of-mandate invoices): ${reason}`);
    if (e?.transactionHash) console.log(`   attempted tx: ${EXPLORER}/tx/${e.transactionHash}`);
  }
}
console.log("\nDone.");
