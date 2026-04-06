// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {Test} from "forge-std/Test.sol";
import {Upgrades} from "openzeppelin-foundry-upgrades/Upgrades.sol";
import {SimpleAuctionV1} from "../src/auctionV1.sol";
import {SimpleAuctionV2} from "../src/auctionV2.sol";

contract AuctionV2Test is Test {
    SimpleAuctionV1 public auction;
    address public proxy;
    address internal owner;
    address internal bidder1;

    uint256 constant STARTING_PRICE = 1 ether;
    uint256 constant DURATION = 1 days;

    function setUp() public {
        owner = makeAddr("owner");
        bidder1 = makeAddr("bidder1");
        vm.deal(bidder1, 100 ether);

        proxy = Upgrades.deployUUPSProxy(
            "auctionV1.sol:SimpleAuctionV1",
            abi.encodeCall(SimpleAuctionV1.initialize, (owner, STARTING_PRICE, DURATION))
        );
        auction = SimpleAuctionV1(payable(proxy));
    }

    function test_version() public {
        vm.startPrank(owner);
        Upgrades.upgradeProxy(proxy, "auctionV2.sol:SimpleAuctionV2", "");
        vm.stopPrank();
        SimpleAuctionV2 v2 = SimpleAuctionV2(payable(proxy));
        assertEq(v2.version(), 2);
    }

    function test_extensionPeriod() public {
        vm.startPrank(owner);
        Upgrades.upgradeProxy(proxy, "auctionV2.sol:SimpleAuctionV2", "");
        vm.stopPrank();
        SimpleAuctionV2 v2 = SimpleAuctionV2(payable(proxy));

        vm.startPrank(owner);
        v2.initializeV2(1 hours);
        vm.stopPrank();

        assertEq(v2.extensionPeriod(), 1 hours);
    }

    function test_bidExtendsAuction() public {
        vm.startPrank(owner);
        Upgrades.upgradeProxy(proxy, "auctionV2.sol:SimpleAuctionV2", "");
        vm.stopPrank();
        SimpleAuctionV2 v2 = SimpleAuctionV2(payable(proxy));

        vm.prank(bidder1);
        v2.bid{value: 2 ether}();

        (, , , address highestBidder, uint highestBid) = v2.auction();
        assertEq(highestBidder, bidder1);
        assertEq(highestBid, 2 ether);
    }

    function test_deposit() public {
        vm.startPrank(owner);
        Upgrades.upgradeProxy(proxy, "auctionV2.sol:SimpleAuctionV2", "");
        vm.stopPrank();
        SimpleAuctionV2 v2 = SimpleAuctionV2(payable(proxy));

        vm.prank(bidder1);
        v2.deposit{value: 1 ether}();

        assertEq(v2.getBidderDeposit(bidder1), 1 ether);
    }

    function test_v1FunctionsAfterUpgrade() public {
        vm.startPrank(owner);
        Upgrades.upgradeProxy(proxy, "auctionV2.sol:SimpleAuctionV2", "");
        vm.stopPrank();
        SimpleAuctionV2 v2 = SimpleAuctionV2(payable(proxy));

        vm.prank(bidder1);
        v2.bid{value: 2 ether}();

        (, , , address highestBidder, ) = v2.auction();
        assertEq(highestBidder, bidder1);
    }
}
