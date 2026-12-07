// SPDX-License-Identifier: UNLICENSED

pragma solidity >=0.8.20 <0.9.0;

import { Pausable } from "../../../src/components/pausable/Pausable.sol";

contract PausableHarness is Pausable {
    constructor() {
        _disableInitializers();
    }

    function initialize(address pauser) public initializer {
        __Pausable_init(pauser);
    }
}
