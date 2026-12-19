# ERC20 102 (Foundry)

Complete Foundry implementation of the **ERC20 102** workshop (aligned with `Elli610/Blockchain-101` on Sepolia), covering `approve`/`transferFrom`, claiming on behalf of users, custody tracking, and a mintable/burnable wrapper receipt ERC-20 (`ExerciceSolutionToken`).

## Build & Test

```shell
forge build
forge test -vv
```

## Key Contracts

- `src/ExerciceSolutionToken.sol` — Mintable & burnable wrapper ERC-20 (`setMinter`, `mint`, `burn`, `isMinter`)
- `src/ExerciceSolution.sol` — Implements `IExerciceSolution` (`claimTokensOnBehalf`, `tokensInCustody`, `depositTokens`, `withdrawTokens`, `getERC20DepositAddress`)
- `test/ExerciceSolution102.t.sol` — Full `ex1`–`ex9` Evaluator verification (**20/20 TD points**), access control checks, and deposit/withdraw fuzz test
- `script/DeployERC20102.s.sol` — Deploys both contracts and grants mint permissions

## Official Sepolia TD Addresses (`Elli610/Blockchain-101`)

- `TDToken`: `0xeaD7680f5Bdb0aAa450399E8F49d4Efb9040Da08`
- `ClaimableToken`: `0xD829b447AbABDb689C1F6DC81CCe3d29b37c5992`
- `Evaluator`: `0x822aF04084720Ade89E34e316c169435bBA9C886`

> Note: On `Elli610`'s `Evaluator`, use the American spellings `submitExercise`, `ex4_approvedExerciseSolution`, and `ex5_revokedExerciseSolution` (vs. `Exercice` in the legacy `l-henri` mock). `ExerciceSolutionToken` implements both `burn(uint256)` (caller self-burn, matching `Elli610`'s `IERC20Mintable`) and `burn(address,uint256)` (minter burn).

<details>
<summary>Legacy <code>l-henri/erc20-102</code> addresses</summary>

- `TDToken`: `0xb79a94500EE323f15d76fF963CcE27cA3C9e32DF`
- `ClaimableToken`: `0xE70AE39bDaB3c3Df5225E03032D31301E2E71B6b`
- `Evaluator`: `0x16F3F705825294A55d40D3D34BAF9F91722d6143`
</details>
