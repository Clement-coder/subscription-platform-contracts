// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract SubscriptionPlatform {
    struct Subscription {
        uint256 price;
        uint256 duration;
        bool active;
    }
    
    struct UserSubscription {
        uint256 planId;
        uint256 expiresAt;
        bool active;
    }
    
    mapping(uint256 => Subscription) public plans;
    mapping(address => UserSubscription) public userSubscriptions;
    
    uint256 public nextPlanId = 1;
    address public owner;
    
    event PlanCreated(uint256 planId, uint256 price, uint256 duration);
    event Subscribed(address user, uint256 planId, uint256 expiresAt);
    event Renewed(address user, uint256 newExpiresAt);
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }
    
    modifier hasAccess() {
        require(isSubscriptionActive(msg.sender), "No active subscription");
        _;
    }
    
    constructor() {
        owner = msg.sender;
    }
    
    function createPlan(uint256 price, uint256 duration) external onlyOwner {
        plans[nextPlanId] = Subscription(price, duration, true);
        emit PlanCreated(nextPlanId, price, duration);
        nextPlanId++;
    }
    
    function subscribe(uint256 planId) external payable {
        Subscription memory plan = plans[planId];
        require(plan.active, "Plan not active");
        require(msg.value == plan.price, "Incorrect payment");
        
        uint256 expiresAt = block.timestamp + plan.duration;
        userSubscriptions[msg.sender] = UserSubscription(planId, expiresAt, true);
        
        emit Subscribed(msg.sender, planId, expiresAt);
    }
    
    function renewSubscription() external payable {
        UserSubscription storage userSub = userSubscriptions[msg.sender];
        require(userSub.active, "No subscription");
        
        Subscription memory plan = plans[userSub.planId];
        require(msg.value == plan.price, "Incorrect payment");
        
        userSub.expiresAt = block.timestamp + plan.duration;
        emit Renewed(msg.sender, userSub.expiresAt);
    }
    
    function isSubscriptionActive(address user) public view returns (bool) {
        UserSubscription memory userSub = userSubscriptions[user];
        return userSub.active && userSub.expiresAt > block.timestamp;
    }
    
    function accessProtectedContent() external view hasAccess returns (string memory) {
        return "Welcome to premium content!";
    }
    
    function withdraw() external onlyOwner {
        payable(owner).transfer(address(this).balance);
    }
}
