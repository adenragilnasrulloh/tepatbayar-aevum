# TepatBayar — Invoice & Payee Check on Aevum

Check who you're paying before you sign — tUSD8 invoices on Aevum with on-chain payee confirmation, exact-amount payment, and explorer-verifiable receipts.

Built for Aevum Builder Challenge #1 (QDay) on Aevum Testnet (chain 44005).

## Problem
Stablecoin payments to a wrong address or a faked invoice cannot be pulled back. Payers need to verify the payee before signing, and merchants need proof that a specific invoice was paid in full.

## Flow
1. Register payee (name → address) in the TepatBayar registry contract.
2. Merchant creates an invoice: payee, amount (tUSD8, 6 decimals), memo, expiry.
3. Payer opens the invoice and sees a Confirmation of Payee screen: payee name, address, amount, memo, expiry, and registration status.
4. Payer pays the exact amount. The contract rejects wrong amounts, expired/cancelled invoices, and double payment. Funds go directly to the payee (non-custodial).
5. Invoice becomes Paid with an on-chain receipt event and explorer link. Merchants can cancel unpaid invoices.

## Tech
- Solidity (Shanghai EVM), Foundry
- viem / wagmi frontend (static, no backend in MVP)
- tUSD8 `0x456569838f1d43009A91ebA4263147Afd7233483` on Aevum Testnet `44005`, RPC `https://rpc-test.qday.info`, explorer `https://explorer-test.qday.info`

## Status
Work in progress for the 16 Nov – 11 Dec 2026 build window. Contract addresses, demo link, and transaction hashes will be added after testnet deployment.

## Credits
Based on Aevum Starter Kit (MIT, PQA Labs): https://github.com/qday-io/aevum-starter-kit

## License
MIT
