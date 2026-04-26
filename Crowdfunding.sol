// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Crowdfunding {

    struct Campaign {
        address payable creator;
        uint goal;
        uint deadline;
        uint amountRaised;
        bool withdrawn;
        mapping(address => uint) contributions;
    }

    mapping(uint => Campaign) public campaigns;
    uint public campaignCount;

    function createCampaign(uint _goal, uint _durationInMinutes) public {
        campaignCount++;

        Campaign storage c = campaigns[campaignCount];
        c.creator = payable(msg.sender);
        c.goal = _goal;
        c.deadline = block.timestamp + (_durationInMinutes * 1 minutes);
    }

    function contribute(uint _id) public payable {
        Campaign storage c = campaigns[_id];

        require(block.timestamp < c.deadline, "Ended");
        require(msg.value > 0, "Send ETH");

        c.amountRaised += msg.value;
        c.contributions[msg.sender] += msg.value;
    }

    function withdrawFunds(uint _id) public {
        Campaign storage c = campaigns[_id];

        require(msg.sender == c.creator, "Not creator");
        require(block.timestamp >= c.deadline, "Still active");
        require(c.amountRaised >= c.goal, "Goal not reached");

        payable(c.creator).transfer(c.amountRaised);
    }

    function refund(uint _id) public {
        Campaign storage c = campaigns[_id];

        require(block.timestamp >= c.deadline, "Still active");
        require(c.amountRaised < c.goal, "Goal met");

        uint amount = c.contributions[msg.sender];
        require(amount > 0, "No contribution");

        c.contributions[msg.sender] = 0;
        payable(msg.sender).transfer(amount);
    }
}