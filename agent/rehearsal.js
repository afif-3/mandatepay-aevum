// Local rehearsal against Anvil --hardfork shanghai (Aevum EVM rules). Uses compiled artifacts.
// NOT the live Aevum deployment — live hashes go in DEPLOYMENT.md once funded.
import { ethers } from "ethers";
import fs from "node:fs";
const RPC = process.env.RPC_URL || "http://127.0.0.1:8546";
const provider = new ethers.JsonRpcProvider(RPC);
const owner = new ethers.Wallet("0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80", provider); // anvil #0 public test key
const agent = new ethers.Wallet("0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d", provider); // anvil #1 public test key
const load = n => JSON.parse(fs.readFileSync(`../out/${n}.sol/${n}.json`,"utf8"));
async function deploy(name, signer, args=[]) { const a=load(name); const f=new ethers.ContractFactory(a.abi, a.bytecode.object, signer); const c=await f.deploy(...args); await c.waitForDeployment(); console.log(`${name} deployed: ${await c.getAddress()}  tx: ${c.deploymentTransaction().hash}`); return c; }
console.log("=== MandatePay LOCAL REHEARSAL (Anvil Shanghai, mirrors Aevum) ===");
console.log(`Owner: ${owner.address}\nAgent: ${agent.address}`);
const mock = await deploy("MockUSD8", owner);
const pm = await deploy("PaymentMandate", owner, [await mock.getAddress()]);
const U = v => ethers.parseUnits(v, 6);
let tx;
tx = await mock.connect(owner).mint(owner.address, U("1000")); console.log(`mint 1000 tUSD8 tx: ${tx.hash}`); await tx.wait();
const exp = Math.floor(Date.now()/1000) + 7*24*3600;
tx = await pm.connect(owner).createMandate(agent.address, U("50"), U("120"), exp); console.log(`createMandate (per-pay cap 50, total cap 120, +7d) tx: ${tx.hash}`); await tx.wait();
tx = await mock.connect(owner).approve(await pm.getAddress(), U("200")); console.log(`approve tx: ${tx.hash}`); await tx.wait();
tx = await pm.connect(owner).fund(1, U("200")); console.log(`fund mandate with 200 tUSD8 tx: ${tx.hash}`); await tx.wait();
for (const inv of JSON.parse(fs.readFileSync("invoices.json","utf8"))) {
  console.log(`\nAgent paying ${inv.amount} tUSD8 -> ${inv.payee} "${inv.memo}"`);
  try { tx = await pm.connect(agent).pay(1, inv.payee, U(inv.amount), inv.memo); console.log(`  PAID tx: ${tx.hash}`); await tx.wait(); }
  catch(e){ console.log(`  REVERTED on-chain: ${e.revert?.name || e.shortMessage}`); }
}
tx = await pm.connect(owner).revoke(1); console.log(`\nOwner revoke tx: ${tx.hash}`); await tx.wait();
for (const inv of JSON.parse(fs.readFileSync("invoices-after-revoke.json","utf8"))) {
  console.log(`Agent paying ${inv.amount} tUSD8 -> ${inv.payee} "${inv.memo}"`);
  try { tx = await pm.connect(agent).pay(1, inv.payee, U(inv.amount), inv.memo); console.log(`  PAID tx: ${tx.hash}`); await tx.wait(); }
  catch(e){ console.log(`  REVERTED on-chain: ${e.revert?.name || e.shortMessage}`); }
}
const m = await pm.getMandate(1);
console.log(`\nFinal mandate state: spent=${ethers.formatUnits(m.spent,6)} funded=${ethers.formatUnits(m.funded,6)} active=${m.active}`);
console.log("=== REHEARSAL COMPLETE ===");
