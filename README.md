# NZWallet

**Unofficial test prototype. This app does not issue valid government identification, is not an official government app, and is not endorsed by the New Zealand Government.** All bundled licence data is fictional. The portrait and signature contain TEST text. Do not present this app as identification.

`v2.0` is the offline demo release candidate. It adds graduated licence stages and an in-app QR age checker.

NZWallet is a native SwiftUI iPhone prototype exploring a licence wallet, bilingual screens, selective disclosure and experimental mobile driving-licence sharing. It has no connected government database or production issuer.

## Screenshots

These iOS Simulator renders show the v1.0 layout and fictional data. Tilt shimmer and star animation are interactive in the app.

<table>
  <tr>
    <td align="center"><strong>Home</strong><br><img src="docs/images/home.png" width="260" alt="Home screen with a fictional TEST licence and service shortcuts"></td>
    <td align="center"><strong>Wallet</strong><br><img src="docs/images/wallet.png" width="260" alt="Wallet showing the fictional TEST licence"></td>
  </tr>
  <tr>
    <td align="center"><strong>Licence detail</strong><br><img src="docs/images/licence.png" width="260" alt="Expanded fictional licence with TEST portrait and signature"></td>
    <td align="center"><strong>Services</strong><br><img src="docs/images/services.png" width="260" alt="Prototype services catalogue"></td>
  </tr>
</table>

## Run in the iPhone simulator

Requires a Mac and Xcode. The deployment target is iOS 17.0; this release was built with Xcode 27.2 and the iOS 27.2 SDK. The source uses newer SDK APIs behind availability checks, so an old Xcode installation may not compile it. No Swift package dependencies are required.

1. Clone/download this repository.
2. Open `NZWallet.xcodeproj` in Xcode.
3. Select the **NZWallet** scheme and an iPhone simulator.
4. Build and Run. Complete simulated device authentication when unlocking. The app deliberately denies access when device-owner authentication is unavailable; configure a supported simulator authentication session or use a secured iPhone. There is no demo-unlock argument.

This is an iOS app; it does not run in an Android emulator.

