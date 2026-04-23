// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

/// @title ComicNFTProxy
/// @notice 漫画 NFT 的 ERC1967 代理合约
///  所有状态（tokenId、版税配置、IP家族）存储在本代理合约的存储槽中
contract ComicNFTProxy is ERC1967Proxy {

    /// @param logic      初始逻辑合约地址（ComicNFT.sol 部署地址）
    /// @param initData   初始化调用数据，通常为 ComicNFT.initialize(owner) 的 ABI 编码
    constructor(address logic, bytes memory initData)
        ERC1967Proxy(logic, initData)
    {}

    /// @notice 返回当前逻辑合约地址（便于前端和监控工具查询）
    function implementation() external view returns (address) {
        return _implementation();
    }

    receive() external payable {}
}
