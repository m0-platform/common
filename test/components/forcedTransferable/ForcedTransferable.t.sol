// SPDX-License-Identifier: UNLICENSED

pragma solidity >=0.8.20 <0.9.0;

import { IAccessControl } from "../../../lib/openzeppelin-contracts/contracts/access/IAccessControl.sol";

import { IArrayErrors } from "../../../src/components/IArrayErrors.sol";
import { IForcedTransferable } from "../../../src/components/forcedTransferable/IForcedTransferable.sol";

import { Proxy } from "../../../src/Proxy.sol";

import { ForcedTransferableHarness } from "./ForcedTransferableHarness.sol";
import { TestUtils } from "../../utils/TestUtils.t.sol";

contract ForcedTransferableUnitTests is TestUtils {
    bytes32 public constant FORCED_TRANSFER_MANAGER_ROLE = keccak256("FORCED_TRANSFER_MANAGER_ROLE");

    address public forcedTransferManager = makeAddr("forcedTransferManager");
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");
    address public carol = makeAddr("carol");
    address public david = makeAddr("david");

    ForcedTransferableHarness public forcedTransfer;

    function setUp() public {
        forcedTransfer = ForcedTransferableHarness(address(new Proxy(address(new ForcedTransferableHarness()))));
        forcedTransfer.initialize(forcedTransferManager);
    }

    /* ============ initialize ============ */

    function test_initialize() external view {
        assertTrue(
            IAccessControl(address(forcedTransfer)).hasRole(FORCED_TRANSFER_MANAGER_ROLE, forcedTransferManager)
        );
    }

    function test_initialize_zeroForcedTransferManager() external {
        ForcedTransferableHarness forcedTransfer_ = ForcedTransferableHarness(
            address(new Proxy(address(new ForcedTransferableHarness())))
        );

        vm.expectRevert(IForcedTransferable.ZeroForcedTransferManager.selector);
        forcedTransfer_.initialize(address(0));
    }

    /* ============ forceTransfer ============ */

    function test_forceTransfer_onlyForcedTransferManager() public {
        vm.expectRevert(
            abi.encodeWithSelector(
                IAccessControl.AccessControlUnauthorizedAccount.selector,
                alice,
                FORCED_TRANSFER_MANAGER_ROLE
            )
        );

        vm.prank(alice);
        forcedTransfer.forceTransfer(bob, carol, 100);
    }

    /* ============ forceTransfers ============ */

    function test_forceTransfers_onlyForcedTransferManager() public {
        address[] memory froms = new address[](2);
        address[] memory tos = new address[](2);
        uint256[] memory amounts = new uint256[](2);
        froms[0] = alice;
        froms[1] = bob;
        tos[0] = carol;
        tos[1] = david;
        amounts[0] = 10;
        amounts[1] = 20;
        vm.expectRevert(
            abi.encodeWithSelector(
                IAccessControl.AccessControlUnauthorizedAccount.selector,
                alice,
                FORCED_TRANSFER_MANAGER_ROLE
            )
        );
        vm.prank(alice);
        forcedTransfer.forceTransfers(froms, tos, amounts);
    }

    function test_forceTransfers_arrayLengthMismatch() public {
        address[] memory froms = new address[](2);
        address[] memory tos = new address[](1);
        uint256[] memory amounts = new uint256[](2);

        froms[0] = alice;
        froms[1] = bob;
        tos[0] = carol;
        amounts[0] = 10;
        amounts[1] = 20;

        vm.prank(forcedTransferManager);
        vm.expectRevert(IArrayErrors.ArrayLengthMismatch.selector);
        forcedTransfer.forceTransfers(froms, tos, amounts);
    }
}
