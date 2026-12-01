// SPDX-License-Identifier: GPL-3.0-only
extension DemoLicenceData {
    // ------------------------------------------------------------------------
    //  THE DEMO IDENTITY. Fictional. Edit here to change the whole app's demo.
    // ------------------------------------------------------------------------
    static let current = DemoLicenceData(
        surname: "Citizen",
        firstNames: "Jane Smith",
        dateOfBirth: "2000-09-29",
        licenceNumber: "DE123456",
        cardVersion: "141",
        issueDate: "2024-05-30",
        expiryDate: "2034-05-30",
        endorsements: [],
        isOrganDonor: true,
        demeritPoints: 0,
        residentialAddress: "12 Sample Street, Thorndon, Wellington 6011",
        nationality: "NZ",
        issuingCountry: "NZ",
        issuingAuthority: "NZWallet local issuer",
        // Portrait: PNG/JPEG, ideally 600 x 800 px (3:4), upright sRGB, under 2 MB.
        // Bundled in the app: replace TEST FILES CHANGE FOR DEPLOYMENT/demo-portrait.jpg to change it.
        // This filename works on iPhone offline; no Mac path is needed.
        portraitImagePath: "demo-portrait.jpg",
        // Signature: transparent PNG preferred (JPEG also supported),
        // ideally 600 x 180 px, dark strokes, tightly cropped, under 1 MB.
        // Bundled in the app: replace TEST FILES CHANGE FOR DEPLOYMENT/demo-signature.png to change it.
        // Keep this filename; rebuild and reinstall to send the new image to iPhone.
        signatureImagePath: "demo-signature.png"
    ).withDrivingLicence(
        // Class 1 car: 1 = learner (blue), 2 = restricted (yellow), 3 = full (green).
        licenceType: 3,
        // "0" = standard stage rules only. Join extra conditions with "-", e.g. "1-2".
        // 1 = correcting lenses (B), 2 = automatic transmission only (I).
        // 3 = adapted vehicle (C), 4 = hearing aid (D), 5 = no night driving (F).
        // 6 = driver's side mirror (A), 7 = hand controls (H), 8 = mirrors on both sides (U).
        conditions: "0"
    )
}
