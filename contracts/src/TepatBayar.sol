// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title TepatBayar — Invoice & Payee Check on Aevum
/// @notice Non-custodial tUSD8 invoices with on-chain payee confirmation.
///         Payers verify the payee before signing; the contract enforces the
///         exact invoice amount and rejects expired, cancelled, or already
///         paid invoices. Funds move payer -> payee directly.
/// @dev Aevum Testnet (chain 44005) is Shanghai EVM only: no Cancun opcodes.
///      Based on patterns from Aevum Starter Kit (MIT, PQA Labs).

interface IERC20 {
    function transferFrom(address from, address to, uint256 value) external returns (bool);
}

contract TepatBayar {
    enum Status { None, Open, Paid, Cancelled }

    struct Invoice {
        address creator;
        address payee;
        uint256 amount; // tUSD8, 6 decimals
        uint64 expiry;
        bytes32 memoHash;
        Status status;
    }

    IERC20 public immutable token;
    uint256 private _nonce;

    mapping(address => string) public payeeName; // payee registry: address -> display name
    mapping(bytes32 => Invoice) public invoices;

    event PayeeRegistered(address indexed payee, string name);
    event InvoiceCreated(bytes32 indexed invoiceId, address indexed creator, address indexed payee, uint256 amount, uint64 expiry, bytes32 memoHash);
    event InvoicePaid(bytes32 indexed invoiceId, address indexed payer, address indexed payee, uint256 amount);
    event InvoiceCancelled(bytes32 indexed invoiceId, address indexed creator);

    error ZeroAddress();
    error ZeroAmount();
    error BadExpiry();
    error InvoiceMissing();
    error InvoiceNotOpen();
    error InvoiceExpired();
    error WrongAmount();
    error NotCreator();
    error TransferFailed();

    constructor(address token_) {
        if (token_ == address(0)) revert ZeroAddress();
        token = IERC20(token_);
    }

    /// @notice Register (or update) the display name for your own address.
    function registerPayee(string calldata name) external {
        payeeName[msg.sender] = name;
        emit PayeeRegistered(msg.sender, name);
    }

    /// @notice Create an invoice. The id is unguessable (creator + nonce + block entropy).
    function createInvoice(address payee, uint256 amount, string calldata memo, uint64 expiry)
        external
        returns (bytes32 invoiceId)
    {
        if (payee == address(0)) revert ZeroAddress();
        if (amount == 0) revert ZeroAmount();
        if (expiry <= block.timestamp) revert BadExpiry();

        bytes32 memoHash = keccak256(bytes(memo));
        invoiceId = keccak256(abi.encode(msg.sender, payee, amount, memoHash, expiry, _nonce++, block.prevrandao, block.timestamp));
        invoices[invoiceId] = Invoice({
            creator: msg.sender,
            payee: payee,
            amount: amount,
            expiry: expiry,
            memoHash: memoHash,
            status: Status.Open
        });
        emit InvoiceCreated(invoiceId, msg.sender, payee, amount, expiry, memoHash);
    }

    /// @notice Pay an invoice in full. Payer must approve this contract first.
    /// @dev Exact-amount enforcement: never rely on isPaid alone.
    function payInvoice(bytes32 invoiceId) external {
        Invoice storage inv = invoices[invoiceId];
        if (inv.status == Status.None) revert InvoiceMissing();
        if (inv.status != Status.Open) revert InvoiceNotOpen();
        if (block.timestamp > inv.expiry) revert InvoiceExpired();

        inv.status = Status.Paid; // effects before interaction
        bool ok = token.transferFrom(msg.sender, inv.payee, inv.amount);
        if (!ok) revert TransferFailed();
        emit InvoicePaid(invoiceId, msg.sender, inv.payee, inv.amount);
    }

    /// @notice Cancel an unpaid invoice. Creator only.
    function cancelInvoice(bytes32 invoiceId) external {
        Invoice storage inv = invoices[invoiceId];
        if (inv.status == Status.None) revert InvoiceMissing();
        if (inv.creator != msg.sender) revert NotCreator();
        if (inv.status != Status.Open) revert InvoiceNotOpen();
        inv.status = Status.Cancelled;
        emit InvoiceCancelled(invoiceId, msg.sender);
    }

    function invoiceOf(bytes32 invoiceId) external view returns (Invoice memory) {
        return invoices[invoiceId];
    }

    function isPaid(bytes32 invoiceId) external view returns (bool) {
        return invoices[invoiceId].status == Status.Paid;
    }

    function isPayeeRegistered(address payee) external view returns (bool) {
        return bytes(payeeName[payee]).length > 0;
    }
}
