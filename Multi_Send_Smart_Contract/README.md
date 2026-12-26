# 💸 Multi-Send Smart Contract

<p align="center"><img src="assets/flow.svg" alt="Ether split between three addresses" width="800"></p>

Send Ether once and split it equally between many addresses.

## ✨ Safety checks

- Rejects an empty list, a zero address, or too little Ether.
- Checks every transfer. If one fails, the whole transaction is undone.
- Returns any remainder to the sender.
- Very long lists can exceed the block gas limit, so send in smaller batches.

## 🧪 Test in Remix

1. Open https://remix.ethereum.org, create `MultiSend.sol` and paste the contract.
2. Compile with `0.8.24`.
3. In **Deploy & Run**, choose a Remix VM, select the first account and click **Deploy**.
4. Set **Value** to `3` and the unit to **Ether**.
5. In `multiSend`, paste this and click the button:

```
["0xAb8483F64d9C6d1EcF9b849Ae677dD3315835cb2","0x4B20993Bc481177ec7E8f571ceCaE8A9e22C02db","0x78731D3Ca6b7E34aC0F824c42a7cC18A495cabaB"]
```

6. Open the account list. Each of the three addresses should have 1 ETH more, and the sender about 3 ETH less (plus gas).
7. Error test: set Value to `0` and call again. It should fail with `Not enough Ether`.

## 💻 Automated tests

```bash
npm install
npm test
```
