// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @title SimpleStorage
/// @notice Stores one integer that anyone can read, increase or decrease.
contract SimpleStorage {
    // Signed integer, so it can go below zero. "public" creates a value() getter.
    int256 public value;

    event ValueChanged(int256 newValue, address indexed changedBy);

    /// @notice Increase the stored value by 1.
    function increment() external {
        value += 1;
        emit ValueChanged(value, msg.sender);
    }

    /// @notice Decrease the stored value by 1.
    function decrement() external {
        value -= 1;
        emit ValueChanged(value, msg.sender);
    }
}
