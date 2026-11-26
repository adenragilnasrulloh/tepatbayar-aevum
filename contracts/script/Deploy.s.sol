// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {TepatBayar} from "../src/TepatBayar.sol";

/// Deploy TepatBayar to Aevum Testnet (chain 44005, Shanghai, legacy tx).
/// tUSD8: 0x456569838f1d43009A91ebA4263147Afd7233483
/// Run (deployer key stays in your own encrypted keystore, never in chat/repo):
///   forge script contracts/script/Deploy.s.sol --rpc-url https://rpc-test.qday.info --account <keystore-name> --broadcast --legacy
contract Deploy is Script {
    address constant TUSD8 = 0x456569838f1d43009A91ebA4263147Afd7233483;

    function run() external returns (TepatBayar tp) {
        vm.startBroadcast();
        tp = new TepatBayar(TUSD8);
        vm.stopBroadcast();
    }
}
