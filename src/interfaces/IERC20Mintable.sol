// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "./IERC20.sol";

interface IERC20Mintable is IERC20 {
    function setMinter(address minterAddress, bool isMinter_) external;

    function mint(address toAddress, uint256 amount) external;

    function burn(uint256 amount) external;

    function isMinter(address minterAddress) external returns (bool);
}
