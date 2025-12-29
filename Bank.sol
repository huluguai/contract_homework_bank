// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
contract Bank {
    // 管理员 合约部署者就是管理员
    address public immutable admin;
    //定义一个映射 记录交易地址和金额 存款
    mapping(address  => uint) public deposits;
    //定义一个数组记录存款金额前三名的地址
    address[3] public topDeposits;
    uint8 private constant TOP_COUNT = 3;
    constructor() {
        admin = msg.sender;
    }
    //不定义交易会失败
    receive() external payable { 
        _handleDeposits();
    }

    //提供一个供外部调用的存款方法
    function deposit() external payable {
        _handleDeposits();
    }

    //获取三名存款和金额
    function getTopDepositArr() external view returns (address[3] memory,uint[3] memory){
        uint[3] memory amounts;
        for (uint8 i = 0; i < TOP_COUNT; i ++){
            amounts[i] = deposits[topDeposits[i]];
        }
        return (topDeposits,amounts);
    }

    //管理员取款
    function withDraw() external  {
        //校验管理
        require(msg.sender == admin,"Only admin can withdraw");
        //获取合约余额
        uint balance = address(this).balance;
        //校验余额可提取
        require(balance > 0,"No balance to withdraw");
        //将所有ETH转给管理员
        (bool success,) = admin.call{value: balance}("");
        require(success,"Withdraw failed");
    }

    //定义处理存款合约内部调用
    function _handleDeposits() internal {
        //msg.sender  当前调用的直接发起者地址(最常用)
        //msg.value   随调用发送的eth数量 单位是wei
        //msg.data    完整的调用数据，包含函数签名和参数
        deposits[msg.sender] += msg.value;
        //存款后更新前三名存款地址数组
        updateTopDepositArr(msg.sender);
    }

    //更新数组的方法
    function updateTopDepositArr(address depositAddress) internal {
        //从映射中获取存款金额
        uint depositBalance = deposits[depositAddress];
        //如果地址在前三名数组中直接更新排序
        for(uint8 i = 0; i < TOP_COUNT; i++){
            if (topDeposits[i] == depositAddress){
                _updateSort();
                return;
            }
        }
        //地址没有在原数组中，比较数组最小金额 添加到数组中再排序
        for(uint8 i = 0; i< TOP_COUNT; i++){
            address currAddress = topDeposits[i];
            if (currAddress == address(0) || depositBalance > deposits[currAddress]){
                for (uint8 j = TOP_COUNT -1; j > 1; j--){
                    topDeposits[j] = topDeposits[j - 1];
                }
                topDeposits[i] = depositAddress;
                break;
            }
        }

    }

    //插入排序算法排序数组
    function _updateSort() internal {
        for(uint8 i = 1; i < TOP_COUNT; i ++){
            address key = topDeposits[i];
            if (key == address(0)) continue;
            uint keyDeposit = deposits[key];
            uint8 j = uint8(i) - 1;
            while (j >= 0 && (topDeposits[uint8(j)] == address(0) || deposits[topDeposits[uint8(j)]] < keyDeposit)){
                topDeposits[uint8(j + 1)] = topDeposits[uint8(j)];
                j --;
            }
            topDeposits[uint8(j + 1)] = key;
        }
    }
}