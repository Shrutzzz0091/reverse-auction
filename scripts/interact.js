const { ethers } = require("hardhat");

async function main() {
    const auctionAddress = "0x5FbDB2315678afecb367f032d93F642f64180aa3";

    const auction = await ethers.getContractAt("ReverseAuction", auctionAddress);
    console.log("Contract loaded at:", auctionAddress);

    const [owner, acc1, acc2] = await ethers.getSigners();

    // Place bids
    console.log("Placing bid from acc1...");
    await auction.connect(acc1).placeBid(1);

    console.log("Placing bid from acc2...");
    await auction.connect(acc2).placeBid(1);

    // Fetch all bids
    const bids = await auction.getBids();
    console.log("Current Bids:", bids);
}

main().catch(console.error);
