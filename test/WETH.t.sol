// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {IERC20Errors} from "@openzeppelin/contracts/interfaces/IERC6093.sol";
import {WETH} from "../src/WETH.sol";

contract WETHTest is Test {
    WETH internal weth;
    address internal alice = makeAddr("alice");
    address internal bob = makeAddr("bob");

    function setUp() public {
        weth = new WETH();
        vm.deal(alice, 10 ether);
        vm.deal(bob, 10 ether);
    }

    function test_Metadata() public view {
        assertEq(weth.name(), "Wrapped Ether");
        assertEq(weth.symbol(), "WETH");
        assertEq(weth.decimals(), 18);
    }

    function test_DepositOneEth() public {
        // 1. Deposit 1 ETH and receive 1 WETH
        vm.prank(alice);
        weth.deposit{value: 1 ether}();

        assertEq(weth.balanceOf(alice), 1 ether);
        assertEq(weth.totalSupply(), 1 ether);
        assertEq(address(weth).balance, 1 ether);
    }

    function test_DepositTwoEth() public {
        // 2. Deposit 2 ETH and receive 2 WETH
        vm.prank(alice);
        weth.deposit{value: 2 ether}();

        assertEq(weth.balanceOf(alice), 2 ether);
        assertEq(weth.totalSupply(), 2 ether);
        assertEq(address(weth).balance, 2 ether);
    }

    function test_DirectEthSendWrapsAutomatically() public {
        // 3. Send ETH directly and verify automatic wrapping
        vm.prank(alice);
        (bool success,) = address(weth).call{value: 1.5 ether}("");
        assertTrue(success);

        assertEq(weth.balanceOf(alice), 1.5 ether);
        assertEq(weth.totalSupply(), 1.5 ether);
        assertEq(address(weth).balance, 1.5 ether);
    }

    function test_WithdrawFullBalance() public {
        vm.startPrank(alice);
        weth.deposit{value: 3 ether}();

        uint256 ethBefore = alice.balance;

        // 4. Withdraw the complete WETH balance
        weth.withdraw(3 ether);
        vm.stopPrank();

        // 6, 7, 8, 9. Verify WETH balance, returned ETH, totalSupply, and 1:1 backing
        assertEq(weth.balanceOf(alice), 0);
        assertEq(alice.balance, ethBefore + 3 ether);
        assertEq(weth.totalSupply(), 0);
        assertEq(address(weth).balance, weth.totalSupply());
    }

    function test_WithdrawPartialBalance() public {
        vm.startPrank(alice);
        weth.deposit{value: 4 ether}();

        uint256 ethBefore = alice.balance;

        // 5. Withdraw only part of the WETH balance
        weth.withdraw(1.5 ether);
        vm.stopPrank();

        // 6. Verify remaining WETH balance
        assertEq(weth.balanceOf(alice), 2.5 ether);
        // 7. Verify returned ETH amount
        assertEq(alice.balance, ethBefore + 1.5 ether);
        // 8. Verify total supply decreases correctly
        assertEq(weth.totalSupply(), 2.5 ether);
        // 9. Verify contract ETH balance matches outstanding WETH supply
        assertEq(address(weth).balance, weth.totalSupply());
    }

    function test_WithdrawMoreThanOwnedReverts() public {
        vm.startPrank(alice);
        weth.deposit{value: 1 ether}();

        // 10. Attempt to withdraw more WETH than owned and expect a revert
        vm.expectRevert(abi.encodeWithSelector(IERC20Errors.ERC20InsufficientBalance.selector, alice, 1 ether, 2 ether));
        weth.withdraw(2 ether);
        vm.stopPrank();
    }

    function test_ERC20Transfer() public {
        vm.prank(alice);
        weth.deposit{value: 2 ether}();

        // 11. Verify ERC-20 transfers
        vm.prank(alice);
        bool ok = weth.transfer(bob, 0.75 ether);
        assertTrue(ok);

        assertEq(weth.balanceOf(alice), 1.25 ether);
        assertEq(weth.balanceOf(bob), 0.75 ether);
        assertEq(weth.totalSupply(), 2 ether);
        assertEq(address(weth).balance, weth.totalSupply());
    }

    function test_ApproveAndTransferFrom() public {
        vm.prank(alice);
        weth.deposit{value: 3 ether}();

        // 12. Verify approve and transferFrom
        vm.prank(alice);
        assertTrue(weth.approve(bob, 1.5 ether));
        assertEq(weth.allowance(alice, bob), 1.5 ether);

        vm.prank(bob);
        assertTrue(weth.transferFrom(alice, bob, 1 ether));

        assertEq(weth.balanceOf(alice), 2 ether);
        assertEq(weth.balanceOf(bob), 1 ether);
        assertEq(weth.allowance(alice, bob), 0.5 ether);
        assertEq(weth.totalSupply(), 3 ether);
        assertEq(address(weth).balance, weth.totalSupply());
    }
}
