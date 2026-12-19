// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20Base} from "./ERC20Base.sol";
import {IERC20Mintable} from "./interfaces/IERC20Mintable.sol";

/// @title ExerciceSolutionToken
/// @notice Mintable/burnable wrapper ERC-20 token tracking user deposits in `ExerciceSolution`.
contract ExerciceSolutionToken is ERC20Base, IERC20Mintable {
    error OnlyOwner();
    error OnlyMinter();
    error InvalidAddress();

    address public immutable owner;
    mapping(address => bool) private _minters;

    event MinterUpdated(address indexed minter, bool enabled);

    modifier onlyOwner() {
        if (msg.sender != owner) revert OnlyOwner();
        _;
    }

    modifier onlyMinter() {
        if (!_minters[msg.sender]) revert OnlyMinter();
        _;
    }

    constructor(string memory name_, string memory symbol_) ERC20Base(name_, symbol_) {
        owner = msg.sender;
    }

    function setMinter(address minterAddress, bool enabled) external override onlyOwner {
        if (minterAddress == address(0)) revert InvalidAddress();
        _minters[minterAddress] = enabled;
        emit MinterUpdated(minterAddress, enabled);
    }

    function mint(address toAddress, uint256 amount) external override onlyMinter {
        _mint(toAddress, amount);
    }

    function burn(uint256 amount) external override {
        _burn(msg.sender, amount);
    }

    function burn(address fromAddress, uint256 amount) external onlyMinter {
        _burn(fromAddress, amount);
    }

    function isMinter(address minterAddress) external view override returns (bool) {
        return _minters[minterAddress];
    }
}
