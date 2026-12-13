# blobswap

iOS sandbox escape PoC based on the [hotd0g](https://github.com/lostfnm/hotd0g) exploit by [lost](https://github.com/lostfnm). The bundled app is named `hotd0g` and acts as an activation helper for other apps.

Exploits a missing `VCAccessSpecifier` check in `siriactionsd`'s `resolveBookmarkData:completion:` to gain read/write access to paths outside the app sandbox via PhotosFileProvider path traversal.

## Activation helper

`hotd0g` is used to activate sandbox access and issue a sandbox-extension token for another app to consume. The app automatically processes the supported container, media, and library roots; no target path needs to be entered manually.

The app that consumes the issued token does not need to use the helper's bundle identifier. The helper itself still must be signed with a provisioning profile that matches its own bundle identifier and includes the `com.apple.developer.siri` entitlement.

## Requirements

- iOS 17.0 — 27.3 (tested on iOS 26.4.1)
- **A signing certificate with `com.apple.developer.siri` entitlement**
- Esign or similar sideloading tool

> **Important:** This exploit **will NOT work** with a free Apple Developer certificate. The `com.apple.developer.siri` entitlement is required for the XPC connection to `com.apple.siri.VoiceShortcuts.xpc`. Without it, the connection will be interrupted by the kernel sandbox.

## Signing Guide

### Using Esign with a purchased certificate

If you have a `.p12` certificate + `.mobileprovision` from a signing service:

1. **Verify your certificate has the Siri entitlement.** Check the provisioning profile:
   ```
   security cms -D -i certificate.mobileprovision | grep -A2 "com.apple.developer.siri"
   ```
   You should see:
   ```xml
   <key>com.apple.developer.siri</key>
   <true/>
   ```
   If this key is missing, the exploit will fail with `xpc conn interrupted`.

2. **Import into Esign:**
   - Transfer `certificate.p12` and `certificate.mobileprovision` to your device
   - Open Esign > Settings > Import certificate and provisioning profile

3. **Install the IPA:**
   - Download the latest unsigned helper IPA, [`hotd0g-unsigned-bc7e7de.ipa`](../../releases/download/v1.1/hotd0g-unsigned-bc7e7de.ipa)
   - Import into Esign
   - Sign with your imported certificate
   - **Change the helper's Bundle ID** to match your provisioning profile before signing
   - Install

### Pre-signed IPA

If you have an IPA already signed with a valid certificate:
- Import into Esign and install **without re-signing**
- Or re-sign with the same certificate imported into Esign

### Building from source (Xcode)

```bash
git clone https://github.com/YangJiiii/blobswap.git
cd blobswap
open blobswap.xcodeproj
```

Set your Team ID in the project settings and run on device. Building via Xcode with a development profile also works (development sandbox allows the XPC connection).

## Usage

1. Install the signed `hotd0g` helper
2. Open the app and tap **Active**
3. Wait for **Active thành công**
4. Use the issued sandbox-extension token from the app in the target app
5. The target app may use a different bundle identifier from `hotd0g`

### Supported target paths

| Path | Description |
|------|-------------|
| `/private/var/mobile/Containers/Data/Application` | App data containers |
| `/private/var/mobile/Media` | Media files |
| `/private/var/mobile/Library` | User library |

> **Note:** Target paths are fixed by the helper and are not user-editable in the UI.

## Troubleshooting

| Error | Cause | Fix |
|-------|-------|-----|
| `xpc conn interrupted` | Missing `com.apple.developer.siri` | Use a cert with Siri entitlement |
| `Couldn't communicate with a helper application` | Runtime rejected the carrier bookmark | Retry on a supported iOS version |
| `bootstrap resolve timed out` | XPC connection issue | Restart app, retry |
| `protocol unavailable` | VoiceShortcuts framework missing | Check iOS version |
| `Activation failed` | Missing entitlement or a helper bundle/profile mismatch | Re-sign the helper with a matching profile that includes Siri entitlement |

## How it works

1. Connect to `com.apple.siri.VoiceShortcuts.xpc` via XPC
2. Create a bootstrap bookmark to `Mobile Documents` and resolve to get a scope token
3. Create a carrier bookmark to `CloudDocs` containing a FileProvider ID (fpid, record key `0x2070`)
4. Forge the fpid to point to `PhotosFileProvider` with a path traversal (`../../../../`)
5. Resolve the forged bookmark via `siriactionsd` — it follows the traversal without validation
6. Consume the returned sandbox extension to gain access to the target path
7. Issue a persistent sandbox extension token via `sandbox_extension_issue_file`

## Credits

- [roooot](https://github.com/rooootdev) — blobswap implementation
- [lost](https://github.com/lostfnm) — original [hotd0g](https://github.com/lostfnm/hotd0g) exploit
- [YangJiii](https://github.com/YangJiiii) — logging UI, Esign signing guide
