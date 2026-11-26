// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {TepatBayar} from "../src/TepatBayar.sol";

contract MockUSD8 {
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;
    function mint(address to, uint256 v) external { balanceOf[to] += v; }
    function approve(address s, uint256 v) external returns (bool) { allowance[msg.sender][s] = v; return true; }
    function transferFrom(address f, address t, uint256 v) external returns (bool) {
        require(allowance[f][msg.sender] >= v && balanceOf[f] >= v, "no");
        allowance[f][msg.sender] -= v; balanceOf[f] -= v; balanceOf[t] += v; return true;
    }
}

contract TepatBayarTest is Test {
    TepatBayar tp;
    MockUSD8 token;
    address merchant = makeAddr("merchant");
    address payee = makeAddr("payee");
    address payer = makeAddr("payer");
    uint64 expiry;

    function setUp() public {
        token = new MockUSD8();
        tp = new TepatBayar(address(token));
        expiry = uint64(block.timestamp + 1 days);
        token.mint(payer, 100_000000); // 100 tUSD8 (6 decimals)
        vm.prank(payee);
        tp.registerPayee("Toko Berkah");
    }

    function _invoice() internal returns (bytes32 id) {
        vm.prank(merchant);
        id = tp.createInvoice(payee, 5_000000, "Order #1", expiry);
    }

    function testPayExactAmount() public {
        bytes32 id = _invoice();
        vm.startPrank(payer);
        token.approve(address(tp), 5_000000);
        tp.payInvoice(id);
        vm.stopPrank();
        assertTrue(tp.isPaid(id));
        assertEq(token.balanceOf(payee), 5_000000);
    }

    function testDoublePayReverts() public {
        bytes32 id = _invoice();
        vm.startPrank(payer);
        token.approve(address(tp), 10_000000);
        tp.payInvoice(id);
        vm.expectRevert(TepatBayar.InvoiceNotOpen.selector);
        tp.payInvoice(id);
        vm.stopPrank();
    }

    function testPayAfterExpiryReverts() public {
        bytes32 id = _invoice();
        vm.warp(block.timestamp + 2 days);
        vm.startPrank(payer);
        token.approve(address(tp), 5_000000);
        vm.expectRevert(TepatBayar.InvoiceExpired.selector);
        tp.payInvoice(id);
        vm.stopPrank();
    }

    function testCancelByCreator() public {
        bytes32 id = _invoice();
        vm.prank(merchant);
        tp.cancelInvoice(id);
        vm.startPrank(payer);
        token.approve(address(tp), 5_000000);
        vm.expectRevert(TepatBayar.InvoiceNotOpen.selector);
        tp.payInvoice(id);
        vm.stopPrank();
    }

    function testCancelByStrangerReverts() public {
        bytes32 id = _invoice();
        vm.prank(payer);
        vm.expectRevert(TepatBayar.NotCreator.selector);
        tp.cancelInvoice(id);
    }

    function testInsufficientApprovalReverts() public {
        bytes32 id = _invoice();
        vm.startPrank(payer);
        token.approve(address(tp), 1_000000); // less than invoice amount
        vm.expectRevert();
        tp.payInvoice(id);
        vm.stopPrank();
        assertFalse(tp.isPaid(id));
    }

    function testRegisterPayee() public {
        assertTrue(tp.isPayeeRegistered(payee));
        assertFalse(tp.isPayeeRegistered(payer));
    }

    function testZeroAmountReverts() public {
        vm.prank(merchant);
        vm.expectRevert(TepatBayar.ZeroAmount.selector);
        tp.createInvoice(payee, 0, "x", expiry);
    }
}
