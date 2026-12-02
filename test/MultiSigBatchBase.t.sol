// SPDX-License-Identifier: UNLICENSED
pragma solidity >=0.8.20 <0.9.0;

import { Test } from "../lib/forge-std/src/Test.sol";

import { MockSafe } from "./utils/MockSafe.sol";
import { MultiSigBatchBaseHarness } from "./utils/MultiSigBatchBaseHarness.sol";

contract MultiSigBatchBaseTests is Test {
    string internal constant _FFI_DISABLED =
        "vm.ffi: FFI is disabled; add the `--ffi` flag to allow tests to call external commands";

    MultiSigBatchBaseHarness public harness;
    MockSafe public safe;

    address public owner = makeAddr("owner");
    address public target = makeAddr("target");

    function setUp() external {
        // NOTE: The MultiSend address is resolved per chain, and the mock Safe never calls it.
        vm.chainId(1);

        harness = new MultiSigBatchBaseHarness();

        address[] memory owners_ = new address[](1);
        owners_[0] = owner;

        safe = new MockSafe(owners_);
    }

    /* ============ _simulateBatch ============ */

    function test_simulateBatch_leavesStateUntouched() external {
        harness.addToBatch(target, "");

        harness.simulateBatch(address(safe));

        assertEq(safe.nonce(), 0);
        assertEq(owner.balance, 0);
    }

    /* ============ _proposeBatch ============ */

    function test_proposeBatch_dryRun_skipsSignatureAndPost() external {
        // NOTE: Only `--broadcast` enables the POST. `SAFE_BROADCAST` must not enable it.
        vm.setEnv("SAFE_BROADCAST", "true");

        harness.addToBatch(target, "");

        // NOTE: `owner` has no loaded wallet and `--ffi` is off. Thus, a signature or a POST reverts.
        harness.proposeBatch(address(safe), owner, 0);
    }

    function test_proposeBatch_broadcast_signsAndPosts() external {
        (address signer_, uint256 key_) = makeAddrAndKey("signer");
        vm.rememberKey(key_);

        harness.addToBatch(target, "");
        harness.setBroadcast(true);

        // NOTE: The signature succeeds with the loaded wallet. The POST is the only `vm.ffi` call, and `--ffi` is off.
        vm.expectRevert(bytes(_FFI_DISABLED));
        harness.proposeBatch(address(safe), signer_, 0);
    }
}
