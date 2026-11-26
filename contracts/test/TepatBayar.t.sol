// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Draft tests — run with `forge test` after installing Foundry + forge-std.
// Mock token keeps tests independent of the live tUSD8; fork tests against
// the real tUSD8 (0x456569838f1d43009A91ebA4263147Afd7233483) come later.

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

// Test cases to implement with forge-std Test:
// 1. testPayExactAmount: create invoice 5 tUSD8, approve, pay -> Paid, payee balance +5.
// 2. testDoublePayReverts: second payInvoice reverts InvoiceNotOpen.
// 3. testPayAfterExpiryReverts: warp past expiry -> InvoiceExpired.
// 4. testCancelByCreator: cancel -> pay reverts InvoiceNotOpen.
// 5. testCancelByStrangerReverts: NotCreator.
// 6. testWrongApprovalReverts: approve less than amount -> TransferFailed / token revert.
// 7. testRegisterPayee: isPayeeRegistered true after registerPayee.
