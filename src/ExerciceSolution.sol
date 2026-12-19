// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IExerciceSolution} from "./interfaces/IExerciceSolution.sol";
import {ExerciceSolutionToken} from "./ExerciceSolutionToken.sol";

interface IClaimableERC20 {
    function claimTokens() external returns (uint256);
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}

/// @title ExerciceSolution
/// @notice Complete ERC20 102 workshop solution (`ex1`–`ex9`): claims on behalf of callers,
///         accepts `transferFrom` deposits, mints wrapper ERC-20 receipt tokens, and burns on withdraw.
contract ExerciceSolution is IExerciceSolution {
    error InsufficientCustody(uint256 available, uint256 requested);
    error TransferFailed();
    error InvalidAmount();

    IClaimableERC20 public immutable claimableERC20;
    ExerciceSolutionToken public immutable depositToken;

    mapping(address => uint256) private _custody;

    event ClaimedOnBehalf(address indexed user, uint256 amount);
    event TokensDeposited(address indexed user, uint256 amount);
    event TokensWithdrawn(address indexed user, uint256 amount);

    constructor(address claimableERC20Address, address depositTokenAddress) {
        claimableERC20 = IClaimableERC20(claimableERC20Address);
        depositToken = ExerciceSolutionToken(depositTokenAddress);
    }

    function claimTokensOnBehalf() external override {
        uint256 claimed = claimableERC20.claimTokens();
        _custody[msg.sender] += claimed;
        depositToken.mint(msg.sender, claimed);
        emit ClaimedOnBehalf(msg.sender, claimed);
    }

    function tokensInCustody(address callerAddress) external view override returns (uint256) {
        return _custody[callerAddress];
    }

    function depositTokens(uint256 amountToDeposit) external override returns (uint256) {
        if (amountToDeposit == 0) revert InvalidAmount();
        bool ok = claimableERC20.transferFrom(msg.sender, address(this), amountToDeposit);
        if (!ok) revert TransferFailed();

        _custody[msg.sender] += amountToDeposit;
        depositToken.mint(msg.sender, amountToDeposit);
        emit TokensDeposited(msg.sender, amountToDeposit);
        return amountToDeposit;
    }

    function withdrawTokens(uint256 amountToWithdraw) external override returns (uint256) {
        if (amountToWithdraw == 0) revert InvalidAmount();
        uint256 available = _custody[msg.sender];
        if (available < amountToWithdraw) revert InsufficientCustody(available, amountToWithdraw);

        unchecked {
            _custody[msg.sender] = available - amountToWithdraw;
        }
        depositToken.burn(msg.sender, amountToWithdraw);

        bool ok = claimableERC20.transfer(msg.sender, amountToWithdraw);
        if (!ok) revert TransferFailed();

        emit TokensWithdrawn(msg.sender, amountToWithdraw);
        return amountToWithdraw;
    }

    function getERC20DepositAddress() external view override returns (address) {
        return address(depositToken);
    }
}
