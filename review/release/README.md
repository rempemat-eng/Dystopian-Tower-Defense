# Dustline • Mac release handoff

**Candidate status**

The GitHub download is a public playtest build. Godot supplies an ad hoc integrity signature. It has no verified publisher or Apple notarization ticket. A green export check confirms the bundle and its contents. Verified distribution still needs an Apple account holder, a signed build and a fresh Mac test.

[Archive audit](Audit.md) · [Mac checklist](Mac-checks.md) · [Store checklist and copy](Store.md)

## Matt’s decisions and approvals

1. Confirm the seller name, rights to the name and game assets, and ownership of **com.rempemat.dustline**. Keep that ID stable for updates. Choose whether **A GAME BY** should show **rempemat-eng** or send the exact name to display in the credits. That line lives in `src/ending.gd` and is separate from the legal seller and copyright fields. Choose a direct download, Mac App Store, or both. They use different signing and review processes.
2. Run the [Mac checks](Mac-checks.md) on the M4 Max with 2.0.0. Send the two frame reports, any failing stop and a short description of the problem. Confirm whether an Intel Mac was tested before advertising Intel support.
3. Use your Apple Developer **team**, accept outstanding agreements and obtain a **Developer ID Application** certificate with its private key on your Mac for direct distribution. Use the local procedure below or have a trusted team member with the proper access run it. Keep credentials and private keys in Keychain. Never send them in a report or commit them.
4. Decide price, availability, launch date, support contact, privacy policy and where to host the download. Approve the final artwork, copy, age rating, tested systems and release artifact. [Store handoff](Store.md) covers the additional store requirements.

## Verify the test candidate

The workflow in `.github/workflows/mac.yml` exports the matching unpublished GitHub draft with Godot 4.7.2. It verifies the universal app, game pack and notices, then starts the pack for 90 headless frames. That last check runs on Linux. Record the draft's exact source commit and SHA-256 before any signing. Get the expected hash from the approved build record independently of the downloaded ZIP.

Run these checks with Python 3.9+ in that exact checkout. Set `CANDIDATE` to the absolute ZIP path and `DIGEST` to the expected 64 hex digits. Use a fresh Terminal window. Stop on any failure.

```sh
python3 -B tools/release/preflight_test.py
python3 -B tools/release/preflight.py --version 2.0.0 --archive "${CANDIDATE:?Set CANDIDATE}" --sha256 "${DIGEST:?Set DIGEST}"
```

The preflight only reads the project and ZIP. It checks the preset, included districts, version, bundle ID, paths, CRCs, executable architectures, signed pages, resource seals and notices. It expects this internal archive structure with one executable. A new framework or helper needs separate review and inside-out signing. The final distribution ZIP must be checked with Apple’s tools.

## Direct release on a Mac

**These are manual steps for the authorized publisher.** Install current Xcode and its command-line tools. In Terminal set `IDENTITY` to the exact Developer ID Application identity for this team, including its Team ID. Use a fresh working copy. The original ZIP stays intact.

```sh
WORK="$(mktemp -d "$HOME/Dustline-release.XXXXXXXX")"
mkdir "$WORK/shipping"
ditto -x -k "$CANDIDATE" "$WORK/shipping"
APP="$WORK/shipping/Dustline.app"
codesign --verify --deep --strict --all-architectures --verbose=2 "$APP"
codesign --force --options runtime --timestamp --sign "${IDENTITY:?Set IDENTITY}" "$APP"
codesign --verify --deep --strict --all-architectures --verbose=2 "$APP"
codesign --display --verbose=4 "$APP"
```

Check the printed identity, Team ID, secure timestamp and hardened runtime. Keep the preset’s restricted entitlements. If a new capability appears, stop and review it. Do not sign recursively. Verify that the game pack matches the private candidate.

```sh
unzip -p "$CANDIDATE" Dustline.app/Contents/Resources/Dustline.pck | shasum -a 256
shasum -a 256 "$APP/Contents/Resources/Dustline.pck"
```

The hashes must match. Create the local notary profile once with `xcrun notarytool store-credentials Dustline-direct`. Use the interactive Keychain prompts. The following submission uploads the signed app to Apple. Run it only after the owner approves that submission.

```sh
ditto -c -k --sequesterRsrc --keepParent "$APP" "$WORK/submission.zip"
xcrun notarytool submit "$WORK/submission.zip" --keychain-profile Dustline-direct --wait
```

Keep the submission ID. Continue **only** after Apple returns **Accepted**. On rejection, obtain the log with `xcrun notarytool log SUBMISSION_ID --keychain-profile Dustline-direct`, resolve the specific problem, then sign and submit a fresh copy.

```sh
xcrun stapler staple "$APP"
xcrun stapler validate "$APP"
OUT="$WORK/Dustline-2.0.0-macOS-notarized.zip"
ditto -c -k --sequesterRsrc "$WORK/shipping" "$OUT"
mkdir "$WORK/check"
ditto -x -k "$OUT" "$WORK/check"
CHECK="$WORK/check/Dustline.app"
codesign --verify --deep --strict --all-architectures --verbose=2 "$CHECK"
xcrun stapler validate "$CHECK"
spctl --assess --type execute --verbose=4 "$CHECK"
diff -r "$WORK/shipping/Licenses" "$WORK/check/Licenses"
shasum -a 256 "$OUT"
```

The assessment should report **accepted** and **Notarized Developer ID**. On macOS 14 or later also run `syspolicy_check distribution "$CHECK"`. Retain the final hash and complete [Mac checks](Mac-checks.md) on a downloaded copy with quarantine intact. Publish only the tested ZIP containing the stapled app and notices. The app-only submission ZIP and original ad hoc archive stay private. Keep every existing release asset and tag intact.

[Apple distribution overview](https://developer.apple.com/documentation/xcode/distributing-your-app-for-beta-testing-and-releases) · [Notarization](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution) · [Godot macOS export](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_macos.html)
