// SPDX-License-Identifier: UNLICENSED

pragma solidity >=0.8.20 <0.9.0;

import { IAccessControl } from "../../../lib/openzeppelin-contracts/contracts/access/IAccessControl.sol";

import { IPausable } from "../../../src/components/pausable/IPausable.sol";

import { Proxy } from "../../../src/Proxy.sol";

import { PausableHarness } from "./PausableHarness.sol";
import { TestUtils } from "../../utils/TestUtils.t.sol";

contract PausableUnitTests is TestUtils {
    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");

    address public pauser = makeAddr("pauser");
    address public alice = makeAddr("alice");

    PausableHarness public pausable;

    function setUp() public {
        pausable = PausableHarness(address(new Proxy(address(new PausableHarness()))));
        pausable.initialize(pauser);
    }

    /* ============ initialize ============ */

    function test_initialize() external view {
        assertTrue(IAccessControl(address(pausable)).hasRole(PAUSER_ROLE, pauser));
    }

    function test_initialize_zeroPauser() external {
        PausableHarness pausable_ = PausableHarness(address(new Proxy(address(new PausableHarness()))));

        vm.expectRevert(IPausable.ZeroPauser.selector);
        pausable_.initialize(address(0));
    }

    /* ============ pause ============ */

    function test_pause_onlyPauser() external {
        vm.expectRevert(
            abi.encodeWithSelector(
                IAccessControl.AccessControlUnauthorizedAccount.selector,
                alice,
                pausable.PAUSER_ROLE()
            )
        );

        vm.prank(alice);
        pausable.pause();
    }

    function test_pause() external {
        vm.prank(pauser);
        pausable.pause();

        assertTrue(pausable.paused());
    }

    /* ============ unpause ============ */

    function test_unpause_onlyPauser() external {
        vm.prank(pauser);
        pausable.pause();

        vm.expectRevert(
            abi.encodeWithSelector(
                IAccessControl.AccessControlUnauthorizedAccount.selector,
                alice,
                pausable.PAUSER_ROLE()
            )
        );

        vm.prank(alice);
        pausable.unpause();
    }

    function test_unpause() external {
        vm.prank(pauser);
        pausable.pause();

        vm.prank(pauser);
        pausable.unpause();

        assertFalse(pausable.paused());
    }
}