To regenerate the included project after adding/renaming files, install [XcodeGen](https://github.com/yonaskolb/XcodeGen), then run in the repository root:

```sh
xcodegen generate
```

The generated project and shared scheme are included, so regeneration is not necessary for a normal first build.

## Run on an iPhone

Open **Signing & Capabilities**, select your own development team and choose a unique bundle identifier. Connect the iPhone and build/install using Xcode. No signing certificates, provisioning profiles, personal team identifiers or account credentials are supplied.

The phone must support device-owner authentication (Face ID, Touch ID or passcode). The app relocks on app switching and covers the app-switcher snapshot. Authentication alone does not establish government identity.

## Change the fictional data and images

All three editable demo files are in **`TEST FILES CHANGE FOR DEPLOYMENT/`**:

- `TEST_FILE_ONLY.swift` contains the demo identity and two licence settings. Set `licenceType` to `1` for learner, `2` for restricted or `3` for full. Set `conditions` to `"0"` for standard stage rules only, or join extra condition numbers as a string such as `"1-2"`.
- `demo-portrait.jpg`: bundled fictional portrait, recommended 600 × 800 pixels.
- `demo-signature.png`: bundled TEST signature, recommended 600 × 180 pixels; transparent PNG preferred.

Image size/format requirements are documented above the settings in the Swift file. Keep the current image filenames, rebuild and reinstall after replacement. The loader supports bundled filenames and readable local paths; it does not fetch remote API URLs. The TEST lettering is embedded in the supplied image files. Replacement images are displayed as supplied.

The licence age badge compares the fictional DOB with the current date in New Zealand. The kōwhai foil responds to device tilt. Simulator motion is an automatic visual preview. The stars repeat a slow ordered fade and restart on tap. Reduce Motion keeps a gentler opacity/colour response.

## Licence classes and conditions

Classes 1 (car) and 6 (motorcycle) support learner, restricted and full. Classes 2–5 (heavy vehicles) support learner and full. The demo uses blue for learner, yellow for restricted and green for full. The first configured class controls the main card colour on mixed-stage licences, and each class on the details page has its own stage label, colour and conditions. Full classes omit the `F` suffix on the card. [NZTA class limits and exceptions](https://www.nzta.govt.nz/assets/resources/factsheets/11/docs/11-driver-licence-classes.pdf) · [NZTA card colours](https://www.nzta.govt.nz/driver-licences/your-driver-licence-explained).

The two rollout settings configure the bundled Class 1 car licence. Other NZ vehicle classes remain available in the model for custom fixtures. `conditions: "1-2"` adds corrective lenses and automatic transmission only to the standard stage rules. The numeric shortcuts are specific to NZWallet. The details page shows the corresponding NZTA letter code beside each condition. [NZTA Driver Check condition codes](https://nzta.govt.nz/driver-licences/driver-check/help).

The conditions are standard stage summaries. Individual conditions, exemptions and general road rules still apply. The prototype's `A`, `B`, `C` and `CE` category labels are illustrative and the NZ-prefixed codes in the demonstration mDL carry the exact demo class and stage. [Car learner](https://www.nzta.govt.nz/driver-licences/apply-for-a-car-licence/how-to-get-a-learner-licence) · [Car restricted](https://www.nzta.govt.nz/driver-licences/apply-for-a-car-licence/how-to-get-a-restricted-licence) · [Motorcycle learner](https://nzta.govt.nz/driver-licences/other-licence-classes-and-endorsements/motorcycles/learner-licence) · [Motorcycle restricted](https://www.nzta.govt.nz/driving-skills/learn-to-drive/roadcode/motorcycle-code/about-driver-licences/stage-2-restricted-licence) · [Heavy vehicle learner](https://nzta.govt.nz/driving-skills/learn-to-drive/roadcode/heavy-vehicle-road-code/licence-and-study-guide/about-driver-licences/how-to-get-your-heavy-vehicle-driver-licence/stage-1-learner-licence).

## Verify a demo licence offline

1. On the holder's iPhone, unlock NZ Wallet and open **Wallet → Show QR code to a verifier**.
2. On a second iPhone with NZ Wallet 2.0, unlock the app and tap **Scan** between **Wallet** and **Services** in the bottom bar. Allow the camera and Bluetooth permissions when prompted, then scan the holder's code. Keep both phones nearby with their screens open.
3. The holder approves sharing the age band. The checker shows **Verified by NZWallet** with **18 or older** or **Under 18**, or **Not verified** with the reason.

The QR starts an encrypted Bluetooth session. The public checker requests one signed Boolean (whether the fictional holder is at least 18). The name, date of birth, portrait and licence number are excluded from that request. Signing and checking run on the phones without internet, accounts, Claude or a government API. Wallets share a built-in test issuer root, so this result applies to fictional demo data only.

## Run the core tests

```sh
./Tests/run.sh
```

Run on macOS with Xcode command-line tools. The script builds in a temporary directory and removes its output. It covers class stages, selective age disclosure, both age bands, missing or malformed signed age claims, untrusted credentials, replay, expiry, image loading, age boundaries, lock state, tilt mapping and star timing. The protocol test uses an in-memory transport. Use two physical iPhones for a camera and Bluetooth check.

## Connect an API

See [docs/API_INTEGRATION.md](docs/API_INTEGRATION.md) for the proposed client structure, field contract, authenticated image retrieval and issuer integration.

**Connecting a JSON database endpoint does not turn this demo into an official credential.** Production needs an authorised issuer, verified signed credentials, device binding, trusted issuer configuration, status/revocation handling, protected storage and independent review. Issuer private keys must remain on the server.

## Current limits

- No government login, production API, payment or submission backend.
- Service screens do not submit applications, make bookings or take payments.
- The issuer and trust setup are local test implementations; the device can generate demo credentials.
- Developer attack simulations remain in source with hidden UI entry points.
- Real two-phone Bluetooth and cross-vendor acceptance are not established by the included tests.
- The existing te reo Māori translation is a machine draft requiring fluent review. English is the fallback for new summaries pending translation.
- This is not hardened or approved for handling real identity data.

## Licence

Original project source, documentation and original graphics are licensed under **GNU GPL version 3 only** (`GPL-3.0-only`); see [LICENSE](LICENSE). The software is provided without warranty.

The bundled **Public Sans** font files remain under their separately included [SIL Open Font License 1.1](Resources/Fonts/PublicSans-OFL.txt). That font licence is retained and is not replaced by GPLv3. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

Names and references to government services do not imply affiliation or endorsement.

## Contributors

- [JacksonYowe](https://github.com/JacksonYowe) — project owner, direction, requirements and testing.
- **Claude Code** — AI-assisted development.
- **Codex** — AI-assisted development, testing, documentation and release preparation.

Claude Code and Codex are credited as AI development tools, not human maintainers. Their inclusion does not imply endorsement by their providers.
