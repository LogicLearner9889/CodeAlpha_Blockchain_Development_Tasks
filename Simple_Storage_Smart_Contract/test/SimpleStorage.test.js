const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("SimpleStorage", function () {
  let storage, owner, other;

  beforeEach(async function () {
    [owner, other] = await ethers.getSigners();
    storage = await ethers.deployContract("SimpleStorage");
  });

  it("starts at 0", async function () {
    expect(await storage.value()).to.equal(0n);
  });

  it("increments by 1", async function () {
    await storage.increment();
    expect(await storage.value()).to.equal(1n);
  });

  it("decrements by 1", async function () {
    await storage.increment();
    await storage.increment();
    await storage.decrement();
    expect(await storage.value()).to.equal(1n);
  });

  it("can go below zero", async function () {
    await storage.decrement();
    expect(await storage.value()).to.equal(-1n);
  });

  it("lets any account change the value", async function () {
    await storage.connect(other).increment();
    expect(await storage.value()).to.equal(1n);
  });

  it("emits ValueChanged on each change", async function () {
    await expect(storage.increment())
      .to.emit(storage, "ValueChanged").withArgs(1n, owner.address);
    await expect(storage.decrement())
      .to.emit(storage, "ValueChanged").withArgs(0n, owner.address);
  });
});
