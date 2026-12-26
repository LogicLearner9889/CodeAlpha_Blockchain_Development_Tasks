# 🗳️ Polling System Smart Contract

<p align="center"><img src="assets/poll.svg" alt="Animated poll results" width="800"></p>

## ✨ Features

- Create polls with a title, 2 to 10 options and a voting period.
- One vote per address, only before the deadline.
- Winner available only after the poll ends, with ties reported.

## 🧪 Test in Remix

1. Paste `Polling.sol` into https://remix.ethereum.org, compile with `0.8.24` and deploy on a Remix VM.
2. `createPoll`: title `Best language?`, options `["Solidity","Rust"]`, duration `120` (seconds).
3. `vote`: pollId `0`, option `0`. Calling it again fails with `Already voted`.
4. Switch accounts to cast more votes.
5. Wait 2 minutes, then call `getWinner(0)`. If it still says `Poll still active`, send any transaction (such as creating another poll) to mine a new block, and try again.

## 💻 Automated tests

```bash
npm install
npm test
```
