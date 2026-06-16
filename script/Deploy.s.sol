// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/GameItems.sol";

// =====================================================================
//  Deploy Script
//
//  Sepolia deploy:
//    forge script script/Deploy.s.sol \
//      --rpc-url $SEPOLIA_RPC_URL \
//      --broadcast \
//      --verify \
//      --etherscan-api-key $ETHERSCAN_API_KEY
//
//  Local (anvil) deploy:
//    forge script script/Deploy.s.sol \
//      --rpc-url http://localhost:8545 \
//      --broadcast
// =====================================================================

contract DeployGameItems is Script {
    function run() external {
        // .env se private key load hoga
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address deployer    = vm.addr(deployerKey);

        console.log("========================================");
        console.log("Deploying GameItems...");
        console.log("Deployer:      ", deployer);
        console.log("Balance (wei): ", deployer.balance);
        console.log("========================================");

        vm.startBroadcast(deployerKey);

        GameItems game = new GameItems(
            "https://game.example.com/metadata/{id}.json",
            deployer  // initialOwner
        );

        console.log("GameItems deployed at:", address(game));

        // Demo ke liye initial tokens mint karo
        game.mintGoldCoins(deployer, 10_000);
        game.mintArenaTicket(deployer, 100);
        game.mintDragonSword(deployer);

        vm.stopBroadcast();

        // Final balances print karo
        console.log("--- Initial Balances ---");
        console.log("Gold Coins:   ", game.balanceOf(deployer, 1));
        console.log("Arena Tickets:", game.balanceOf(deployer, 2));
        console.log("Dragon Sword: ", game.balanceOf(deployer, 3));
        console.log("========================================");
    }
}
