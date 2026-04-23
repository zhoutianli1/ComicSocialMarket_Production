// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

/// @title BountyBoardProxy
/// @notice 悬赏合约的 ERC1967 代理
/// @dev
///   - 所有 BountyTask、申请记录、奖金余额存储在此代理合约
///   - 可升级任务验收逻辑而不影响进行中的任务

///   - 升级时数据不丢失，只替换逻辑
///   升级流程：
///   1. 部署新逻辑合约 ComicNFTV2
///   2. owner 调用 ComicNFTProxy.upgradeToAndCall(newImpl, data)
///   3. 所有调用自动路由到新逻辑
contract BountyBoardProxy is ERC1967Proxy {
    //初始化代理合约：logic: 初始逻辑合约（实现合约）的地址。initData: 这是初始化调用数据。
    //它会将 logic 地址写入到 EIP-1967 规定的特定插槽（0x3608...），并立即对该地址执行 delegatecall 以完成初始化
    constructor(address logic, bytes memory initData)
        ERC1967Proxy(logic, initData)
    {}
    //视图函数：查看当前正在使用的逻辑合约地址。
    function implementation() external view returns (address) {
        return _implementation();
    }
    // 允许合约直接接收以太币（ETH/Native Token）。这对于悬赏合约来说很重要，因为它可能需要接收奖金资金。
    receive() external payable {}
}
