# Build and validation

## Current status

The repository currently contains project documentation only. The HarmonyOS app source skeleton and CI workflow have not yet been committed. No HAP has been built or device-tested.

## Required build environment

- Linux x86_64 runner with glibc 2.28 or newer.
- A HarmonyOS SDK / Command Line Tools version compatible with the target HarmonyOS 7 API level.
- Hvigor and the matching Node.js runtime required by that SDK.
- Sufficient disk and memory for SDK installation and compilation.

Do not assume a generic GitHub-hosted runner already contains Huawei DevEco tooling or the required SDK.

## Build command

Once the SDK and project wrapper are installed and validated, the expected CLI build shape is:

```bash
hvigorw clean --no-daemon
hvigorw assembleHap --mode module -p product=default -p buildMode=debug --no-daemon
```

The exact task names and product/API configuration must be checked against the selected SDK release before treating this as a working pipeline.

## CI secret handling

- Never commit .p12, .p7b, .cer, private keys, passwords, or signing profiles.
- Do not print secrets in workflow logs.
- Prefer unsigned debug build artifacts for early compile validation.
- Add signing only after the user supplies a secure CI secret configuration and confirms the signing mode.

## Acceptance checks

1. Project sync / Hvigor configuration succeeds.
2. Debug HAP builds from a clean checkout.
3. HAP installs on the target Mate60 Pro / HarmonyOS 7 environment.
4. System picker returns a valid URI/descriptor.
5. File preview reads only the bounded requested range.
6. App lifecycle, permission denial, cancellation, oversized files, and relay disconnect are handled safely.
