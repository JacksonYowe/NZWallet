// SPDX-License-Identifier: GPL-3.0-only
import Foundation

/// App-wide input for previews, simulator demos and both credential formats.
/// Pass a copy to WalletStore(appData:) to render another fictional test fixture.
struct SharedAppData: Codable, Equatable {
    var licence: DemoLicenceData

    static let demo = SharedAppData(licence: .current)
}

/// All changeable fields of the fictional demo driver licence.
/// Dates use ISO `yyyy-MM-dd`.
struct DemoLicenceData: Codable, Equatable {
    // MARK: Identity
    var surname: String
    var firstNames: String
    /// Date of birth, `yyyy-MM-dd`.
    var dateOfBirth: String

    // MARK: Document
    var licenceNumber: String
    var cardVersion: String
    /// Issue date, `yyyy-MM-dd`.
    var issueDate: String
    /// Expiry date printed on the card, `yyyy-MM-dd`.
    var expiryDate: String

    // MARK: Driving entitlements
    /// New Zealand driving entitlements for this fictional licence.
    var classes: [DrivingClass] = []
    var additionalConditions: [AdditionalLicenceCondition]? = nil
    var rolloutIssue: RolloutIssue? = nil
    /// Endorsements (P, V, I, …). Empty means none.
    var endorsements: [String]
    var isOrganDonor: Bool
    var demeritPoints: Int

    // MARK: Residence (not printed on the NZ card; shown on the details / verifier side)
    var residentialAddress: String
    var nationality: String

    // MARK: Issuer labels (shown on the licence, replaced by the real authority in production)
    var issuingCountry: String        // ISO 3166 alpha-2
    var issuingAuthority: String

    // MARK: Render images
    /// PNG/JPEG file path, e.g. "/path/to/demo-portrait.jpg".
    /// Absolute paths work where the app can read them (Mac/simulator).
    /// On iPhone, use a bundled relative filename or an accessible app-container path.
    /// Bundled demo files go in TEST FILES CHANGE FOR DEPLOYMENT/; rerun xcodegen generate after adding them.
    /// Recommended: 600 x 800 px, 3:4 portrait, upright, sRGB, under 2 MB.
    /// The card crops to fill; the mDL uses the same image converted to JPEG.
    /// nil, missing or unreadable files use the fictional silhouette.
    var portraitImagePath: String? = nil

    /// PNG/JPEG file path, e.g. "/path/to/demo-signature.png".
    /// Mac paths are not accessible from a physical iPhone. For iPhone builds,
    /// bundle the file in TEST FILES CHANGE FOR DEPLOYMENT/ and use its relative filename instead.
    /// Recommended: transparent PNG, 600 x 180 px, dark strokes, sRGB, under 1 MB.
    /// Keep whitespace tight around the signature; the card fits without cropping.
    /// nil, missing or unreadable files use an illustrated fictional sample signature.
    var signatureImagePath: String? = nil

    // MARK: Derived
    var fullName: String { "\(firstNames) \(surname)" }
    /// NZTA omits the F suffix when displaying a full class on a card.
    var classesDisplay: String { classes.map(\.cardCode).joined(separator: ", ") }
    /// The first class sets the demo card palette for mixed-stage licences.
    var cardStage: LicenceStage? { classes.first?.stage }
    var conditionCodes: [String] { (additionalConditions ?? []).map(\.nztaCode) }
    var endorsementsDisplay: String { endorsements.isEmpty ? "none" : endorsements.joined(separator: ", ") }

    /// Parses a `yyyy-MM-dd` demo date (UTC). Falls back to today on a typo.
    static func date(_ iso: String) -> Date {
        parsedDate(iso, in: .gmt) ?? Date()
    }

    static let newZealandTime = TimeZone(identifier: "Pacific/Auckland")!

    /// Keep the existing numeric display API. The signed age check uses the optional
    /// result directly so an invalid date cannot become an under-18 assertion.
    static func age(_ dob: String, now: Date = Date(), timeZone: TimeZone = newZealandTime) -> Int {
        validatedAge(dob, now: now, timeZone: timeZone) ?? 0
    }

    static func validatedAge(_ dob: String, now: Date, timeZone: TimeZone = newZealandTime) -> Int? {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let today = calendar.startOfDay(for: now)
        guard let birth = parsedDate(dob, in: timeZone), birth <= today else { return nil }
        return calendar.dateComponents([.year], from: birth, to: today).year
    }

    static func parsedDate(_ value: String, in timeZone: TimeZone) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = timeZone
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.isLenient = false
        guard let date = formatter.date(from: value), formatter.string(from: date) == value else { return nil }
        return date
    }

    var validityInNewZealand: DateInterval? {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = Self.newZealandTime
        guard let from = Self.parsedDate(issueDate, in: calendar.timeZone),
              let expiryDay = Self.parsedDate(expiryDate, in: calendar.timeZone),
              from <= expiryDay,
              let nextDay = calendar.date(byAdding: .day, value: 1, to: expiryDay) else { return nil }
        return DateInterval(start: from, end: nextDay.addingTimeInterval(-1))
    }
}
