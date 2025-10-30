// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title UrbanChain
 * @dev A decentralized platform for community-driven urban development projects.
 * Citizens can propose, fund, and track progress of local development initiatives.
 */
contract UrbanChain {
    struct Project {
        uint256 id;
        string title;
        string description;
        address payable proposer;
        uint256 fundingGoal;
        uint256 amountRaised;
        bool completed;
    }

    mapping(uint256 => Project) public projects;
    uint256 public projectCount;

    event ProjectProposed(uint256 projectId, string title, address proposer);
    event Funded(uint256 projectId, address funder, uint256 amount);
    event ProjectCompleted(uint256 projectId);

    /**
     * @dev Propose a new community project
     * @param _title Name of the proposed project
     * @param _description Short summary of the project
     * @param _fundingGoal Minimum required funds to complete the project
     */
    function proposeProject(
        string memory _title,
        string memory _description,
        uint256 _fundingGoal
    ) public {
        require(_fundingGoal > 0, "Funding goal must be greater than zero");

        projectCount++;
        projects[projectCount] = Project({
            id: projectCount,
            title: _title,
            description: _description,
            proposer: payable(msg.sender),
            fundingGoal: _fundingGoal,
            amountRaised: 0,
            completed: false
        });

        emit ProjectProposed(projectCount, _title, msg.sender);
    }

    /**
     * @dev Fund an existing project
     * @param _projectId ID of the project to fund
     */
    function fundProject(uint256 _projectId) public payable {
        Project storage project = projects[_projectId];
        require(!project.completed, "Project already completed");
        require(msg.value > 0, "Funding amount must be greater than zero");

        project.amountRaised += msg.value;

        emit Funded(_projectId, msg.sender, msg.value);
    }

    /**
     * @dev Mark a project as completed once the goal is met
     * @param _projectId ID of the project to mark as complete
     */
    function completeProject(uint256 _projectId) public {
        Project storage project = projects[_projectId];
        require(msg.sender == project.proposer, "Only proposer can complete");
        require(!project.completed, "Project already completed");
        require(project.amountRaised >= project.fundingGoal, "Funding goal not reached");

        project.completed = true;
        project.proposer.transfer(project.amountRaised);

        emit ProjectCompleted(_projectId);
    }
}
