// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20TD} from "./ERC20TD.sol";
import {ERC20Claimable} from "./ERC20Claimable.sol";
import {IExerciceSolution} from "../../src/interfaces/IExerciceSolution.sol";
import {IERC20Mintable} from "../../src/interfaces/IERC20Mintable.sol";

/// @notice Local test copy of `l-henri/erc20-102`'s `Evaluator.sol`.
contract Evaluator {
    mapping(address => bool) public teachers;
    ERC20TD public TDERC20;
    ERC20Claimable public claimableERC20;

    mapping(address => mapping(uint256 => bool)) public exerciceProgression;
    mapping(address => IExerciceSolution) public studentExerciceSolution;
    mapping(address => bool) public hasBeenPaired;

    event constructedCorrectly(address erc20Address, address claimableERC20Address);

    constructor(ERC20TD _TDERC20, ERC20Claimable _claimableERC20) {
        TDERC20 = _TDERC20;
        claimableERC20 = _claimableERC20;
        emit constructedCorrectly(address(TDERC20), address(claimableERC20));
    }

    fallback() external payable {}
    receive() external payable {}

    function ex1_claimedPoints() public {
        require(claimableERC20.balanceOf(msg.sender) > 0, "Sender has no tokens");

        if (!exerciceProgression[msg.sender][1]) {
            exerciceProgression[msg.sender][1] = true;
            TDERC20.distributeTokens(msg.sender, 1);
            TDERC20.distributeTokens(msg.sender, 1);
            TDERC20.distributeTokens(msg.sender, 1);
            TDERC20.distributeTokens(msg.sender, 2);
        }
    }

    function ex2_claimedFromContract() public {
        require(exerciceProgression[msg.sender][0], "No solution submitted");

        uint256 solutionInitBalance = claimableERC20.balanceOf(address(studentExerciceSolution[msg.sender]));
        studentExerciceSolution[msg.sender].claimTokensOnBehalf();
        uint256 solutionEndBalance = claimableERC20.balanceOf(address(studentExerciceSolution[msg.sender]));
        require(
            solutionEndBalance - solutionInitBalance == claimableERC20.distributedAmount(),
            "No claimable tokens minted to ExerciceSolution"
        );

        studentExerciceSolution[msg.sender].claimTokensOnBehalf();
        require(
            studentExerciceSolution[msg.sender].tokensInCustody(address(this)) == 2 * claimableERC20.distributedAmount(),
            "Balance of sender not kept in ExerciceSolution"
        );

        if (!exerciceProgression[msg.sender][2]) {
            exerciceProgression[msg.sender][2] = true;
            TDERC20.distributeTokens(msg.sender, 2);
        }
    }

    function ex3_withdrawFromContract() public {
        require(exerciceProgression[msg.sender][0], "No solution submitted");

        uint256 solutionInitBalance = claimableERC20.balanceOf(address(studentExerciceSolution[msg.sender]));
        uint256 selfInitBalance = claimableERC20.balanceOf(address(this));
        uint256 amountToWithdraw = studentExerciceSolution[msg.sender].tokensInCustody(address(this));

        studentExerciceSolution[msg.sender].withdrawTokens(amountToWithdraw);

        uint256 solutionEndBalance = claimableERC20.balanceOf(address(studentExerciceSolution[msg.sender]));
        uint256 selfEndBalance = claimableERC20.balanceOf(address(this));
        uint256 amountLeft = studentExerciceSolution[msg.sender].tokensInCustody(address(this));

        require(solutionInitBalance - solutionEndBalance == amountToWithdraw, "Incorrect solution balance");
        require(selfEndBalance - selfInitBalance == amountToWithdraw, "Incorrect evaluator balance");
        require(amountLeft == 0, "Tokens left held by ExerciceSolution");

        if (!exerciceProgression[msg.sender][3]) {
            exerciceProgression[msg.sender][3] = true;
            TDERC20.distributeTokens(msg.sender, 2);
        }
    }

    function ex4_approvedExerciceSolution() public {
        require(exerciceProgression[msg.sender][0], "No solution submitted");
        require(
            claimableERC20.allowance(msg.sender, address(studentExerciceSolution[msg.sender])) > 0,
            "ExerciceSolution not allowed to spend msg.sender tokens"
        );

        if (!exerciceProgression[msg.sender][4]) {
            exerciceProgression[msg.sender][4] = true;
            TDERC20.distributeTokens(msg.sender, 1);
        }
    }

    function ex5_revokedExerciceSolution() public {
        require(exerciceProgression[msg.sender][0], "No solution submitted");
        require(
            claimableERC20.allowance(msg.sender, address(studentExerciceSolution[msg.sender])) == 0,
            "ExerciceSolution still allowed to spend msg.sender tokens"
        );

        if (!exerciceProgression[msg.sender][5]) {
            exerciceProgression[msg.sender][5] = true;
            TDERC20.distributeTokens(msg.sender, 1);
        }
    }

    function ex6_depositTokens() public {
        require(exerciceProgression[msg.sender][0], "No solution submitted");

        uint256 amountToDeposit = 100;
        uint256 solutionInitBalance = claimableERC20.balanceOf(address(studentExerciceSolution[msg.sender]));
        uint256 selfInitBalance = claimableERC20.balanceOf(address(this));
        uint256 amountDeposited = studentExerciceSolution[msg.sender].tokensInCustody(address(this));
        require(selfInitBalance >= amountToDeposit, "Evaluator does not hold enough tokens");

        claimableERC20.increaseAllowance(address(studentExerciceSolution[msg.sender]), amountToDeposit);
        studentExerciceSolution[msg.sender].depositTokens(amountToDeposit);

        uint256 solutionEndBalance = claimableERC20.balanceOf(address(studentExerciceSolution[msg.sender]));
        uint256 selfEndBalance = claimableERC20.balanceOf(address(this));
        uint256 amountLeft = studentExerciceSolution[msg.sender].tokensInCustody(address(this));

        require(solutionEndBalance - solutionInitBalance == amountToDeposit, "Incorrect solution balance");
        require(selfInitBalance - selfEndBalance == amountToDeposit, "Incorrect evaluator balance");
        require(amountLeft - amountDeposited == amountToDeposit, "Custody not credited");

        if (!exerciceProgression[msg.sender][6]) {
            exerciceProgression[msg.sender][6] = true;
            TDERC20.distributeTokens(msg.sender, 2);
        }
    }

    function ex7_createERC20() public {
        require(exerciceProgression[msg.sender][0], "No solution submitted");

        address exerciceSolutionERC20 = studentExerciceSolution[msg.sender].getERC20DepositAddress();
        IERC20Mintable depositERC20 = IERC20Mintable(exerciceSolutionERC20);

        require(depositERC20.isMinter(address(studentExerciceSolution[msg.sender])), "ExerciceSolution is not minter");
        require(!depositERC20.isMinter(address(this)), "Evaluator is minter");

        bool wasMintAccepted = false;
        try depositERC20.mint(address(this), 10000) {
            wasMintAccepted = true;
        } catch {
            wasMintAccepted = false;
        }
        require(!wasMintAccepted, "Evaluator was able to mint");

        if (!exerciceProgression[msg.sender][7]) {
            exerciceProgression[msg.sender][7] = true;
            TDERC20.distributeTokens(msg.sender, 2);
        }
    }

    function ex8_depositAndMint() public {
        require(exerciceProgression[msg.sender][0], "No solution submitted");

        uint256 amountToDeposit = 100;
        uint256 solutionInitBalance = claimableERC20.balanceOf(address(studentExerciceSolution[msg.sender]));
        uint256 selfInitBalance = claimableERC20.balanceOf(address(this));
        IERC20Mintable depositERC20 = IERC20Mintable(studentExerciceSolution[msg.sender].getERC20DepositAddress());
        uint256 amountDeposited = depositERC20.balanceOf(address(this));
        uint256 initWrappedTotalSupply = depositERC20.totalSupply();
        require(selfInitBalance >= amountToDeposit, "Evaluator does not hold enough tokens");

        claimableERC20.increaseAllowance(address(studentExerciceSolution[msg.sender]), amountToDeposit);
        studentExerciceSolution[msg.sender].depositTokens(amountToDeposit);

        uint256 solutionEndBalance = claimableERC20.balanceOf(address(studentExerciceSolution[msg.sender]));
        uint256 selfEndBalance = claimableERC20.balanceOf(address(this));
        uint256 amountLeft = depositERC20.balanceOf(address(this));
        uint256 endWrappedTotalSupply = depositERC20.totalSupply();

        require(solutionEndBalance - solutionInitBalance == amountToDeposit, "Incorrect solution balance");
        require(selfInitBalance - selfEndBalance == amountToDeposit, "Incorrect evaluator balance");
        require(amountLeft - amountDeposited == amountToDeposit, "Wrapped balance not credited");
        require(endWrappedTotalSupply - initWrappedTotalSupply == amountToDeposit, "Wrapped supply not minted");

        if (!exerciceProgression[msg.sender][8]) {
            exerciceProgression[msg.sender][8] = true;
            TDERC20.distributeTokens(msg.sender, 2);
        }
    }

    function ex9_withdrawAndBurn() public {
        require(exerciceProgression[msg.sender][0], "No solution submitted");

        uint256 solutionInitBalance = claimableERC20.balanceOf(address(studentExerciceSolution[msg.sender]));
        uint256 selfInitBalance = claimableERC20.balanceOf(address(this));
        IERC20Mintable depositERC20 = IERC20Mintable(studentExerciceSolution[msg.sender].getERC20DepositAddress());
        uint256 amountToWithdraw = depositERC20.balanceOf(address(this));
        uint256 initWrappedTotalSupply = depositERC20.totalSupply();

        studentExerciceSolution[msg.sender].withdrawTokens(amountToWithdraw);

        uint256 solutionEndBalance = claimableERC20.balanceOf(address(studentExerciceSolution[msg.sender]));
        uint256 selfEndBalance = claimableERC20.balanceOf(address(this));
        uint256 amountLeft = depositERC20.balanceOf(address(this));
        uint256 endWrappedTotalSupply = depositERC20.totalSupply();

        require(solutionInitBalance - solutionEndBalance == amountToWithdraw, "Incorrect solution balance");
        require(selfEndBalance - selfInitBalance == amountToWithdraw, "Incorrect evaluator balance");
        require(amountLeft == 0, "Tokens still credited");
        require(initWrappedTotalSupply - endWrappedTotalSupply == amountToWithdraw, "Wrapped supply not burned");

        if (!exerciceProgression[msg.sender][9]) {
            exerciceProgression[msg.sender][9] = true;
            TDERC20.distributeTokens(msg.sender, 2);
        }
    }

    function submitExercice(IExerciceSolution studentExercice) public {
        require(!hasBeenPaired[address(studentExercice)]);
        studentExerciceSolution[msg.sender] = studentExercice;
        hasBeenPaired[address(studentExercice)] = true;

        if (!exerciceProgression[msg.sender][0]) {
            exerciceProgression[msg.sender][0] = true;
            TDERC20.distributeTokens(msg.sender, 1);
        }
    }
}
