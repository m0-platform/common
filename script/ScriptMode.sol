// SPDX-License-Identifier: UNLICENSED
pragma solidity >=0.8.20 <0.9.0;

import { Script } from "../lib/forge-std/src/Script.sol";
import { VmSafe } from "../lib/forge-std/src/Vm.sol";

/// @title  Run mode of a Forge script.
/// @author M0 Labs
abstract contract ScriptMode is Script {
    /// @dev    Returns true if the script runs with `--broadcast`.
    ///         Unlike `Safe.isBroadcastMode()`, `SAFE_BROADCAST` has no effect.
    function _isBroadcast() internal view virtual returns (bool) {
        return vm.isContext(VmSafe.ForgeContext.ScriptBroadcast);
    }
}
