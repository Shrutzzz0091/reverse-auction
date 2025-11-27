// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract ReverseAuction {
    address public organizer;
    uint256 public N;
    uint256 public M;
    uint256 public deposit;
    uint256 public biddingEnd;
    bool public finalized;

    struct Bid {
        address bidder;
        uint256 amount;
        bool exists;
    }

    Bid[] private bids;
    mapping(address => uint256) public bidIndex;

    event BidPlaced(address indexed bidder, uint256 amount);
    event Finalized(uint256 winnersCount, uint256 highestWinningBid);
    event Payout(address indexed winner, uint256 amount);
    event RefundedCreator(uint256 amount);

    modifier onlyOrganizer() {
        require(msg.sender == organizer, "Only organizer");
        _;
    }

    modifier onlyBeforeEnd() {
        require(block.timestamp < biddingEnd, "Bidding ended");
        _;
    }

    modifier onlyAfterEnd() {
        require(block.timestamp >= biddingEnd, "Bidding not ended");
        _;
    }

    constructor(uint256 _N, uint256 _M, uint256 _biddingDurationSeconds) payable {
        require(_N > 0 && _M > 0, "Invalid params");
        require(msg.value == _N * _M, "Must lock N*M");
        organizer = msg.sender;
        N = _N;
        M = _M;
        deposit = msg.value;
        biddingEnd = block.timestamp + _biddingDurationSeconds;
    }

    function placeBid(uint256 _amount) external onlyBeforeEnd {
        require(_amount <= M && _amount > 0, "Invalid bid");
        if (bidIndex[msg.sender] == 0) {
            bids.push(Bid(msg.sender, _amount, true));
            bidIndex[msg.sender] = bids.length;
        } else {
            bids[bidIndex[msg.sender] - 1].amount = _amount;
        }
        emit BidPlaced(msg.sender, _amount);
    }

    function finalize() external onlyOrganizer onlyAfterEnd {
        require(!finalized, "Done");
        finalized = true;
        uint256 total = bids.length;
        uint256 winners = N;
        if (total < N) winners = total;

        Bid[] memory mem = new Bid[](total);
        for (uint256 i = 0; i < total; i++) mem[i] = bids[i];

        for (uint256 i = 0; i < winners; i++) {
            uint256 min = i;
            for (uint256 j = i+1; j < total; j++) {
                if (mem[j].amount < mem[min].amount) min = j;
            }
            if (min != i) {
                Bid memory tmp = mem[i];
                mem[i] = mem[min];
                mem[min] = tmp;
            }
        }

        uint256 highest = 0;
        for (uint256 i=0;i<winners;i++){
            if (mem[i].amount > highest) highest = mem[i].amount;
        }

        uint256 payout = winners * highest;
        deposit -= payout;
        uint256 refund = deposit;
        deposit = 0;

        for (uint256 i=0;i<winners;i++){
            payable(mem[i].bidder).call{value: highest}("");
        }
        if (refund>0) payable(organizer).call{value: refund}("");
        emit Finalized(winners, highest);
    }

    function getBids() external view returns (Bid[] memory) {
        return bids;
    }

    receive() external payable { revert("No direct ETH"); }
}
