// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {WETH} from "../src/WETH.sol";

/**
 * @title DeployWETH
 * @notice Deploys the Wrapped Ether (WETH) contract.
 */
contract DeployWETH is Script {
    function run() external returns (WETH weth) {
        vm.startBroadcast();
        weth = new WETH();
        vm.stopBroadcast();

        console.log("WETH deployed at:", address(weth));
    }
}
