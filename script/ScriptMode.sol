// SPDX-License-Identifier: UNLICENSED
pragma solidity >=0.8.20 <0.9.0;

import { VmSafe } from "../lib/forge-std/src/Vm.sol";

/// @title  Run mode of a Forge script.
/// @author M0 Labs
/// @dev    Does not inherit `Script`. Thus, a script can use it with a `Script` from a different forge-std copy.
abstract contract ScriptMode {
    VmSafe private constant _vm = VmSafe(address(uint160(uint256(keccak256("hevm cheat code")))));

    /// @dev    Returns true if the script runs with `--broadcast`.
    ///         Unlike `Safe.isBroadcastMode()`, `SAFE_BROADCAST` has no effect.
    function _isBroadcast() internal view virtual returns (bool) {
        return _vm.isContext(VmSafe.ForgeContext.ScriptBroadcast);
    }
}
