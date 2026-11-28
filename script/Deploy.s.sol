// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "forge-std/Script.sol";
import "../src/PaymentMandate.sol";
/// Deploy: forge script script/Deploy.s.sol --rpc-url aevum --broadcast --legacy --private-key $DEPLOYER_KEY
/// tUSD8 on Aevum: 0x456569838f1d43009A91ebA4263147Afd7233483
contract Deploy is Script {
    function run() external {
        address token = vm.envOr("TUSD8_ADDRESS", address(0x456569838f1d43009A91ebA4263147Afd7233483));
        vm.startBroadcast();
        PaymentMandate pm = new PaymentMandate(token);
        vm.stopBroadcast();
        console.log("PaymentMandate deployed:", address(pm));
        console.log("Token:", token);
        console.log("Chain:", block.chainid);
    }
}
