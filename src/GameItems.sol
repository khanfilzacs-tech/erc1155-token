// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// =====================================================================
//  GameItems — ERC-1155 Multi-Token Contract  (OpenZeppelin version)
//  Teen token types ek hi contract mein:
//    ID 1  → Gold Coins   (fungible,      supply: unlimited)
//    ID 2  → Arena Ticket (semi-fungible, supply: 500 max)
//    ID 3  → Dragon Sword (NFT,           supply: 1)
// =====================================================================

import "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract GameItems is ERC1155, Ownable {
    // ------------------------------------------------------------------
    // Token IDs
    // ------------------------------------------------------------------
    uint256 public constant GOLD_COIN    = 1;
    uint256 public constant ARENA_TICKET = 2;
    uint256 public constant DRAGON_SWORD = 3;

    // Supply limits
    uint256 public constant MAX_ARENA_TICKETS = 500;
    uint256 public constant MAX_DRAGON_SWORDS = 1;

    // Minted supply track karne ke liye
    mapping(uint256 => uint256) public totalSupply;

    // ------------------------------------------------------------------
    // Constructor
    // ------------------------------------------------------------------
    constructor(
        string memory baseURI,
        address initialOwner
    )
        ERC1155(baseURI)
        Ownable(initialOwner)
    {}

    // ------------------------------------------------------------------
    // Mint Functions (sirf owner)
    // ------------------------------------------------------------------

    /// @notice Gold Coins mint karo — unlimited supply
    function mintGoldCoins(address to, uint256 amount) external onlyOwner {
        _mint(to, GOLD_COIN, amount, "");
        totalSupply[GOLD_COIN] += amount;
    }

    /// @notice Arena Tickets mint karo — max 500
    function mintArenaTicket(address to, uint256 amount) external onlyOwner {
        require(
            totalSupply[ARENA_TICKET] + amount <= MAX_ARENA_TICKETS,
            "GameItems: Arena Ticket supply khatam ho gayi"
        );
        _mint(to, ARENA_TICKET, amount, "");
        totalSupply[ARENA_TICKET] += amount;
    }

    /// @notice Dragon Sword mint karo — sirf 1 kabhi bhi
    function mintDragonSword(address to) external onlyOwner {
        require(
            totalSupply[DRAGON_SWORD] + 1 <= MAX_DRAGON_SWORDS,
            "GameItems: Dragon Sword pehle se exist karti hai"
        );
        _mint(to, DRAGON_SWORD, 1, "");
        totalSupply[DRAGON_SWORD] += 1;
    }

    /// @notice Batch mint — ek call mein multiple tokens
    function mintBatch(
        address to,
        uint256[] calldata ids,
        uint256[] calldata amounts
    ) external onlyOwner {
        require(ids.length == amounts.length, "GameItems: arrays mismatch");

        // Har ID ki supply check aur update
        for (uint256 i = 0; i < ids.length; i++) {
            if (ids[i] == ARENA_TICKET) {
                require(
                    totalSupply[ARENA_TICKET] + amounts[i] <= MAX_ARENA_TICKETS,
                    "GameItems: Arena Ticket supply exceed"
                );
            }
            if (ids[i] == DRAGON_SWORD) {
                require(
                    totalSupply[DRAGON_SWORD] + amounts[i] <= MAX_DRAGON_SWORDS,
                    "GameItems: Dragon Sword already exists"
                );
            }
            totalSupply[ids[i]] += amounts[i];
        }

        _mintBatch(to, ids, amounts, "");
    }

    // ------------------------------------------------------------------
    // Burn Functions (token holder khud)
    // ------------------------------------------------------------------

    /// @notice Apne tokens burn karo
    function burn(uint256 id, uint256 amount) external {
        _burn(msg.sender, id, amount);
        totalSupply[id] -= amount;
    }

    /// @notice Batch burn
    function burnBatch(
        uint256[] calldata ids,
        uint256[] calldata amounts
    ) external {
        _burnBatch(msg.sender, ids, amounts);
        for (uint256 i = 0; i < ids.length; i++) {
            totalSupply[ids[i]] -= amounts[i];
        }
    }

    // ------------------------------------------------------------------
    // URI update (owner)
    // ------------------------------------------------------------------

    /// @notice Metadata URI update karo
    function setURI(string memory newURI) external onlyOwner {
        _setURI(newURI);
    }
}
