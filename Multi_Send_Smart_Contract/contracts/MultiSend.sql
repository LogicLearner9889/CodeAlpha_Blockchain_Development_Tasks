// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @title MultiSend
/// @notice Splits the Ether sent with a call equally between a list of addresses.
contract MultiSend {
    event Sent(address indexed to, uint256 amount);

    function multiSend(address payable[] calldata recipients) external payable {
        uint256 count = recipients.length;
        require(count > 0, "No recipients");

        uint256 share = msg.value / count;
        require(share > 0, "Not enough Ether");

        for (uint256 i = 0; i < count; i++) {
            require(recipients[i] != address(0), "Zero address");

            (bool ok, ) = recipients[i].call{value: share}("");
            require(ok, "Transfer failed"); // reverts every transfer

            emit Sent(recipients[i], share);
        }

        // Return the few wei that could not be divided equally
        uint256 remainder = msg.value - share * count;
        if (remainder > 0) {
            (bool refunded, ) = payable(msg.sender).call{value: remainder}("");
            require(refunded, "Refund failed");
        }
    }
}
