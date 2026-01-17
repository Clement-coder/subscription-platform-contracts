// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../src/SubscriptionPlatform.sol";

contract SubscriptionPlatformTest is Test {
    SubscriptionPlatform platform;
    address owner = address(1);
    address user = address(2);
    
    function setUp() public {
        vm.prank(owner);
        platform = new SubscriptionPlatform();
    }
    
    function testCreatePlan() public {
        vm.prank(owner);
        platform.createPlan(1 ether, 30 days);
        
        (uint256 price, uint256 duration, bool active) = platform.plans(1);
        assertEq(price, 1 ether);
        assertEq(duration, 30 days);
        assertTrue(active);
    }
    
    function testSubscribe() public {
        vm.prank(owner);
        platform.createPlan(1 ether, 30 days);
        
        vm.deal(user, 2 ether);
        vm.prank(user);
        platform.subscribe{value: 1 ether}(1);
        
        assertTrue(platform.isSubscriptionActive(user));
    }
    
    function testAccessControl() public {
        vm.prank(owner);
        platform.createPlan(1 ether, 30 days);
        
        vm.deal(user, 2 ether);
        vm.prank(user);
        platform.subscribe{value: 1 ether}(1);
        
        vm.prank(user);
        string memory content = platform.accessProtectedContent();
        assertEq(content, "Welcome to premium content!");
    }
}
