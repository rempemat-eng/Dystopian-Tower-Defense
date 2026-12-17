# Store handoff • owner approval required

**Suggested first channel**

Release the signed, notarized Mac ZIP directly once its downloaded copy passes [Mac checks](Mac-checks.md). A storefront that accepts a direct Mac build can use the same tested ZIP if it preserves the app signature, permissions and notices. Run the install checks through the storefront’s own client. Hold the Mac App Store listing for the separate sandbox build below.

## Copy for review

**Title**

Dustline

**Subtitle**

Hold the Regional Line

**Short description**

Build a defence from salvaged machinery. Hold sixteen Union depots against the Haul Board across dry country, flooded yards, city streets and snowbound cuttings.

**Description**

A convoy is heading for your depot. Every raider that gets through takes part of the supply. When the tanks or stores run dry, your shift ends.

Place a gun crew at the crossing or wait for a better angle downstream. Hook the most valuable cab, split a convoy with a barricade or let a wreck block the road. The longer you leave that wreck, the more scrap you might earn. A recovery truck can steal it before you do.

Choose a crew list for each stop, buy refits during the shift and bring earned stamps back to the Training desk. Follow the line to Tap street, try each stop’s Challenge, or keep going in Infinite. The final clear unlocks Ultra Challenge.

**Category**

Games • Strategy. Single player. English interface. Confirm all supported input devices and languages before listing them.

**Suggested screenshots**

Use native frames from the approved shipping build, at the receiving store’s current dimensions. Choose a busy Deadwater crossing with its reserve counter, a crane working at Salt Exchange, the switch at Chain ferry, the cutting at Snow gallery and the campaign route. Use an actual refit choice for a sixth view. Keep the finale’s result and boss reveal private.

## Matt’s commercial checklist

- Confirm legal seller and contact details, name and artwork rights, music and asset provenance, territories, price, sale date and refund terms. Complete platform agreements, tax and banking forms in the owner account.
- Provide public support and privacy policy URLs, a support email and the copyright line. The 1.10.0 test bundle has a blank copyright string and the credits identify **rempemat-eng**. Enter the legal copyright in the export preset and the chosen on-screen name in `src/ending.gd` before rebuilding. Never edit a signed application in place.
- Complete the platform age questionnaire using actual combat captures. Include armed crews, gunfire, fire, vehicle impacts, industrial hazards and implied harm. Confirm the publisher's encryption/export answers and any regional restrictions. Let the platform determine the rating.
- Validate the icon in each required size and colour space. Check screenshots, captions and current store asset specifications on the chosen channel. Approve the minimum OS and machine specification from tested systems. Do not infer tested performance from the presence of a binary slice.
- Use the final channel artifact hash, update links only after a test download and retain the previous working build. Keep signing credentials, banking details and nonpublic contact information outside the repository.

## Privacy review

The source review found local progress and settings files plus two optional benchmark reports. The benchmark records OS version, CPU, GPU, renderer, resolution and timing data. The player can copy its text to the clipboard or reveal a file. No gameplay network client or automatic upload was found in the reviewed scripts. The current template’s privacy manifest declares tracking off.

Verify the packaged engine, required-reason APIs, platform integrations, crash collection, support process and any analytics added before submitting privacy answers. Publish a support policy explaining how voluntarily submitted reports are received, retained and deleted. Do not publish personal details or raw user reports. Revisit the disclosures if a store SDK, telemetry, cloud saves or accounts are introduced.

## Mac App Store track

1. In Apple’s developer portal verify the explicit bundle ID and team. Check App Store Connect availability, seller agreements, user roles and the release record. Use a current Apple-supported SDK and Xcode. Verify the engine template actually meets the upload requirements in effect on the submission date.
2. Make a separate versioned store export preset. Enable App Sandbox, keep the approved bundle ID consistent with its provisioning profile and use a new build number for each upload. Use an Apple Distribution identity and the appropriate Mac App Distribution profile. A signed installer package also needs the Mac Installer Distribution identity. Xcode-managed signing can handle these when appropriate.
3. Keep entitlements minimal. Test writing progress and reports inside the sandbox, showing reports and copying text, and importing older direct-download saves. The sandbox uses a different container. Resolve migration with an approved, user-triggered import or documented transfer before promising continuity. Include accessible license notices in the distributed app, since a store submission cannot rely on the ZIP’s neighbouring Licenses folder.
4. Validate a fresh store build in Xcode or Transporter. Complete TestFlight, install, update, offline and save-migration checks. Provide review instructions for the opening level, keyboard controls, Training and later unlocks. Submit via App Store Connect only after owner approval, with a manual release if timing matters. The Developer ID ZIP and direct notarization ticket belong to the direct channel.

[Apple app information](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information/) · [App privacy](https://developer.apple.com/app-store/app-privacy-details/) · [App Sandbox](https://developer.apple.com/documentation/security/app-sandbox) · [Current submission requirements](https://developer.apple.com/news/upcoming-requirements/)
