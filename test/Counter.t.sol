// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {Counter} from "src/Counter.sol";

contract CounterTest is Test {
    uint256 internal initialNumber = 10;
    Counter internal counter;

    function setUp() public virtual {
        counter = new Counter(initialNumber);
    }

    function test_constructor() public view {
        assertEq(counter.number(), initialNumber);
    }

    function test_setNumber_gas() public {
        uint256 x = 100;
        counter.setNumber(x);
        vm.snapshotGasLastCall("Counter#setNumber");
    }

    function test_fuzz_setNumber(uint256 x) public {
        counter.setNumber(x);
        assertEq(counter.number(), x);
    }

    function test_increment() public {
        counter.increment();
        assertEq(counter.number(), initialNumber + 1);
    }

    function test_increment_gas() public {
        counter.increment();
        vm.snapshotGasLastCall("Counter#increment");
        assertEq(counter.number(), initialNumber + 1);
    }
}
