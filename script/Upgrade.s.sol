// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import { ComicNFT }             from "../src/core/ComicNFT.sol";
import { Marketplace }          from "../src/core/Marketplace.sol";
import { RoyaltySplitter }      from "../src/core/RoyaltySplitter.sol";
import { BountyBoard }          from "../src/bounty/BountyBoard.sol";
import { CrossChainBridge }     from "../src/crosschain/CrossChainBridge.sol";

/**
 * @title Upgrade
 * @notice 逻辑合约升级脚本（用于 ABR 链已部署合约的升级）
 * @dev 运行前请确保 .env 中已配置以下代理合约地址：
 *      PROXY_COMIC_NFT
 *      PROXY_ROYALTY_SPLITTER
 *      PROXY_MARKETPLACE
 *      PROXY_BOUNTY_BOARD
 *      PROXY_BRIDGE
 */
contract Upgrade is Script {
    function run() external {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address owner = vm.envAddress("OWNER_ADDRESS");
        address ccipRouter = vm.envAddress("CCIP_ROUTER");

        // 从环境变量读取已部署的代理合约地址
        address proxyComicNFT = vm.envAddress("PROXY_COMIC_NFT");
        address payable proxySplitter = payable(vm.envAddress("PROXY_ROYALTY_SPLITTER"));
        address payable proxyMarketplace = payable(vm.envAddress("PROXY_MARKETPLACE"));
        address payable proxyBountyBoard = payable(vm.envAddress("PROXY_BOUNTY_BOARD"));
        address payable proxyBridge = payable(vm.envAddress("PROXY_BRIDGE"));

        vm.startBroadcast(deployerKey);

        console.log(unicode"=== 开始升级逻辑合约 ===");

        // 1. 升级 ComicNFT
        ComicNFT newComicNFT = new ComicNFT();
        ComicNFT(proxyComicNFT).upgradeToAndCall(address(newComicNFT), "");
        console.log("ComicNFT upgraded. New Impl:", address(newComicNFT));

        // 2. 升级 RoyaltySplitter
        RoyaltySplitter newSplitter = new RoyaltySplitter();
        RoyaltySplitter(proxySplitter).upgradeToAndCall(address(newSplitter), "");
        console.log("RoyaltySplitter upgraded. New Impl:", address(newSplitter));

        // 3. 升级 Marketplace
        Marketplace newMarketplace = new Marketplace();
        Marketplace(proxyMarketplace).upgradeToAndCall(address(newMarketplace), "");
        console.log("Marketplace upgraded. New Impl:", address(newMarketplace));

        // 4. 升级 BountyBoard
        BountyBoard newBountyBoard = new BountyBoard();
        BountyBoard(proxyBountyBoard).upgradeToAndCall(address(newBountyBoard), "");
        console.log("BountyBoard upgraded. New Impl:", address(newBountyBoard));

        // 5. 升级 CrossChainBridge
        address router = ccipRouter != address(0) ? ccipRouter : address(1);
        CrossChainBridge newBridge = new CrossChainBridge(router);
        CrossChainBridge(proxyBridge).upgradeToAndCall(address(newBridge), "");
        console.log("CrossChainBridge upgraded. New Impl:", address(newBridge));

        vm.stopBroadcast();

        console.log(unicode"=== 升级完成 ===");
    }
}
