// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {ERC20TD} from "./mocks/ERC20TD.sol";
import {ERC20Claimable} from "./mocks/ERC20Claimable.sol";
import {Evaluator} from "./mocks/Evaluator.sol";
import {ExerciceSolutionToken} from "../src/ExerciceSolutionToken.sol";
import {ExerciceSolution} from "../src/ExerciceSolution.sol";

contract ExerciceSolution102Test is Test {
    ERC20TD public tdToken;
    ERC20Claimable public claimable;
    Evaluator public evaluator;
    ExerciceSolutionToken public depositToken;
    ExerciceSolution public solution;

    address public student = makeAddr("student");
    address public alice = makeAddr("alice");

    function setUp() public {
        tdToken = new ERC20TD("TD-ERC20-102", "TD-ERC20-102", 0);
        claimable = new ERC20Claimable("Claimable", "CLM", 0);
        evaluator = new Evaluator(tdToken, claimable);
        tdToken.setTeacher(address(evaluator), true);

        vm.startPrank(student);
        depositToken = new ExerciceSolutionToken("Wrapped Claimable", "wCLM");
        solution = new ExerciceSolution(address(claimable), address(depositToken));
        depositToken.setMinter(address(solution), true);
        vm.stopPrank();
    }

    function test_FullWorkshopFlow_Ex1ToEx9() public {
        vm.startPrank(student);

        // Ex1: Manually claim tokens and record setup/claim points (5 pts)
        claimable.claimTokens();
        evaluator.ex1_claimedPoints();
        assertEq(tdToken.balanceOf(student), 5 * 1e18);

        // Submit solution (1 pt)
        evaluator.submitExercice(solution);
        assertEq(tdToken.balanceOf(student), 6 * 1e18);

        // Ex2: Claim tokens from contract (2 pts)
        evaluator.ex2_claimedFromContract();
        assertEq(tdToken.balanceOf(student), 8 * 1e18);

        // Ex3: Withdraw tokens from contract (2 pts)
        evaluator.ex3_withdrawFromContract();
        assertEq(tdToken.balanceOf(student), 10 * 1e18);

        // Ex4: Approve ExerciceSolution (1 pt)
        claimable.approve(address(solution), 500);
        evaluator.ex4_approvedExerciceSolution();
        assertEq(tdToken.balanceOf(student), 11 * 1e18);

        // Ex5: Revoke approval (1 pt)
        claimable.approve(address(solution), 0);
        evaluator.ex5_revokedExerciceSolution();
        assertEq(tdToken.balanceOf(student), 12 * 1e18);

        // Ex6: Deposit tokens via transferFrom (2 pts)
        evaluator.ex6_depositTokens();
        assertEq(tdToken.balanceOf(student), 14 * 1e18);

        // Ex7: Verify mintable wrapper ERC-20 permissions (2 pts)
        evaluator.ex7_createERC20();
        assertEq(tdToken.balanceOf(student), 16 * 1e18);

        // Ex8: Deposit and mint wrapper ERC-20 (2 pts)
        evaluator.ex8_depositAndMint();
        assertEq(tdToken.balanceOf(student), 18 * 1e18);

        // Ex9: Withdraw and burn wrapper ERC-20 (2 pts)
        evaluator.ex9_withdrawAndBurn();
        assertEq(tdToken.balanceOf(student), 20 * 1e18);

        for (uint256 i = 0; i <= 9; i++) {
            assertTrue(evaluator.exerciceProgression(student, i));
        }

        vm.stopPrank();
    }

    function test_AccessControlAndValidation() public {
        vm.startPrank(alice);
        vm.expectRevert(ExerciceSolutionToken.OnlyOwner.selector);
        depositToken.setMinter(alice, true);

        vm.expectRevert(ExerciceSolutionToken.OnlyMinter.selector);
        depositToken.mint(alice, 10);

        vm.expectRevert(ExerciceSolutionToken.OnlyMinter.selector);
        depositToken.burn(alice, 10);

        vm.expectRevert(ExerciceSolution.InvalidAmount.selector);
        solution.depositTokens(0);

        vm.expectRevert(ExerciceSolution.InvalidAmount.selector);
        solution.withdrawTokens(0);

        vm.expectRevert(abi.encodeWithSelector(ExerciceSolution.InsufficientCustody.selector, 0, 1));
        solution.withdrawTokens(1);
        vm.stopPrank();

        vm.prank(student);
        vm.expectRevert(ExerciceSolutionToken.InvalidAddress.selector);
        depositToken.setMinter(address(0), true);
    }

    function testFuzz_DepositAndWithdrawRoundTrip(uint96 rawAmount) public {
        uint256 amount = bound(uint256(rawAmount), 1, claimable.distributedAmount());

        vm.startPrank(alice);
        claimable.claimTokens();
        claimable.approve(address(solution), amount);

        uint256 beforeClaimable = claimable.balanceOf(alice);
        solution.depositTokens(amount);
        assertEq(depositToken.balanceOf(alice), amount);
        assertEq(solution.tokensInCustody(alice), amount);
        assertEq(claimable.balanceOf(alice), beforeClaimable - amount);

        solution.withdrawTokens(amount);
        assertEq(depositToken.balanceOf(alice), 0);
        assertEq(solution.tokensInCustody(alice), 0);
        assertEq(claimable.balanceOf(alice), beforeClaimable);
        vm.stopPrank();
    }
}
