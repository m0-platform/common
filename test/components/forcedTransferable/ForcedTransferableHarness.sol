// SPDX-License-Identifier: UNLICENSED

pragma solidity >=0.8.20 <0.9.0;

import { ForcedTransferable } from "../../../src/components/forcedTransferable/ForcedTransferable.sol";

contract ForcedTransferableHarness is ForcedTransferable {
    constructor() {
        _disableInitializers();
    }

    function initialize(address forceTransferManager) public initializer {
        __ForcedTransferable_init(forceTransferManager);
    }
}
