# Experimental Surf client for iOS 5.1.1

This source snapshot contains the Surf host and clients. The experimental iPad build uses the existing Surf host and protocol. The original client build remains available through the upstream build instructions.

## Build on macOS

From this directory, run `bash build-ios5.sh`. The script uses Xcode command-line tools and the upstream SDK download script, which verifies the iPhoneOS 8.0 SDK checksum. The executable targets ARMv7 and iOS 5.1.1. The script checks for the legacy Mach-O entry point and verifies the ad hoc signature. The app is placed in `build-ios5/SurfIOS511.app`.

## Install and test

On an iPad already configured for ad hoc signed apps and SSH, run `bash build-ios5.sh IPAD_ADDRESS` to build and copy the app. Launch **Surf iOS 5.1.1** from the Home screen. Restart the iPad if the icon has not appeared. This build uses a separate bundle identifier and keychain group. Pair it with the existing Surf host using its address and port.

Verify launch, manual server entry, pairing, loading a page, scrolling and tapping a link. The renamed build was tested on an iPad 1 running iOS 5.1.1. The iOS 5 keyboard compatibility path forwards edits from web forms directly to the host and does not support IME composition. Performance varies by page and host. The background RGB conversion is included for the iOS 5 path. Bonjour browsing found a manually advertised _surf._tcp service; the host’s own service was not visible during that test.

See LICENSE and THIRD_PARTY_NOTICES.md for licensing.
