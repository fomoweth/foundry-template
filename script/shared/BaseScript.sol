// SPDX-License-Identifier: MIT
pragma solidity ^0.8.4;

import {Script, console, stdJson} from "forge-std/Script.sol";
import {Config} from "forge-std/Config.sol";

abstract contract BaseScript is Script, Config {
    using stdJson for string;

    string private constant DEFAULT_MNEMONIC = "test test test test test test test test test test test junk";

    uint32 private constant DEFAULT_EOA_INDEX = 0x00;

    address internal broadcaster;

    modifier broadcast() {
        vm.startBroadcast(broadcaster);
        _;
        vm.stopBroadcast();
    }

    modifier fork(uint256 chainId) {
        vm.selectFork(forkOf[chainId]);
        _;
    }

    function setUp() public virtual {
        _loadConfigAndForks("./config/deployments.toml", true);

        broadcaster = vm.rememberKey({
            privateKey: vm.envOr({
                name: "PRIVATE_KEY",
                defaultValue: vm.deriveKey({
                    mnemonic: vm.envOr({name: "MNEMONIC", defaultValue: DEFAULT_MNEMONIC}),
                    index: uint32(vm.envOr({name: "EOA_INDEX", defaultValue: DEFAULT_EOA_INDEX}))
                })
            })
        });
    }

    function encodeJson(string memory path, string memory name, address instance, bytes32 salt)
        internal
        virtual
        returns (string memory json)
    {
        json = "json";
        json.serialize("name", name);
        json.serialize("address", instance);
        json.serialize("salt", salt);
        json.serialize("timestamp", vm.getBlockTimestamp());
        json = json.serialize("deployer", broadcaster);
        json.write(path);
    }

    function prompt(string memory promptText, string memory defaultValue)
        internal
        virtual
        returns (string memory input)
    {
        input = vm.prompt(string.concat(promptText, " (default: ", defaultValue, ")"));
        if (bytes(input).length == 0) input = defaultValue;
    }

    function prompt(string memory promptText) internal returns (string memory) {
        return prompt(promptText, new string(0));
    }

    function promptAddress(string memory promptText, address defaultValue) internal returns (address) {
        return vm.parseAddress(prompt(promptText, vm.toString(defaultValue)));
    }

    function promptAddress(string memory promptText) internal returns (address) {
        return promptAddress(promptText, address(0));
    }

    function promptBool(string memory promptText, bool defaultValue) internal returns (bool) {
        return vm.parseBool(prompt(promptText, vm.toString(defaultValue)));
    }

    function promptBool(string memory promptText) internal returns (bool) {
        return promptBool(promptText, false);
    }

    function promptBytes(string memory promptText, bytes memory defaultValue) internal returns (bytes memory) {
        return vm.parseBytes(prompt(promptText, vm.toString(defaultValue)));
    }

    function promptBytes(string memory promptText) internal returns (bytes memory) {
        return promptBytes(promptText, new bytes(0));
    }

    function promptBytes32(string memory promptText, bytes32 defaultValue) internal returns (bytes32) {
        return vm.parseBytes32(prompt(promptText, vm.toString(defaultValue)));
    }

    function promptBytes32(string memory promptText) internal returns (bytes32) {
        return promptBytes32(promptText, bytes32(0));
    }

    function promptUint256(string memory promptText, uint256 defaultValue) internal returns (uint256) {
        return vm.parseUint(prompt(promptText, vm.toString(defaultValue)));
    }

    function promptUint256(string memory promptText) internal returns (uint256) {
        return promptUint256(promptText, uint256(0));
    }

    function promptInt256(string memory promptText, int256 defaultValue) internal returns (int256) {
        return vm.parseInt(prompt(promptText, vm.toString(defaultValue)));
    }

    function promptInt256(string memory promptText) internal returns (int256) {
        return promptInt256(promptText, int256(0));
    }
}
