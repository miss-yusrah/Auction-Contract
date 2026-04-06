// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {SimpleAuctionV1} from "./auctionV1.sol";

/// @custom:oz-upgrades-from SimpleAuctionV1
contract SimpleAuctionV2 is SimpleAuctionV1 {
    uint256 public extensionPeriod;
    mapping(address => uint256) public bidderDeposits;

    event AuctionExtended(uint256 newEndTime);
    event DepositMade(address indexed bidder, uint256 amount);

    function version() external pure returns (uint256) {
        return 2;
    }

    function initializeV2(uint256 _extensionPeriod) external {
        extensionPeriod = _extensionPeriod;
    }

    function deposit() external payable {
        require(msg.value > 0, "Deposit must be greater than zero");
        bidderDeposits[msg.sender] += msg.value;
        emit DepositMade(msg.sender, msg.value);
    }

    function getBidderDeposit(address bidder) external view returns (uint256) {
        return bidderDeposits[bidder];
    }
}
