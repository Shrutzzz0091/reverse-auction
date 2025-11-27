Reverse Auction Project in Solidity

Overview

This project develops a Reverse Auction smart contract on Ethereum using Solidity. In reverse auctions, the lowest bids are victorious. The contract allows for multiple winners, sets a bid cap, and ensures secure reward distribution to participants who win.

Features:

- Identifies multiple winners based on the lowest bids.
- Auction organizer defines:
  - N: Number of winners
  - M: Maximum allowable bid
- Organizer deposits N * M at contract creation.
- Accepts bids from users.
- Ranks bids to select the N lowest as winners.
- Compensates each winner with the highest winning bid amount.
- Refunds excess funds to the organizer.

Prerequisites:

- Node.js version 18.0 or higher (preferably 20+)
- npm package manager
- Hardhat framework
- Git version control

Project Setup:

- Clone the repository: git clone https://github.com/Shrutzzz0091  && cd reverse-auction
- Install required packages: npm install
- Compile smart contracts: npx hardhat compile
- Start a local blockchain: npx hardhat node (provides local accounts with 10,000 ETH each)

Deploy Contract

Edit scripts/deploy.js with parameters:

const N = 3;          // Winners count
const M = 1;          // Max bid in wei
const biddingDuration = 600;  // Duration in seconds (e.g., 5 minutes)

Deploy contract on local network:
npx hardhat run scripts/deploy.js --network localhost

Output Example:
Deploying with: 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
Contract deployed at: 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512

Interact with Contract
Modify scripts/interact.js with the deployed contract address:

const auctionAddress = "0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512";

Run the script:
npx hardhat run scripts/interact.js --network localhost

Expected Output:

Contract loaded at: 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512
Placing bid from acc1...
Placing bid from acc2...
Current Bids: [
  [ '0x70997...', 1n, true ],
  [ '0x3C44C...', 1n, true ]
]

Finalize Auction:
After the bidding period ends:
const [owner] = await ethers.getSigners();
await auction.connect(owner).finalize();
console.log("Auction finalized!");

Winners receive the highest winning bid.
Remaining funds are refunded to the creator.

Additional Notes:
Bidding duration is in seconds; increase it for testing longer auctions.
All bids are in wei.
Only the creator can finalize the auction.
The contract prevents direct ETH transfers using the receive() function.

Dependencies:
Hardhat
Ethers.js
Node.js
