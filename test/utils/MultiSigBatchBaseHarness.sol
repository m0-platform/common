// SPDX-License-Identifier: UNLICENSED
pragma solidity >=0.8.20 <0.9.0;

import { MultiSigBatchBase } from "../../script/MultiSigBatchBase.sol";

contract MultiSigBatchBaseHarness is MultiSigBatchBase {
    bool public broadcast;

    function setBroadcast(bool broadcast_) external {
        broadcast = broadcast_;
    }

    function addToBatch(address target_, bytes memory data_) external {
        _addToBatch(target_, data_);
    }

    function simulateBatch(address safe_) external {
        _simulateBatch(safe_);
    }

    function proposeBatch(address safe_, address sender_, uint256 nonce_) external {
        _proposeBatch(safe_, sender_, nonce_);
    }

    function _isBroadcast() internal view override returns (bool) {
        return broadcast || super._isBroadcast();
    }
}
