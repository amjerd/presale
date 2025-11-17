# Simple ERC-20 Presale Contract

A simple and secure **ERC-20 token presale contract** built with Solidity.  
Users can buy tokens with ETH while the presale is active and claim them manually after the presale ends. The owner can manage the presale and withdraw collected ETH.

---

## **Features**

- ETH-based token purchases  
- Tracks each buyer's ETH contribution and allocated tokens  
- Manual token claiming after presale ends  
- Owner-controlled start and end of presale  
- Owner can withdraw ETH  
- Reentrancy protection using `nonReentrant`  
- Event logging (`Buy`, `Claimed`, `Withdrawn`)  
- Gas-efficient custom errors and `unchecked` math  

---

## **Function Signatures**

```solidity
// Presale Management
function startPresale() external onlyOwner;
function endPresale() external onlyOwner;

// Buying Tokens
function buy() external payable onlyActive;
receive() external payable onlyActive;

// Claiming Tokens
function claimTokens(address tokenAddress) external nonReentrant;

// Withdraw ETH
function withdraw(uint256 amount) external onlyOwner;
function checkTotalAmount() external view onlyOwner returns (uint256);

// User Balance
function checkMyBalance() external view returns (uint256 ethAmount, uint256 tokenAmount);
