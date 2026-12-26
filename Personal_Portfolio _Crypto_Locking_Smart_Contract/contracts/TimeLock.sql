// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

interface IERC20 {
    function balanceOf(address account) external view returns (uint256);
}

/// @title TimeLock
/// @notice Lock Ether or ERC-20 tokens until a chosen time.
contract TimeLock {
    struct Deposit {
        uint256 amount;
        uint256 unlockTime;
    }

    address public constant ETH = address(0);
    uint256 public constant MAX_LOCK = 3650 days;

    // user => token (address(0) means Ether) => deposit
    mapping(address => mapping(address => Deposit)) public deposits;
    bool private locked;

    event Deposited(address indexed user, address indexed token, uint256 amount, uint256 unlockTime);
    event Withdrawn(address indexed user, address indexed token, uint256 amount);

    modifier noReentry() {
        require(!locked, "Reentrancy");
        locked = true;
        _;
        locked = false;
    }

    function depositEther(uint256 lockSeconds) external payable noReentry {
        _record(ETH, msg.value, lockSeconds);
    }

    /// @notice Call approve() on the token first.
    function depositToken(address token, uint256 amount, uint256 lockSeconds) external noReentry {
        require(token.code.length > 0, "Not a token");
        uint256 before = IERC20(token).balanceOf(address(this));
        _callToken(token, abi.encodeWithSignature(
            "transferFrom(address,address,uint256)", msg.sender, address(this), amount));
        // Record what actually arrived (some tokens charge a fee)
        _record(token, IERC20(token).balanceOf(address(this)) - before, lockSeconds);
    }

    /// @notice Withdraw everything for one asset. Use address(0) for Ether.
    function withdraw(address token) external noReentry {
        Deposit memory d = deposits[msg.sender][token];
        require(d.amount > 0, "Nothing to withdraw");
        require(block.timestamp >= d.unlockTime, "Still locked");

        delete deposits[msg.sender][token]; // update state before sending

        if (token == ETH) {
            (bool ok, ) = payable(msg.sender).call{value: d.amount}("");
            require(ok, "Transfer failed");
        } else {
            _callToken(token, abi.encodeWithSignature(
                "transfer(address,uint256)", msg.sender, d.amount));
        }
        emit Withdrawn(msg.sender, token, d.amount);
    }

    function timeLeft(address user, address token) external view returns (uint256) {
        uint256 end = deposits[user][token].unlockTime;
        return block.timestamp >= end ? 0 : end - block.timestamp;
    }

    /// @dev Topping up adds to the balance. The unlock time can only move later.
    function _record(address token, uint256 amount, uint256 lockSeconds) private {
        require(amount > 0, "Zero amount");
        require(lockSeconds > 0 && lockSeconds <= MAX_LOCK, "Bad lock time");

        Deposit storage d = deposits[msg.sender][token];
        d.amount += amount;
        uint256 newUnlock = block.timestamp + lockSeconds;
        if (newUnlock > d.unlockTime) d.unlockTime = newUnlock;

        emit Deposited(msg.sender, token, amount, d.unlockTime);
    }

    /// @dev Works with tokens that return true and tokens that return nothing.
    function _callToken(address token, bytes memory data) private {
        (bool ok, bytes memory result) = token.call(data);
        require(ok && (result.length == 0 || abi.decode(result, (bool))), "Token transfer failed");
    }
}
