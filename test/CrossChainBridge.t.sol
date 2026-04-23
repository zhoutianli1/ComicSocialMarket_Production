// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import { CrossChainBridge } from "../src/crosschain/CrossChainBridge.sol";
import { ComicNFT }         from "../src/core/ComicNFT.sol";
import { DataTypes }        from "../src/libraries/DataTypes.sol";

contract CrossChainBridgeTest is Test {
    CrossChainBridge bridge;
    ComicNFT comicNFT;
    
    address owner = makeAddr("owner");
    address router = makeAddr("router");
    address uniswapRouter = makeAddr("uniswapRouter");

    function setUp() public {
        vm.startPrank(owner);
        
        // 1. 部署 ComicNFT
        ComicNFT nftImpl = new ComicNFT();
        comicNFT = ComicNFT(address(new ERC1967Proxy(
            address(nftImpl),
            abi.encodeCall(ComicNFT.initialize, (owner))
        )));

        // 2. 部署 CrossChainBridge
        CrossChainBridge bridgeImpl = new CrossChainBridge(router);
        bridge = CrossChainBridge(payable(address(new ERC1967Proxy(
            address(bridgeImpl),
            abi.encodeCall(CrossChainBridge.initialize, (owner, uniswapRouter, address(comicNFT)))
        ))));
        
        vm.stopPrank();
    }

    function test_BridgeInitialization() public {
        assertEq(bridge.owner(), owner);
        assertEq(address(bridge.uniswapRouter()), uniswapRouter);
        assertEq(bridge.comicNFTContract(), address(comicNFT));
    }

    function test_SetSupportedChain() public {
        vm.prank(owner);
        uint64 targetChainSelector = 12345;
        address targetBridge = makeAddr("targetBridge");
        
        bridge.addSupportedChain(targetChainSelector, abi.encode(targetBridge));
        
        assertEq(bridge.supportedChains(targetChainSelector), abi.encode(targetBridge));
    }
}
