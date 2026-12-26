// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @title Polling
/// @notice Anyone can create a poll; each address votes once before the deadline.
contract Polling {
    struct Poll {
        string title;
        string[] options;
        uint256 endTime;
        mapping(uint256 => uint256) voteCount; // option index => votes
        mapping(address => bool) hasVoted;
    }

    uint256 public pollCount;
    mapping(uint256 => Poll) private polls;

    event PollCreated(uint256 indexed pollId, string title, uint256 endTime);
    event Voted(uint256 indexed pollId, address indexed voter, uint256 option);

    modifier pollExists(uint256 pollId) {
        require(pollId < pollCount, "Poll not found");
        _;
    }

    function createPoll(string calldata title, string[] calldata options, uint256 durationSeconds)
        external returns (uint256 pollId)
    {
        require(bytes(title).length > 0, "Empty title");
        require(options.length >= 2 && options.length <= 10, "Need 2 to 10 options");
        require(durationSeconds > 0, "Duration is zero");

        pollId = pollCount++;
        Poll storage p = polls[pollId];
        p.title = title;
        p.endTime = block.timestamp + durationSeconds;
        for (uint256 i = 0; i < options.length; i++) {
            p.options.push(options[i]);
        }
        emit PollCreated(pollId, title, p.endTime);
    }

    function vote(uint256 pollId, uint256 option) external pollExists(pollId) {
        Poll storage p = polls[pollId];
        require(block.timestamp < p.endTime, "Voting has ended");
        require(!p.hasVoted[msg.sender], "Already voted");
        require(option < p.options.length, "Invalid option");

        p.hasVoted[msg.sender] = true;
        p.voteCount[option]++;
        emit Voted(pollId, msg.sender, option);
    }

    function getPoll(uint256 pollId) external view pollExists(pollId)
        returns (string memory title, string[] memory options, uint256 endTime, uint256[] memory votes)
    {
        Poll storage p = polls[pollId];
        votes = new uint256[](p.options.length);
        for (uint256 i = 0; i < p.options.length; i++) {
            votes[i] = p.voteCount[i];
        }
        return (p.title, p.options, p.endTime, votes);
    }

    function hasVoted(uint256 pollId, address voter) external view pollExists(pollId) returns (bool) {
        return polls[pollId].hasVoted[voter];
    }

    /// @notice Winner after the deadline. On a tie, isTie is true and
    ///         winner is the first of the tied options.
    function getWinner(uint256 pollId) external view pollExists(pollId)
        returns (string memory winner, uint256 votes, bool isTie)
    {
        Poll storage p = polls[pollId];
        require(block.timestamp >= p.endTime, "Poll still active");

        uint256 best;
        for (uint256 i = 0; i < p.options.length; i++) {
            uint256 count = p.voteCount[i];
            if (count > votes) {
                (best, votes, isTie) = (i, count, false);
            } else if (count == votes && count > 0) {
                isTie = true;
            }
        }
        require(votes > 0, "No votes cast");
        winner = p.options[best];
    }
}
