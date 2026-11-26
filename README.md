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
Contract deployed on Aevum Testnet: [`0xf56941578014ae225B02844a4214FBc3F704893A`](https://explorer-test.qday.info/address/0xf56941578014ae225B02844a4214FBc3F704893A) (deploy tx [`0xb5bb98b8…dc50`](https://explorer-test.qday.info/tx/0xb5bb98b8f1cc671b26e46d01bce427f3ae46445a72ddb28dd7c4f549d5d5dc50), block 4181090, solc 0.8.24 Shanghai). Foundry tests: 8/8 passing. Frontend: `web/index.html` (static, viem). End-to-end flow verified on testnet (26 Nov 2026): registerPayee [`0xde5b…a15f`](https://explorer-test.qday.info/tx/0xde5b4bff682da70b0e35915ab5ae2c8ac5ecdaaf94d593559c2cd793a402a15f) → createInvoice [`0xe540…c615`](https://explorer-test.qday.info/tx/0xe5403fcf93fe88ae68aabe068d31f99ab8861a4c255656d01d669564e528c615) → approve [`0xb070…34db5`](https://explorer-test.qday.info/tx/0xb0709e0212b8309f9f2d307f627d843a9fc1ad34a5777824f2b29613ef234db5) → payInvoice [`0x54b8…7b81`](https://explorer-test.qday.info/tx/0x54b82d86892a40e64abe1246df2eaeef9aee2f732bc87260255095fdc0df7b81), invoice status Paid. Demo video and BUIDL submission in progress for the 11 Dec 2026 deadline.

## Credits
Based on Aevum Starter Kit (MIT, PQA Labs): https://github.com/qday-io/aevum-starter-kit

## License
MIT
