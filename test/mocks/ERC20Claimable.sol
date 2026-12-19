// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20Base} from "../../src/ERC20Base.sol";

/// @notice Local test copy of `l-henri/erc20-102`'s `ERC20Claimable.sol`.
contract ERC20Claimable is ERC20Base {
    uint256 public distributedAmount = 100002500002300000;

    constructor(string memory name, string memory symbol, uint256 initialSupply) ERC20Base(name, symbol) {
        _mint(msg.sender, initialSupply);
    }

    function claimTokens() public returns (uint256) {
        _mint(msg.sender, distributedAmount);
        return distributedAmount;
    }
}
