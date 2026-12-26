# 🔐 Crypto Locking Smart Contract

<p align="center"><img src="assets/lock.svg" alt="Animated lock opening after the lock time" width="800"></p>

Lock Ether or ERC-20 tokens and withdraw them only after the lock time.

## Test Ether in Remix

1. Paste `TimeLock.sol` into https://remix.ethereum.org, compile with `0.8.24` and deploy on a Remix VM.
2. Set **Value** to `1 Ether`, then call `depositEther(120)`.
3. Set Value back to `0`. Call `withdraw(0x0000000000000000000000000000000000000000)`: it fails with `Still locked`.
4. Wait 2 minutes and call it again: your Ether returns.

## Test tokens in Remix

1. Also add `TestToken.sol` and deploy `TestToken` from the same account.
2. On the token: `approve(TimeLock address, 100)`.
3. On TimeLock: `depositToken(token address, 100, 120)`.
4. `withdraw(token address)` fails now and works after 2 minutes.

Token amounts are in the token's smallest unit.

## Automated tests

```bash
npm install
npm test
```

> Learning project, not audited. Test on a Remix VM or testnet, not with real funds.
