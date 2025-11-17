// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract Presale is Ownable(msg.sender), ReentrancyGuard {
    using SafeERC20 for IERC20;

    //immutable to save some gas
    uint256 immutable rate = 200;

    enum State {Not_Started, Active, Ended} //default Not_started
    State public state;

    //combine user each user amount of eth and token info
    struct User {
        uint256 amountEth;
        uint256 amountToken;
    }
    //each address hold user info seperately
    mapping(address => User) public buyers;

    //let UI or blockexplorer to communicate
    event Buy(address indexed buyer, uint256 amountEth, uint256 amountToken);
    event Claimed(address indexed buyer, uint256 amount);
    event Withdrawn(address indexed owner, uint256 amount);

    //custom errors for gas optimisation
    error MustbeGreaterThanZero();
    error PresaleNotStarted();
    error NotEnoughEth();
    error NoTokenToClaim();
    error PresaleNotEnded();

    //set start and run once
    constructor() {
        state = State.Not_Started;
    }

    //modifier to make sure the start is active
    modifier onlyActive() {
        if (state != State.Active) revert PresaleNotStarted();
        _;
    }

    //let owner start presale
    function startPresale() external onlyOwner {
        state = State.Active;
    }
     //let owner end presale
    function endPresale() external onlyOwner {
        state = State.Ended;
    }

    //function to allow buyer to buy only if the presale start and active
    function buy() external payable onlyActive {
        if (msg.value == 0) revert MustbeGreaterThanZero();//no zero input

        //unchecked underflow/overflow to reduce gas
        uint256 amountToken;
        unchecked {
            //calculate amount of token buyer will get when buying with eth(rate already set) 
            amountToken = msg.value * rate;
        }

        
        buyers[msg.sender].amountEth += msg.value;
        buyers[msg.sender].amountToken += amountToken;

        //emit event
        emit Buy(msg.sender, msg.value, amountToken);
    }

    //when buyer send eth direction to the contract recieve will trigger buy function
       receive() external payable onlyActive {
        this.buy{value: msg.value}();
    }

    //allow owner to withdraw eth in this contract
    function withdraw(uint256 amount) external onlyOwner {
        if (amount > address(this).balance) revert NotEnoughEth();

        payable(msg.sender).transfer(amount);

        emit Withdrawn(msg.sender, amount);
    }

    //only owner can check total amount in this contract
    function checkTotalAmount() external view onlyOwner returns (uint256) {
        return address(this).balance;
    }

    //user can check their balance for both eth and token
    function checkMyBalance() external view returns (uint256 ethAmount, uint256 tokenAmount) {
        User storage user = buyers[msg.sender];
        return (user.amountEth, user.amountToken);
    }
    //user can claim their token
    function claimTokens(address tokenAddress) external nonReentrant {
        uint256 amount = buyers[msg.sender].amountToken;
        if (state != State.Ended) revert PresaleNotEnded();

        if (amount == 0) revert NoTokenToClaim();

        delete buyers[msg.sender].amountToken; //using delete for gas 

        IERC20(tokenAddress).safeTransfer(msg.sender, amount);//safe transfer to avoid reentrancy

        emit Claimed(msg.sender, amount);
    }
}