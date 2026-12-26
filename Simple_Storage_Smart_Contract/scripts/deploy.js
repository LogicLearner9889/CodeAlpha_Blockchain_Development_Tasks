const { ethers } = require("hardhat");

async function main() {
  const storage = await ethers.deployContract("SimpleStorage");
  await storage.waitForDeployment();

  console.log("SimpleStorage deployed to:", await storage.getAddress());
  console.log("Initial value:  ", (await storage.value()).toString());

  await (await storage.increment()).wait();
  console.log("After increment:", (await storage.value()).toString());

  await (await storage.decrement()).wait();
  console.log("After decrement:", (await storage.value()).toString());
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
