// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {Script} from "forge-std/Script.sol";
import {ICounter} from "src/interfaces/ICounter.sol";

contract Deploy is Script {
    function setUp() public {}

    function run() public returns (ICounter instance) {
        uint256 initialNumber = 5;
        return run(initialNumber);
    }

    function run(uint256 initialNumber) public returns (ICounter instance) {
        bytes memory initCode = abi.encodePacked(vm.getCode("Counter.sol:Counter"), abi.encode(initialNumber));
        assembly ("memory-safe") {
            instance := create(0x00, add(initCode, 0x20), mload(initCode))
        }
    }
}
