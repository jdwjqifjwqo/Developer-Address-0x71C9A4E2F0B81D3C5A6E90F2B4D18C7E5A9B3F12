// SPDX-License-Identifier: Apache-2.0
// Version: 1.1
// Label: test_deposit_txn_contract
// Token: BAC Coin (Test Mint: 5 ETH equivalent)
// License Notice:
//   Licensed under the Apache License, Version 2.0 (the "License");
//   you may not use this file except in compliance with the License.
//   You may obtain a copy of the License at http://www.apache.org/licenses/LICENSE-2.0

pragma solidity ^0.8.20;

contract TestDepositTxnContract {
    string public constant CONTRACT_VERSION = "1.1";
    string public constant CONTRACT_LABEL = "test_deposit_txn_contract";
    string public constant TOKEN_NAME = "BAC Coin";
    string public constant TOKEN_SYMBOL = "BAC";
    uint8 public constant DECIMALS = 18;

    // 5 ETH equivalent in wei (5 * 10^18)
    uint256 public constant INITIAL_TEST_MINT = 5 ether;

    address public owner;
    uint256 public totalSupply;
    uint256 public totalDepositsWei;
    uint256 public txnCounter;

    mapping(address => uint256) public bacBalance;
    mapping(address => uint256) public testDepositWei;

    struct DepositTxn {
        uint256 txnId;
        address sender;
        uint256 amountWei;
        uint256 mintedBac;
        uint256 timestamp;
        string note;
        string status;
    }

    mapping(uint256 => DepositTxn) public transactions;

    event TestDepositRecorded(
        uint256 indexed txnId,
        address indexed sender,
        uint256 amountWei,
        uint256 mintedBac,
        string note,
        string status
    );

    event BacMinted(
        address indexed recipient,
        uint256 amount,
        string label
    );

    modifier onlyOwner() {
        require(msg.sender == owner, "Caller is not the contract owner");
        _;
    }

    constructor() {
        owner = msg.sender;
        // Mint initial 5 ETH worth of BAC Coin to deployer for testing
        _mintBac(msg.sender, INITIAL_TEST_MINT, "initial_5_eth_test_mint");
    }

    // Record a test deposit and mint matching BAC Coin (5 ETH test deposit default)
    function testDepositAndMint(string calldata note) external payable returns (uint256) {
        require(msg.value > 0, "Send test ETH value greater than 0");

        txnCounter += 1;
        uint256 id = txnCounter;
        uint256 mintAmount = msg.value;

        testDepositWei[msg.sender] += msg.value;
        totalDepositsWei += msg.value;

        _mintBac(msg.sender, mintAmount, note);

        transactions[id] = DepositTxn({
            txnId: id,
            sender: msg.sender,
            amountWei: msg.value,
            mintedBac: mintAmount,
            timestamp: block.timestamp,
            note: note,
            status: "TEST_DEPOSIT_SUCCESS"
        });

        emit TestDepositRecorded(
            id,
            msg.sender,
            msg.value,
            mintAmount,
            note,
            "TEST_DEPOSIT_SUCCESS"
        );

        return id;
    }

    // Owner-only helper to mint an extra 5 ETH equivalent of BAC Coin in sandbox
    function mintFiveEthTestBac(address recipient, string calldata note) external onlyOwner {
        _mintBac(recipient, INITIAL_TEST_MINT, note);
    }

    // Check plain-text contract status
    function getStatus() external view returns (
        string memory label,
        string memory version,
        uint256 contractEthBalance,
        uint256 bacTotalSupply,
        uint256 totalTxns
    ) {
        return (
            CONTRACT_LABEL,
            CONTRACT_VERSION,
            address(this).balance,
            totalSupply,
            txnCounter
        );
    }

    // Internal mint logic
    function _mintBac(address recipient, uint256 amount, string memory label) internal {
        require(recipient != address(0), "Invalid recipient address");
        totalSupply += amount;
        bacBalance[recipient] += amount;
        emit BacMinted(recipient, amount, label);
    }

    // Allow receiving direct test ETH transfers
    receive() external payable {
        testDepositWei[msg.sender] += msg.value;
        totalDepositsWei += msg.value;
        _mintBac(msg.sender, msg.value, "direct_receive_test_deposit");
    }
}
