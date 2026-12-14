// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title WETH (Wrapped Ether)
 * @notice 1:1 ETH-backed ERC-20 wrapper with deposit, automatic receive wrapping, and reentrancy-protected withdrawal.
 */
contract WETH is ERC20, ReentrancyGuard {
    /// @notice Emitted when ETH is deposited and WETH is minted.
    event Deposit(address indexed account, uint256 amount);

    /// @notice Emitted when WETH is burned and ETH is withdrawn.
    event Withdrawal(address indexed account, uint256 amount);

    /// @notice Thrown when an ETH transfer during withdrawal fails.
    error ETHTransferFailed();

    constructor() ERC20("Wrapped Ether", "WETH") {}

    /**
     * @notice Automatically wraps ETH sent directly to the contract.
     */
    receive() external payable {
        deposit();
    }

    /**
     * @notice Deposits ETH and mints an equal amount of WETH (1:1).
     */
    function deposit() public payable {
        _mint(msg.sender, msg.value);
        emit Deposit(msg.sender, msg.value);
    }

    /**
     * @notice Burns WETH and returns an equal amount of ETH to the caller.
     * @param amount The amount of WETH to unwrap.
     */
    function withdraw(uint256 amount) external nonReentrant {
        // Checks & Effects: _burn reverts if balance < amount and updates state before external call.
        _burn(msg.sender, amount);
        emit Withdrawal(msg.sender, amount);

        // Interactions: send ETH back to the caller.
        (bool success,) = payable(msg.sender).call{value: amount}("");
        if (!success) {
            revert ETHTransferFailed();
        }
    }
}
