// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "forge-std/Test.sol";
import "../src/PaymentMandate.sol";
import "../src/MockUSD8.sol";

contract PaymentMandateTest is Test {
    MockUSD8 token;
    PaymentMandate pm;
    address owner = address(0xA11CE);
    address agent = address(0xA6E77);
    address payee = address(0xBEEF);
    address stranger = address(0xBAD);
    uint256 id;

    function setUp() public {
        token = new MockUSD8();
        pm = new PaymentMandate(address(token));
        token.mint(owner, 1_000_000000); // 1000 tUSD8
        vm.startPrank(owner);
        id = pm.createMandate(agent, 50_000000, 120_000000, block.timestamp + 7 days);
        token.approve(address(pm), 200_000000);
        pm.fund(id, 200_000000);
        vm.stopPrank();
    }

    function testHappyPath() public {
        vm.prank(agent);
        pm.pay(id, payee, 30_000000, "INV-001 hosting");
        assertEq(token.balanceOf(payee), 30_000000);
    }

    function testHappyPathState() public {
        vm.prank(agent);
        pm.pay(id, payee, 30_000000, "INV-001");
        PaymentMandate.Mandate memory m = pm.getMandate(id);
        assertEq(m.spent, 30_000000);
        assertEq(pm.availableOf(id), 170_000000);
    }

    function testPerPaymentCapExceeded() public {
        vm.prank(agent);
        vm.expectRevert(abi.encodeWithSelector(PaymentMandate.PerPaymentCapExceeded.selector, 51_000000, 50_000000));
        pm.pay(id, payee, 51_000000, "too big");
    }

    function testTotalCapExceeded() public {
        vm.startPrank(agent);
        pm.pay(id, payee, 50_000000, "a");
        pm.pay(id, payee, 50_000000, "b");
        vm.expectRevert();
        pm.pay(id, payee, 30_000000, "c exceeds total 120");
        vm.stopPrank();
    }

    function testExpired() public {
        vm.warp(block.timestamp + 8 days);
        vm.prank(agent);
        vm.expectRevert(PaymentMandate.MandateExpired.selector);
        pm.pay(id, payee, 10_000000, "late");
    }

    function testRevoked() public {
        vm.prank(owner);
        pm.revoke(id);
        vm.prank(agent);
        vm.expectRevert(PaymentMandate.MandateNotActive.selector);
        pm.pay(id, payee, 10_000000, "after revoke");
    }

    function testNonAgentCannotPay() public {
        vm.prank(stranger);
        vm.expectRevert(PaymentMandate.NotAgent.selector);
        pm.pay(id, payee, 10_000000, "stranger");
    }

    function testOwnerWithdrawUnspentAfterRevoke() public {
        vm.startPrank(agent);
        pm.pay(id, payee, 20_000000, "x");
        vm.stopPrank();
        vm.startPrank(owner);
        pm.revoke(id);
        uint256 before = token.balanceOf(owner);
        pm.withdraw(id, 180_000000);
        assertEq(token.balanceOf(owner), before + 180_000000);
        vm.stopPrank();
    }

    function testNonOwnerCannotRevoke() public {
        vm.prank(stranger);
        vm.expectRevert(PaymentMandate.NotOwner.selector);
        pm.revoke(id);
    }
}
