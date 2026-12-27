# HarmonyPhoneBridge

HarmonyOS 7.0 / API 26 native file access prototype.

## Version 1 scope

- Native ArkUI application.
- Opens the system `DocumentViewPicker` from the foreground UIAbility.
- Lets the user select one text-like document.
- Reads at most 64 KiB using the picker-granted URI and read-only file descriptor.
- Displays a UTF-8 preview.
- No broad storage permission, filesystem scan, upload, network listener, write, or delete capability.

## Target

- HarmonyOS 7.0 (API 26.0.0)
- Stage application model
- Phone / tablet device types

## Build

Huawei's Command Line Tools include the HarmonyOS SDK, Hvigor, ohpm and hdc. Install a Command Line Tools release that contains API 26.0.0, then configure its bundled JDK/Node/Hvigor/SDK paths according to Huawei's official guide.

```bash
hvigorw clean --no-daemon
hvigorw assembleHap --mode module -p product=default -p buildMode=debug --no-daemon
```

The HAP is generated under `entry/build/.../outputs/...`.

## Installation/signing

A real-device install requires a HAP signed with a valid HarmonyOS debug or release certificate/profile. The signing identity must match the app bundle name and target device policy. Do not commit `.p12`, `.p7b`, `.cer`, private keys, keystores, passwords, or signing profiles to this public repository.

## Validation status

Source project is prepared for API 26. It has **not yet been compiled with Huawei Command Line Tools or installed on a Mate 60 Pro**. A successful HAP and device test must be confirmed before calling this release installable.

## Official references

- [HarmonyOS 7.0 upgrade/adaptation guide](https://developer.huawei.com/consumer/en/doc/harmonyos-releases/upgrade-adaptation/)
- [Command Line Tools build guide](https://developer.huawei.com/consumer/cn/doc/HarmonyOS-Guides/ide-command-line-building-app/)
- [Select user files](https://developer.huawei.com/consumer/cn/doc/HarmonyOS-Guides/select-user-file/)
- [File picker API](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-file-picker/)
