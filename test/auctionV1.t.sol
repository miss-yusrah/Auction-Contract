// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {Test, console} from "forge-std/Test.sol";
import {Upgrades} from "openzeppelin-foundry-upgrades/Upgrades.sol";
import {SimpleAuctionV1} from "../src/auctionV1.sol";

contract AuctionV1Test is Test {
    SimpleAuctionV1 public auction;
    address internal owner;
    address internal bidder1;
    address internal bidder2;

    uint256 constant STARTING_PRICE = 1 ether;
    uint256 constant DURATION = 1 days;

    function setUp() public {
        owner = makeAddr("owner");
        bidder1 = makeAddr("bidder1");
        bidder2 = makeAddr("bidder2");

        vm.deal(bidder1, 100 ether);
        vm.deal(bidder2, 100 ether);

        address proxy = Upgrades.deployUUPSProxy(
            "auctionV1.sol:SimpleAuctionV1",
            abi.encodeCall(SimpleAuctionV1.initialize, (owner, STARTING_PRICE, DURATION))
        );
        auction = SimpleAuctionV1(payable(proxy));
    }

    function test_initialized() public view {
        (address payable auctionOwner, uint startingPrice, , , uint highestBid) = auction.auction();
        assertEq(auctionOwner, owner);
        assertEq(startingPrice, STARTING_PRICE);
        assertEq(highestBid, STARTING_PRICE);
        assertTrue(auction.state() == SimpleAuctionV1.AuctionState.Ongoing);
    }

    function test_bid() public {
        vm.prank(bidder1);
        auction.bid{value: 2 ether}();

        (, , , address highestBidder, uint highestBid) = auction.auction();
        assertEq(highestBidder, bidder1);
        assertEq(highestBid, 2 ether);
    }

    function test_bidRevertsTooLow() public {
        vm.prank(bidder1);
        vm.expectRevert("Bid too low");
        auction.bid{value: 0.5 ether}();
    }

    function test_bidRevertsOwner() public {
        uint256 balanceBefore = owner.balance;
        vm.startPrank(owner);
        (bool success, ) = address(auction).call{value: 2 ether}(abi.encodeWithSignature("bid()"));
        vm.stopPrank();
        assertFalse(success);
    }

    function test_bidRevertsEnded() public {
        vm.warp(block.timestamp + DURATION + 1);

        vm.prank(bidder1);
        vm.expectRevert("Auction already ended");
        auction.bid{value: 2 ether}();
    }

    function test_withdrawRefund() public {
        vm.prank(bidder1);
        auction.bid{value: 2 ether}();

        vm.prank(bidder2);
        auction.bid{value: 3 ether}();

        uint256 balanceBefore = bidder1.balance;

        vm.prank(bidder1);
        auction.withdrawRefund();

        assertEq(bidder1.balance, balanceBefore + 2 ether);
    }

    function test_endAuction() public {
        vm.prank(bidder1);
        auction.bid{value: 2 ether}();

        vm.warp(block.timestamp + DURATION + 1);

        uint256 ownerBalanceBefore = owner.balance;

        vm.prank(owner);
        auction.endAuction();

        assertTrue(auction.state() == SimpleAuctionV1.AuctionState.Ended);
        assertEq(owner.balance, ownerBalanceBefore + 2 ether);
    }

    function test_endAuctionNoBids() public {
        vm.warp(block.timestamp + DURATION + 1);

        vm.prank(owner);
        auction.endAuction();

        assertTrue(auction.state() == SimpleAuctionV1.AuctionState.Ended);
    }
}
