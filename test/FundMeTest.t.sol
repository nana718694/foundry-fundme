// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;
import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";
import {DeployFundMe} from "../script/DeployFundMe.s.sol";
contract FundMeTest is Test {
    FundMe fundme;
    address USER = makeAddr("user");
    uint256 public constant GAS_PRICE = 1;
    function setUp() external {
        //fundme = new FundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        DeployFundMe DeployfundMe = new DeployFundMe();
        fundme = DeployfundMe.run();
        vm.deal(USER, 10e18);
    }
    function testDemo() public view {
        assertEq(fundme.MINIMUM_USD(), 5e18);
    }
    function testOwnerIsmsgsender() public view {
        assertEq(fundme.i_owner(), msg.sender);
    }
    function testPriceVersionIsaccurate() public view {
        assertEq(fundme.getVersion(), 4);
    }
    function testFundFailsWithoutEnoughETH() public {
        vm.expectRevert();
        fundme.fund();
    }
    function testFundUpdatesFundedDataStructure() public {
        vm.prank(USER);
        fundme.fund{value: 10e18}();
        uint256 FundedAmount = fundme.getAddressToamountFunded(USER);
        assertEq(FundedAmount, 10e18);
    }
    function testaddsFunderToArrayOfFunders() public {
        vm.prank(USER);
        fundme.fund{value: 10e18}();
        address funder = fundme.getFunders(0);
        assertEq(funder, USER);
    }
    modifier funded() {
        vm.prank(USER);
        fundme.fund{value: 10e18}();
        _;
    }

    function testOnlyOwnerCanWithdraw() public funded {
        vm.prank(USER);
        vm.expectRevert();
        fundme.withdraw();
    }
    function testWithdrawWithsingleFunder() public funded {
        uint256 startingOwnerBalance = fundme.getOwner().balance;
        uint256 startingFundmeBalance = address(fundme).balance;
        vm.prank(fundme.getOwner());
        fundme.withdraw();
        uint endingOwnerBalance = fundme.getOwner().balance;
        uint256 endingFundmeBalance = address(fundme).balance;
        assertEq(endingFundmeBalance, 0);
        assertEq(
            startingOwnerBalance + startingFundmeBalance,
            endingOwnerBalance
        );
    }
    function testWithdrawWithMultiplyFunders() public {
        uint160 NumberOfFunders = 10;
        uint160 StartingFundersIdex = 1;
        for (uint160 i = StartingFundersIdex; i <= NumberOfFunders; i++) {
            hoax(address(i), 10e18);
            fundme.fund{value: 10e18}();
        }
        uint256 startingOwnerBalance = fundme.getOwner().balance;
        uint256 startingFundmeBalance = address(fundme).balance;
        vm.startPrank(fundme.getOwner());
        fundme.withdraw();
        vm.stopPrank();
        uint endingOwnerBalance = fundme.getOwner().balance;
        uint256 endingFundmeBalance = address(fundme).balance;
        assertEq(endingFundmeBalance, 0);
        assertEq(
            startingOwnerBalance + startingFundmeBalance,
            endingOwnerBalance
        );
    }
}
