// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Crowdfunding Smart Contract
/// @notice This contract allows users to create and fund crowdfunding projects.
contract Project {
    // --- State Variables ---
    address public owner;
    string public projectTitle;
    string public projectDescription;
    uint public goalAmount;
    uint public totalFunds;
    bool public goalReached;
    mapping(address => uint) public contributions;

    // --- Events ---
    event Funded(address indexed contributor, uint amount);
    event GoalReached(uint totalAmount);
    event FundsWithdrawn(address indexed owner, uint amount);

    // --- Constructor ---
    constructor(string memory _title, string memory _description, uint _goalAmount) {
        owner = msg.sender;
        projectTitle = _title;
        projectDescription = _description;
        goalAmount = _goalAmount;
        totalFunds = 0;
        goalReached = false;
    }

    // --- Core Functions ---

    /// @notice Allows anyone to fund the project
    function fundProject() external payable {
        require(msg.value > 0, "Must send ETH to fund");
        contributions[msg.sender] += msg.value;
        totalFunds += msg.value;

        emit Funded(msg.sender, msg.value);

        if (totalFunds >= goalAmount && !goalReached) {
            goalReached = true;
            emit GoalReached(totalFunds);
        }
    }

    /// @notice Allows the project owner to withdraw funds once the goal is reached
    function withdrawFunds() external {
        require(msg.sender == owner, "Only owner can withdraw");
        require(goalReached, "Goal not reached yet");
        uint amount = address(this).balance;
        require(amount > 0, "No funds to withdraw");

        payable(owner).transfer(amount);
        emit FundsWithdrawn(owner, amount);
    }

    /// @notice Returns the current balance of the project
    function getBalance() public view returns (uint) {
        return address(this).balance;
    }
}

