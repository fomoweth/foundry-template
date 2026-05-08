// SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {ICounter} from "src/interfaces/ICounter.sol";
import {BaseScript} from "./shared/BaseScript.sol";

contract Deploy is BaseScript {
    function setUp() public virtual override {
        super.setUp();

        string memory outputDir = string.concat(vm.projectRoot(), "/deployments/");
        vm.createDir(outputDir, true);
    }

    function run() public virtual returns (address) {
        uint256 initialNumber = promptUint256("initialNumber", 5);
        bytes32 salt = promptBytes32("salt", keccak256("Counter"));
        return run(initialNumber, salt);
    }

    function run(uint256 initialNumber, bytes32 salt) public virtual broadcast returns (address instance) {
        bytes memory initCode = abi.encodePacked(vm.getCode("Counter.sol:Counter"), abi.encode(initialNumber));
        assembly ("memory-safe") {
            instance := create2(0x00, add(initCode, 0x20), mload(initCode), salt)
            if iszero(shl(0x60, instance)) {
                let ptr := mload(0x40)
                returndatacopy(ptr, 0x00, returndatasize())
                revert(ptr, returndatasize())
            }
        }

        string memory path = string.concat(vm.projectRoot(), "/deployments/", vm.toString(vm.getChainId()), ".json");
        encodeJson(path, "Counter", instance, salt);
    }
}
