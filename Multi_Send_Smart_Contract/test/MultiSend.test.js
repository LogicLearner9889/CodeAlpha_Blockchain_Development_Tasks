const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("MultiSend", function () {
  let ms, sender, a, b, c;
  const eth = ethers.parseEther;

  beforeEach(async function () {
    [sender, a, b, c] = await ethers.getSigners();
    ms = await ethers.deployContract("MultiSend");
  });

  it("splits Ether equally", async function () {
    await expect(ms.multiSend([a.address, b.address, c.address], { value: eth("3") }))
      .to.changeEtherBalances([sender, a, b, c], [eth("-3"), eth("1"), eth("1"), eth("1")]);
  });

  it("refunds the remainder", async function () {
    await expect(ms.multiSend([a.address, b.address, c.address], { value: 10n }))
      .to.changeEtherBalances([sender, a, b, c, ms], [-9n, 3n, 3n, 3n, 0n]);
  });

  it("rejects bad input", async function () {
    await expect(ms.multiSend([], { value: 1n })).to.be.revertedWith("No recipients");
    await expect(ms.multiSend([a.address, b.address], { value: 1n }))
      .to.be.revertedWith("Not enough Ether");
    await expect(ms.multiSend([ethers.ZeroAddress], { value: 1n }))
      .to.be.revertedWith("Zero address");
  });

  it("reverts everything if one transfer fails", async function () {
    const bad = await ethers.deployContract("Rejector");
    const before = await ethers.provider.getBalance(a.address);
    await expect(ms.multiSend([a.address, await bad.getAddress()], { value: eth("2") }))
      .to.be.revertedWith("Transfer failed");
    expect(await ethers.provider.getBalance(a.address)).to.equal(before);
  });
});
