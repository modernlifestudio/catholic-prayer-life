# 1.2.0: what is needed to sign the Apple Watch app and the widget

Nothing has been registered or created. Checked against eas-cli 27.10.0 (installed on the box) source code.

## New bundle identifiers (team S9T6GF59C6)

| Target | Bundle id | Type |
|---|---|---|
| PrayerLifeWatch (watchOS 10 app, embedded in Runner/Watch) | com.modernlife.catholicPrayer.watchkitapp | App ID + App Store provisioning profile (watchOS) |
| PrayerLifeWidget (WidgetKit app extension, Runner/PlugIns) | com.modernlife.catholicPrayer.widget | App ID + App Store provisioning profile (iOS) |

Neither target uses App Groups, push or any other capability, so the App IDs need no capabilities.

## Will the build do it by itself?

**No, not in a non-interactive build.** EAS detects both targets from the Xcode project (Runner's target dependencies) and will try to set up a profile for each. But in `--non-interactive` mode, `SetUpTargetBuildCredentials` skips Apple sign-in before it registers bundle ids (`bestEffortAppStoreAuthenticateAsync` returns early), and `CreateProvisioningProfile` only looks up an existing bundle id. With the ASC API key it **can** create the profiles, but only once the two App IDs exist.

## One-time step (needs Tom's go-ahead; it creates things in his Apple account)

Either of these. Option A is the simplest.

**A. Interactive EAS credentials setup from the box (no build, no upload):**

```
cd /workspace/prayer-life-1.0.2/src
export EXPO_ASC_API_KEY_PATH=/workspace/apple-asc/AuthKey_5VAJ24U9FG.p8
export EXPO_ASC_KEY_ID=5VAJ24U9FG
export EXPO_ASC_ISSUER_ID=<issuer id from eas.json>
export EXPO_APPLE_TEAM_ID=S9T6GF59C6
export EXPO_APPLE_TEAM_TYPE=<COMPANY_OR_ORGANIZATION or INDIVIDUAL>
eas credentials -p ios
#   -> production -> Build Credentials: set up all targets
```
With the key set, eas-cli signs in with the key (no Apple ID password or 2FA), registers both App IDs, and creates both App Store profiles with the existing distribution certificate. It needs a TTY for its menus.

**B. Register the two App IDs by hand** at developer.apple.com → Identifiers → + (App IDs → App; explicit ids as above; no capabilities). After that, a normal `eas build -p ios --profile production --non-interactive` run with the EXPO_ASC_* variables above set creates the profiles itself.

## After that

- The custom build (.eas/build/ios-flutter.yml) installs the watchOS SDK if missing, signs all three targets via `eas/configure_ios_credentials`, and reports `ARCHIVE watch app present` / `ARCHIVE widget present` from the IPA, and `SMOKE ... embedded` from the simulator build.
- Untested: neither target has been compiled with Xcode. Only Swift syntax was checked (swiftc -parse on Linux), plus the plist and the Xcode project.
