// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {ExerciceSolutionToken} from "../src/ExerciceSolutionToken.sol";
import {ExerciceSolution} from "../src/ExerciceSolution.sol";

/// @notice Deploys `ExerciceSolutionToken` and `ExerciceSolution` and wires mint permissions.
contract DeployERC20102 is Script {
    function run() external returns (ExerciceSolutionToken depositToken, ExerciceSolution solution) {
        address claimableAddress = vm.envAddress("CLAIMABLE_ERC20_ADDRESS");
        string memory name = vm.envOr("DEPOSIT_TOKEN_NAME", string("Wrapped Claimable"));
        string memory symbol = vm.envOr("DEPOSIT_TOKEN_SYMBOL", string("wCLM"));

        vm.startBroadcast();
        depositToken = new ExerciceSolutionToken(name, symbol);
        solution = new ExerciceSolution(claimableAddress, address(depositToken));
        depositToken.setMinter(address(solution), true);
        vm.stopBroadcast();
    }
}
