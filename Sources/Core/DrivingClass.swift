// SPDX-License-Identifier: GPL-3.0-only
import Foundation

enum LicenceStage: String {
    case learner = "L"
    case restricted = "R"
    case full = "F"
}

enum AdditionalLicenceCondition: Int, Codable, Identifiable {
    case correctingLenses = 1
    case automaticOnly = 2
    case adaptedVehicle = 3
    case hearingAid = 4
    case noNightDriving = 5
    case driverSideMirror = 6
    case handControls = 7
    case bothSideMirrors = 8

    var id: Self { self }

    var nztaCode: String {
        switch self {
        case .correctingLenses: "B"
        case .automaticOnly: "I"
        case .adaptedVehicle: "C"
        case .hearingAid: "D"
        case .noNightDriving: "F"
        case .driverSideMirror: "A"
        case .handControls: "H"
        case .bothSideMirrors: "U"
        }
    }

    static func parse(_ selection: String) -> [Self]? {
        let values = selection.split(separator: "-", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        if values == ["0"] { return [] }

        var selected: [Self] = []
        var seen: Set<Self> = []
        for value in values {
            guard let number = Int(value), String(number) == value,
                  let condition = Self(rawValue: number) else { return nil }
            if seen.insert(condition).inserted { selected.append(condition) }
        }
        return selected.isEmpty ? nil : selected
    }
}

extension DemoLicenceData {
    enum RolloutIssue: String, Codable {
        case licenceType, conditions
    }

    func withDrivingLicence(licenceType: Int, conditions: String) -> Self {
        var data = self
        let carStages: [DrivingClass] = [.class1Learner, .class1Restricted, .class1Full]
        guard (1...carStages.count).contains(licenceType) else {
            data.rolloutIssue = .licenceType
            return data
        }
        guard let selected = AdditionalLicenceCondition.parse(conditions) else {
            data.rolloutIssue = .conditions
            return data
        }

        data.rolloutIssue = nil
        data.classes = [carStages[licenceType - 1]] + classes.filter { $0.nzClass != "1" }
        data.additionalConditions = selected.isEmpty ? nil : selected
        return data
    }

    /// Valid NZ class and stage pairs. Classes 2–5 have no restricted stage.
    enum DrivingClass: String, CaseIterable, Codable, Identifiable {
        case class1Learner = "1L", class1Restricted = "1R", class1Full = "1F"
        case class2Learner = "2L", class2Full = "2F"
        case class3Learner = "3L", class3Full = "3F"
        case class4Learner = "4L", class4Full = "4F"
        case class5Learner = "5L", class5Full = "5F"
        case class6Learner = "6L", class6Restricted = "6R", class6Full = "6F"

        var id: String { rawValue }
        var nzClass: String { String(rawValue.prefix(1)) }
        var stage: LicenceStage {
            switch self {
            case .class1Learner, .class2Learner, .class3Learner, .class4Learner, .class5Learner, .class6Learner:
                .learner
            case .class1Restricted, .class6Restricted:
                .restricted
            default:
                .full
            }
        }
        var cardCode: String { stage == .full ? nzClass : rawValue }

        // Prototype category labels only. The exact NZ entitlement is the NZ-prefixed code.
        var iso: String {
            switch self {
            case .class1Learner, .class1Restricted, .class1Full: "B"
            case .class2Learner, .class2Full, .class4Learner, .class4Full: "C"
            case .class3Learner, .class3Full, .class5Learner, .class5Full: "CE"
            case .class6Learner, .class6Restricted, .class6Full: "A"
            }
        }

        var conditionKeys: [String] {
            switch self {
            case .class1Learner:
                ["carLimits", "supervisor", "carPlates", "passengerConsent", "learnerMoped"]
            case .class1Restricted:
                ["carLimits", "restrictedTractors", "carHours", "carPassengers", "automatic"]
            case .class1Full:
                ["fullCarLimits", "full"]
            case .class2Learner, .class3Learner, .class4Learner, .class5Learner:
                ["class\(nzClass)Scope", "supervisor", "passengerConsent"]
            case .class2Full, .class3Full, .class4Full, .class5Full:
                ["class\(nzClass)Scope", "full"]
            case .class6Full:
                ["full"]
            case .class6Learner:
                ["rideHours", "lams", "noPillion", "noTow", "rearPlate"]
            case .class6Restricted:
                ["rideHours", "lams", "noPillion", "noTow"]
            }
        }

        // Preserve the existing demo-data JSON shape.
        private enum CodingKeys: String, CodingKey { case iso, nzClass, stage }

        init(from decoder: Decoder) throws {
            let fields = try decoder.container(keyedBy: CodingKeys.self)
            let number = try fields.decode(String.self, forKey: .nzClass)
            let stage = try fields.decode(String.self, forKey: .stage)
            guard let drivingClass = Self(rawValue: number + stage) else {
                throw DecodingError.dataCorruptedError(forKey: .stage, in: fields, debugDescription: "Invalid NZ licence class or stage")
            }
            self = drivingClass
        }

        func encode(to encoder: Encoder) throws {
            var fields = encoder.container(keyedBy: CodingKeys.self)
            try fields.encode(iso, forKey: .iso)
            try fields.encode(nzClass, forKey: .nzClass)
            try fields.encode(stage.rawValue, forKey: .stage)
        }
    }
}
