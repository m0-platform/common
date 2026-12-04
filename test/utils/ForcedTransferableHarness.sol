// SPDX-License-Identifier: UNLICENSED

pragma solidity >=0.8.20 <0.9.0;

import { ForcedTransferable } from "../../src/ForcedTransferable.sol";

contract ForcedTransferableHarness is ForcedTransferable {
    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    function initialize(address forceTransferManager) public initializer {
        __ForcedTransferable_init(forceTransferManager);
    }
}
