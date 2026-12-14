# Wrapped Ethereum (WETH)

A Foundry implementation of **Wrapped Ether (WETH)** providing a 1:1 ETH-backed ERC-20 token (`Wrapped Ether`, `WETH`, 18 decimals) built with OpenZeppelin `ERC20` and `ReentrancyGuard`.

## Contracts

- `src/WETH.sol` — ERC-20 compatible WETH contract with `deposit()`, automatic `receive()` wrapping, and reentrancy-protected `withdraw(uint256)`.
- `script/DeployWETH.s.sol` — Deployment script for `WETH`.
- `test/WETH.t.sol` — Foundry test suite covering deposits, direct ETH transfers, full/partial withdrawals, insufficient balance reverts, `transfer`, and `approve`/`transferFrom`.

## Commands

```bash
forge fmt --check
forge build
forge test -vv
```

## Sepolia Deployment

```bash
forge script script/DeployWETH.s.sol:DeployWETH --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast --verify
```
