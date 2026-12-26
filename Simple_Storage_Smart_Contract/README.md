<p align="center"><img src="assets/banner.svg" alt="Simple Storage" width="800"></p>

A small Solidity project that stores an integer, increases or decreases it by 1, and lets anyone read it.

## 🎬 How it works

<p align="center"><img src="assets/counter.svg" alt="Counter going 0, 1, 2, 1" width="800"></p>

```mermaid
flowchart LR
    U([User]) -->|increment| C[SimpleStorage]
    U -->|decrement| C
    C -->|"value()"| U
    C -.->|ValueChanged event| L[(Blockchain log)]
```

## ✨ Features

| Function | What it does | Costs gas? |
|---|---|---|
| `value()` | Reads the stored number | No, when called from outside the chain |
| `increment()` | Adds 1 | Yes |
| `decrement()` | Subtracts 1 | Yes |

The value is an `int256`, so it can go below zero.

## 📁 Structure

```
simple-storage/
├── contracts/SimpleStorage.sol
├── scripts/deploy.js
├── test/SimpleStorage.test.js
├── assets/            # animations
├── hardhat.config.js
└── package.json
```

## 🚀 Run it

Needs Node.js (an LTS version).

```bash
npm install        # install tools
npm run compile    # compile the contract
npm test           # run the tests
npm run deploy     # deploy to a temporary chain and try it
```

To deploy to a local chain that keeps running:

```bash
npm run node            # terminal 1
npm run deploy:local    # terminal 2
```

## 🧪 Try it in Remix (no install)

1. Open https://remix.ethereum.org and create `SimpleStorage.sol`.
2. Paste the contract code.
3. **Solidity Compiler** tab: choose `0.8.24` and click **Compile**.
4. **Deploy & Run** tab: pick a Remix VM and click **Deploy**.
5. Click `value` (0), `increment`, `value` (1), `decrement`, `value` (0).

## 📜 License

MIT
