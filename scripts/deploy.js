const { ethers } = require("hardhat");

async function main() {

    const N = 3;
    const M = 1;
    const biddingDuration = 600;

    // Contract expects EXACT N*M wei
    const depositWei = BigInt(N * M);  // 3 * 1 = 3 wei

    const [deployer] = await ethers.getSigners();
    console.log("Deploying with:", deployer.address);

    const Auction = await ethers.getContractFactory("ReverseAuction");
    const auction = await Auction.deploy(
        N,
        M,
        biddingDuration,
        { value: depositWei }   // send 3 wei
    );

    await auction.waitForDeployment();
    console.log("Contract deployed at:", await auction.getAddress());
}

main().catch(console.error);
