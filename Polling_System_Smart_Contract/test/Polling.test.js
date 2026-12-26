const { expect } = require("chai");
const { ethers } = require("hardhat");
const { time } = require("@nomicfoundation/hardhat-network-helpers");

describe("Polling", function () {
  let poll, a, b, c;

  beforeEach(async function () {
    [a, b, c] = await ethers.getSigners();
    poll = await ethers.deployContract("Polling");
    await poll.createPoll("Best language?", ["Solidity", "Rust"], 3600);
  });

  it("stores a poll", async function () {
    const p = await poll.getPoll(0);
    expect(p.title).to.equal("Best language?");
    expect([...p.options]).to.deep.equal(["Solidity", "Rust"]);
  });

  it("allows only one vote per address", async function () {
    await poll.vote(0, 0);
    await expect(poll.vote(0, 1)).to.be.revertedWith("Already voted");
    expect(await poll.hasVoted(0, a.address)).to.equal(true);
  });

  it("enforces the deadline", async function () {
    await expect(poll.getWinner(0)).to.be.revertedWith("Poll still active");
    await time.increase(3601);
    await expect(poll.vote(0, 0)).to.be.revertedWith("Voting has ended");
    await expect(poll.getWinner(0)).to.be.revertedWith("No votes cast");
  });

  it("returns the winner", async function () {
    await poll.vote(0, 1);
    await poll.connect(b).vote(0, 1);
    await poll.connect(c).vote(0, 0);
    await time.increase(3601);
    const r = await poll.getWinner(0);
    expect([r.winner, r.votes, r.isTie]).to.deep.equal(["Rust", 2n, false]);
  });

  it("reports a tie", async function () {
    await poll.vote(0, 0);
    await poll.connect(b).vote(0, 1);
    await time.increase(3601);
    expect((await poll.getWinner(0)).isTie).to.equal(true);
  });

  it("rejects bad input", async function () {
    await expect(poll.createPoll("x", ["one"], 60)).to.be.revertedWith("Need 2 to 10 options");
    await expect(poll.vote(0, 5)).to.be.revertedWith("Invalid option");
    await expect(poll.vote(9, 0)).to.be.revertedWith("Poll not found");
  });
});
