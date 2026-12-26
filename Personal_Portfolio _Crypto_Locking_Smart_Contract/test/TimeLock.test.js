const { expect } = require("chai");
const { ethers } = require("hardhat");
const { time } = require("@nomicfoundation/hardhat-network-helpers");

describe("TimeLock", function () {
  let lock, token, user, other;
  const ETH = ethers.ZeroAddress;
  const one = ethers.parseEther("1");

  beforeEach(async function () {
    [user, other] = await ethers.getSigners();
    lock = await ethers.deployContract("TimeLock");
    token = await ethers.deployContract("TestToken");
  });

  it("blocks early Ether withdrawal, then allows it", async function () {
    await lock.depositEther(3600, { value: one });
    await expect(lock.withdraw(ETH)).to.be.revertedWith("Still locked");
    await time.increase(3600);
    await expect(lock.withdraw(ETH)).to.changeEtherBalances([user, lock], [one, -one]);
    await expect(lock.withdraw(ETH)).to.be.revertedWith("Nothing to withdraw");
  });

  it("locks and returns tokens", async function () {
    const t = await token.getAddress();
    await token.approve(await lock.getAddress(), 100);
    await lock.depositToken(t, 100, 3600);
    await expect(lock.withdraw(t)).to.be.revertedWith("Still locked");
    await time.increase(3600);
    await lock.withdraw(t);
    expect(await token.balanceOf(user.address)).to.equal(1000n);
  });

  it("never shortens a lock on top-up", async function () {
    await lock.depositEther(3600, { value: one });
    await lock.depositEther(1, { value: one });
    expect((await lock.deposits(user.address, ETH)).amount).to.equal(one * 2n);
    await time.increase(100);
    await expect(lock.withdraw(ETH)).to.be.revertedWith("Still locked");
  });

  it("keeps users separate and rejects bad input", async function () {
    await lock.depositEther(60, { value: one });
    await expect(lock.connect(other).withdraw(ETH)).to.be.revertedWith("Nothing to withdraw");
    await expect(lock.depositEther(60)).to.be.revertedWith("Zero amount");
    await expect(lock.depositEther(0, { value: one })).to.be.revertedWith("Bad lock time");
  });
});
