// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
interface IERC20 {
    function balanceOf(address account) external view returns (uint256);
    function transfer(address recipient, uint256 amount) external returns (bool);
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    function approve(address spender, uint256 amount) external returns (bool);
    function allowance(address owner,address spender) external returns (uint256);
}

contract TokenBank {
    IERC20 public token; // The ERC20 token contract address
    constructor(address _token) {
        require(_token != address(0),"TokenBan token address not be zero");
        token = IERC20(_token);
    }
    //记录每个用户，存入token数量
    mapping (address => uint256) public deposits;

    event Deposit(address indexed  user, uint256 amount);
    event Withdraw(address indexed  user, uint256 amount);


    function withdraw(uint256 amount) external {
        require(amount > 0,"TokenBank: deposit amount must be greater than zero");
        require(deposits[msg.sender] > amount,"TokenBank: Insufficient deposit balance");
        deposits[msg.sender] -= amount;
        (bool success) = token.transfer(msg.sender, amount);
        require(success, "Transfer failed");
        emit Withdraw(msg.sender, amount);
    }

    function deposit(uint256 amount) external {
        require(amount > 0,"TokenBank: deposit amount must be greater than zero");
        require(token.balanceOf(msg.sender) >= amount, "TokenBank: Insufficient balance");
        (bool success) = token.transferFrom(msg.sender, address(this), amount);
        require(success, "Transfer failed");
        deposits[msg.sender] += amount;
        emit Deposit(msg.sender, amount);
    }
    function balanceOf(address _user) external view  returns ( uint256) {
        return deposits[_user];
    }
}