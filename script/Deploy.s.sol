// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Script.sol";
import "../src/SubscriptionPlatform.sol";

contract DeploySubscriptionPlatform is Script {
    function run() external {
        vm.startBroadcast();
        
        SubscriptionPlatform platform = new SubscriptionPlatform();
        
        console.log("SubscriptionPlatform deployed at:", address(platform));
        
        vm.stopBroadcast();
    }
}
