# HarmonyPhoneBridge architecture

## Product goal

Provide a user-authorized file access bridge for a HarmonyOS phone. The phone initiates an outbound, encrypted connection to a relay so a remote assistant can request only files the user has explicitly selected or approved.

## Trust boundaries

1. **HarmonyOS app**: owns the file-picker interaction and local file handles.
2. **Device agent**: maintains an outbound TLS connection and exposes a narrow request protocol.
3. **Relay service**: authenticates the device and remote client, forwards bounded requests, and records minimal audit metadata.
4. **Remote client**: can list/read only capabilities explicitly granted by the user.

The relay must never be treated as proof of local file authorization. Every operation is checked by the device agent against a locally issued capability.

## File access model

- Use the system DocumentViewPicker / FilePicker flow for user selection.
- Do not request broad storage access as a substitute for user consent.
- Do not attempt to read other applications' private sandboxes.
- Initial milestone: single-file selection and read-only preview.
- Later milestone: user-approved directory/tree access only if supported by the target HarmonyOS API and picker contract.
- Enforce maximum file size, read limits, MIME/type reporting, and request timeouts.

## Network model

- The phone opens an outbound TLS connection to the relay; no inbound LAN listener is required for the cloud workflow.
- Pair devices using a short-lived one-time code or QR pairing token.
- Use per-device credentials, rotation, revocation, and replay-resistant request IDs.
- Do not embed relay secrets in the app package.
- Do not log file contents, access tokens, or signing material.
- The protocol must support reconnect/backoff and foreground/background lifecycle constraints.

## Security requirements

- Explicit user action for initial file selection and any new file capability.
- Read-only by default; no write, delete, execute, or arbitrary shell operations.
- Capabilities are scoped to a selected file, expire, and can be revoked.
- Authenticate both relay and device; validate TLS certificates.
- Bound payload sizes and concurrent requests.
- Treat filenames and file contents as untrusted input.
- Provide a visible connection state and a way to stop sharing immediately.

## Milestones

1. **M0 — repository and project skeleton**: configuration, documentation, secure defaults.
2. **M1 — local picker**: select one file and preview a bounded read-only portion.
3. **M2 — device identity and pairing**: one-time pairing, device credential storage, revocation.
4. **M3 — outbound relay**: TLS client, heartbeat, reconnect, request authentication.
5. **M4 — scoped file RPC**: read metadata and bounded chunks only for selected capabilities.
6. **M5 — cloud build and device validation**: compile against HarmonyOS 7 SDK, install, exercise lifecycle and failure cases.

## Non-goals for the first release

- Full-disk access or root access.
- Silent background surveillance or unrestricted file browsing.
- Remote shell, arbitrary command execution, or file mutation.
- Claiming compatibility with HarmonyOS 7 until built and tested on that SDK/device.
