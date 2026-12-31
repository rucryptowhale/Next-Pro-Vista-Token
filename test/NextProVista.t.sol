// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Test} from "forge-std/Test.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {MessageHashUtils} from "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";
import {IERC20Errors} from "@openzeppelin/contracts/interfaces/draft-IERC6093.sol";
import {Initializable} from "@openzeppelin/contracts-upgradeable@5.2.0/proxy/utils/Initializable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable@5.2.0/access/OwnableUpgradeable.sol";
import {NextProVista} from "../contracts/NextProVista.sol";

contract NextProVistaTest is Test {
    uint256 constant EXPECTED_SUPPLY = 381_654_729 * 1e18;
    bytes32 constant IMPL_SLOT = 0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;
    bytes32 constant PERMIT_TYPEHASH =
        keccak256("Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)");

    NextProVista implementation;
    NextProVista token;

    address owner = makeAddr("owner");
    address recipient = makeAddr("recipient");
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        implementation = new NextProVista();
        token = NextProVista(
            address(
                new ERC1967Proxy(
                    address(implementation),
                    abi.encodeCall(NextProVista.initialize, (recipient, owner))
                )
            )
        );
    }

    function test_Metadata() public view {
        assertEq(token.name(), "Next Pro Vista");
        assertEq(token.symbol(), "NPV");
        assertEq(token.decimals(), 18);
    }

    function test_InitialSupplyMintedToRecipient() public view {
        assertEq(token.totalSupply(), EXPECTED_SUPPLY);
        assertEq(token.balanceOf(recipient), EXPECTED_SUPPLY);
    }

    function test_OwnerIsSet() public view {
        assertEq(token.owner(), owner);
    }

    function test_ProxyCannotBeReinitialized() public {
        vm.expectRevert(Initializable.InvalidInitialization.selector);
        token.initialize(alice, alice);
    }

    function test_ImplementationCannotBeInitialized() public {
        vm.expectRevert(Initializable.InvalidInitialization.selector);
        implementation.initialize(alice, alice);
    }

    function test_Transfer() public {
        vm.prank(recipient);
        token.transfer(alice, 100e18);
        assertEq(token.balanceOf(alice), 100e18);
        assertEq(token.balanceOf(recipient), EXPECTED_SUPPLY - 100e18);
    }

    function test_TransferMoreThanBalanceReverts() public {
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(IERC20Errors.ERC20InsufficientBalance.selector, alice, 0, 1));
        token.transfer(bob, 1);
    }

    function test_ApproveAndTransferFrom() public {
        vm.prank(recipient);
        token.approve(alice, 50e18);
        vm.prank(alice);
        token.transferFrom(recipient, bob, 50e18);
        assertEq(token.balanceOf(bob), 50e18);
        assertEq(token.allowance(recipient, alice), 0);
    }

    function test_UpgradeByStrangerReverts() public {
        NextProVista newImpl = new NextProVista();
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(OwnableUpgradeable.OwnableUnauthorizedAccount.selector, alice));
        token.upgradeToAndCall(address(newImpl), "");
    }

    function test_OwnerUpgradePreservesState() public {
        NextProVista newImpl = new NextProVista();
        vm.prank(recipient);
        token.transfer(alice, 100e18);

        vm.prank(owner);
        token.upgradeToAndCall(address(newImpl), "");

        assertEq(address(uint160(uint256(vm.load(address(token), IMPL_SLOT)))), address(newImpl));
        assertEq(token.totalSupply(), EXPECTED_SUPPLY);
        assertEq(token.balanceOf(alice), 100e18);
        assertEq(token.balanceOf(recipient), EXPECTED_SUPPLY - 100e18);
        assertEq(token.owner(), owner);
        assertEq(token.name(), "Next Pro Vista");
    }

    function test_VotesFollowDelegationAndTransfers() public {
        vm.prank(recipient);
        token.delegate(alice);
        assertEq(token.getVotes(alice), EXPECTED_SUPPLY);

        vm.prank(recipient);
        token.transfer(bob, 100e18);
        assertEq(token.getVotes(alice), EXPECTED_SUPPLY - 100e18);

        uint256 snapshot = block.timestamp;
        vm.warp(snapshot + 1);
        assertEq(token.getPastVotes(alice, snapshot), EXPECTED_SUPPLY - 100e18);
    }

    function test_PermitGrantsAllowance() public {
        uint256 pk = 0xA11CE;
        address holder = vm.addr(pk);
        vm.prank(recipient);
        token.transfer(holder, 1000e18);

        uint256 value = 500e18;
        uint256 deadline = block.timestamp + 1 hours;
        bytes32 structHash =
            keccak256(abi.encode(PERMIT_TYPEHASH, holder, bob, value, token.nonces(holder), deadline));
        bytes32 digest = MessageHashUtils.toTypedDataHash(token.DOMAIN_SEPARATOR(), structHash);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(pk, digest);

        token.permit(holder, bob, value, deadline, v, r, s);
        assertEq(token.allowance(holder, bob), value);
        assertEq(token.nonces(holder), 1);
    }

    function test_GovernanceClock() public view {
        assertEq(token.CLOCK_MODE(), "mode=timestamp");
        assertEq(token.clock(), uint48(block.timestamp));
    }
}
