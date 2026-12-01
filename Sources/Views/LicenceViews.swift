// SPDX-License-Identifier: GPL-3.0-only
import SwiftUI

/// Field as printed on the card: English label with te reo Māori, then the value.
/// Numbers follow the usual driving-licence field numbering (1 surname, 2 first names, …).
struct CardField: View {
    var number: String? = nil
    let en: String
    let mi: String
    let value: String
    var big = false

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(verbatim: [number.map { "\($0)." }, "\(en) · \(mi)"].compactMap { $0 }.joined(separator: " "))
                .font(.gov(size: 9, weight: .semibold))
                .foregroundStyle(Color.govMuted)
            Text(verbatim: value)
                .font(.gov(size: big ? 16 : 13, weight: big ? .bold : .semibold))
                .foregroundStyle(Color.govInk)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

extension LicenceStage {
    var cardAccent: Color {
        switch self {
        case .learner: Color(red: 0.12, green: 0.31, blue: 0.56)
        case .restricted: Color(red: 0.94, green: 0.77, blue: 0.27)
        case .full: Color(red: 0.12, green: 0.38, blue: 0.30)
        }
    }

    var cardPaper: Color {
        switch self {
        case .learner: Color(red: 0.91, green: 0.95, blue: 0.99)
        case .restricted: Color(red: 1.00, green: 0.97, blue: 0.85)
        case .full: Color(red: 0.91, green: 0.97, blue: 0.93)
        }
    }

    var cardInk: Color { self == .restricted ? .govInk : .white }
}

/// Tinted stock with fine waves and holographic foil.
private struct CardBackground: View {
    let stage: LicenceStage?

    var body: some View {
        ZStack {
            stage?.cardPaper ?? Color.govPaper
            SecurityWaves().stroke((stage?.cardAccent ?? Color.nzAccent).opacity(0.12), lineWidth: 0.6)
            // Broad, low-opacity foil lets the colour shift read across the card.
            HologramFoil(shape: Rectangle(), filled: true, strength: 0.16)
            GeometryReader { geo in
                let size = min(geo.size.height * 0.95, geo.size.width * 0.78)
                KowhaiFlower().fill(Color(red: 0.80, green: 0.63, blue: 0.16).opacity(0.15))
                    .frame(width: size, height: size)
                    .position(x: geo.size.width * 0.77, y: geo.size.height * 0.52)
                HologramFoil(shape: KowhaiFlower(), lineWidth: 1.8, filled: true, strength: 0.42)
                    .frame(width: size, height: size)
                    .position(x: geo.size.width * 0.77, y: geo.size.height * 0.52)
                KowhaiFlower().stroke(Color.nzAccent.opacity(0.20), lineWidth: 1.0)
                    .frame(width: size, height: size)
                    .position(x: geo.size.width * 0.77, y: geo.size.height * 0.52)
            }
        }
        .clipped()
    }
}

extension Credential {
    func v(_ key: String) -> String { value(key) ?? "" }
    var surnameUpper: String { v("surname").uppercased() }
    var firstNamesUpper: String { v("firstNames").uppercased() }
    var isDonor: Bool { value("donor") == "true" }
}

private struct DonorBadge: View {
    var body: some View {
        Text(verbatim: "DONOR")
            .font(.gov(size: 9, weight: .heavy)).tracking(1)
            .foregroundStyle(Color.nzAccent)
            .padding(.horizontal, 5).padding(.vertical, 2)
            .overlay(RoundedRectangle(cornerRadius: 3).stroke(Color.nzAccent, lineWidth: 1))
    }
}

/// Shared portrait bytes also feed the signed mDL, avoiding mismatched photos.
struct LicencePortrait: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: WalletStore
    var body: some View {
        if let image = UIImage(data: store.portraitJPEG) {
            Image(uiImage: image).resizable().scaledToFill().clipped()
                .accessibilityLabel(settings.t("el.portrait"))
        } else {
            PlaceholderPortrait()
        }
    }
}

private struct LicenceSignature: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: WalletStore
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: "7. Signature · Waitohu")
                .font(.gov(size: 9, weight: .semibold))
                .foregroundStyle(Color.govMuted)
            if let image = UIImage(data: store.signaturePNG) {
                Image(uiImage: image).resizable().scaledToFit()
                    .frame(width: 150, height: 45, alignment: .leading)
                    .accessibilityLabel(settings.t("licence.signatureImage"))
            }
        }
    }
}

// MARK: - Compact card (wallet list)

struct LicenceCompactCard: View {
    @EnvironmentObject private var store: WalletStore
    let credential: Credential
    var openLicence: (() -> Void)? = nil

    var body: some View {
        let c = credential
        let stage = store.appData.licence.cardStage
        VStack(spacing: 0) {
            NZCardHeader(compact: true, stage: stage)
            Button { openLicence?() } label: {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top, spacing: 12) {
                        LicencePortrait()
                            .frame(width: 66, height: 88)
                            .overlay(Rectangle().stroke(Color.govInk.opacity(0.25)))
                        VStack(alignment: .leading, spacing: 5) {
                            CardField(en: "Name", mi: "Ingoa", value: "\(c.firstNamesUpper) \(c.surnameUpper)", big: true)
                            CardField(en: "Licence no.", mi: "Tau raihana", value: c.v("licenceNumber"))
                            CardField(en: "Classes", mi: "Karaehe", value: c.v("licenceClass"))
                            CardField(en: "Expiry", mi: "Rā pau", value: c.expiresAt.map(CardDate.format) ?? "—")
                        }
                        Spacer(minLength: 0)
                    }
                    HStack {
                        AgePill(dateOfBirth: c.v("dateOfBirth"))
                        Spacer()
                        LiveClock().foregroundStyle(Color.govInk)
                    }
                }
                .padding(12)
                .background(CardBackground(stage: stage))
            }
            .buttonStyle(.plain)
            .disabled(openLicence == nil)

        }
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.govLine))
    }
}

// MARK: - Full licence (all printed fields)

struct LicenceDocument: View {
    @EnvironmentObject private var store: WalletStore
    let credential: Credential

    var body: some View {
        let c = credential
        let stage = store.appData.licence.cardStage
        VStack(spacing: 0) {
            NZCardHeader(stage: stage)
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 12) {
                    LicencePortrait()
                        .frame(width: 96, height: 128)
                        .overlay(Rectangle().stroke(Color.govInk.opacity(0.25)))
                        .overlay(alignment: .bottomTrailing) {
                            // Holographic Southern Cross over the photo corner.
                            HologramFoil(shape: NZMarkShape(), lineWidth: 1.4, strength: 0.75)
                                .frame(width: 40, height: 40)
                                .offset(x: 14, y: 10)
                        }
                    VStack(alignment: .leading, spacing: 6) {
                        CardField(number: "1", en: "Surname", mi: "Ingoa whānau", value: c.surnameUpper, big: true)
                        CardField(number: "2", en: "First names", mi: "Ingoa tuatahi", value: c.firstNamesUpper, big: true)
                        CardField(number: "3", en: "Date of birth", mi: "Rā whānau", value: CardDate.iso(c.v("dateOfBirth")))
                        if c.isDonor { DonorBadge() }
                    }
                    Spacer(minLength: 0)
                }

                HStack(alignment: .top) {
                    CardField(number: "5", en: "Licence no.", mi: "Tau raihana", value: c.v("licenceNumber"), big: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    CardField(number: "5a", en: "Card version", mi: "Putanga kāri", value: c.v("cardVersion"), big: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                HStack(alignment: .top) {
                    CardField(number: "4a", en: "Issue date", mi: "Rā tuku", value: CardDate.format(c.issuedAt))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    CardField(number: "4b", en: "Expiry", mi: "Rā pau", value: c.expiresAt.map(CardDate.format) ?? "—")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                HStack(alignment: .top) {
                    CardField(number: "9", en: "Classes", mi: "Karaehe", value: c.v("licenceClass"), big: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    CardField(number: "12", en: "Endorsements", mi: "Tohu tāpiri",
                              value: c.v("endorsements") == "none" ? "—" : c.v("endorsements"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                LicenceSignature()

                HStack(alignment: .bottom) {
                    AgePill(dateOfBirth: c.v("dateOfBirth"))
                    Spacer()
                    // Ghost image: small translucent second portrait, a standard card security feature.
                    LicencePortrait().frame(width: 24, height: 32).opacity(0.35)
                    LiveClock().foregroundStyle(Color.govInk)
                }
            }
            .padding(14)
            .background(CardBackground(stage: stage))

        }
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.govLine))
    }
}

// MARK: - Licence page

struct LicenceView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: WalletStore
    @State private var showQR = false

    private var classConditions: some View {
        GovPanel(title: settings.t("licence.classes")) {
            let licence = store.appData.licence
            let classes = licence.classes
            ForEach(Array(classes.enumerated()), id: \.offset) { index, drivingClass in
                if index > 0 { Rectangle().fill(Color.govLine).frame(height: 1) }
                HStack(alignment: .top, spacing: 12) {
                    Text(verbatim: drivingClass.cardCode)
                        .font(.gov(.title3, .heavy))
                        .foregroundStyle(drivingClass.stage.cardInk)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(drivingClass.stage.cardAccent, in: RoundedRectangle(cornerRadius: 4))
                    VStack(alignment: .leading, spacing: 7) {
                        Text(settings.t("class.\(drivingClass.nzClass)"))
                            .font(.gov(.subheadline, .semibold))
                        Text(settings.t("stage.\(drivingClass.stage.rawValue)"))
                            .font(.gov(.footnote, .semibold)).foregroundStyle(Color.govMuted)
                        ForEach(drivingClass.conditionKeys, id: \.self) { condition in
                            Label {
                                Text(settings.t("licence.condition.\(condition)"))
                                    .fixedSize(horizontal: false, vertical: true)
                            } icon: {
                                Image(systemName: "circle.fill").font(.system(size: 4))
                            }
                            .font(.gov(.footnote))
                        }
                    }
                    .foregroundStyle(Color.govInk)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(14)
            }
            if let conditions = licence.additionalConditions, !conditions.isEmpty {
                Rectangle().fill(Color.govLine).frame(height: 1)
                VStack(alignment: .leading, spacing: 8) {
                    Text(settings.t("licence.additionalConditions"))
                        .font(.gov(.subheadline, .semibold))
                    ForEach(conditions) { condition in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(verbatim: condition.nztaCode).font(.gov(.footnote, .bold))
                            Text(settings.t("licence.additionalCondition.\(condition.nztaCode)"))
                                .font(.gov(.footnote))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .foregroundStyle(Color.govInk)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
            }
            Link(destination: URL(string: "https://www.nzta.govt.nz/assets/resources/factsheets/11/docs/11-driver-licence-classes.pdf")!) {
                Label(settings.t("licence.nztaClasses"), systemImage: "arrow.up.right")
                    .font(.gov(.footnote, .semibold))
            }
            .foregroundStyle(Color.nzInk)
            .padding(14)
        }
    }

    private var backLink: some View {
        Button { dismiss() } label: {
            HStack(spacing: 3) {
                Image(systemName: "chevron.left").font(.gov(.body, .semibold))
                Text(settings.t("wallet.title"))
            }
            .foregroundStyle(Color.nzInk)
        }
        .accessibilityLabel(settings.t("wallet.title"))
    }

    var body: some View {
        ScrollView {
            if let c = store.credentials.first {
                VStack(spacing: 14) {
                    LicenceDocument(credential: c)

                    GovPanel(title: settings.t("licence.shareInPerson")) {
                        Button { showQR = true } label: {
                            Label(settings.t("detail.showQR"), systemImage: "qrcode")
                        }
                        .buttonStyle(GovButtonStyle())
                        .padding(16)
                    }

                    classConditions

                    GovPanel(title: settings.t("licence.details")) {
                        let status: String = switch c.status() {
                        case .valid: settings.t("status.valid")
                        case .expiringSoon(let d): settings.t("status.expiresInDays", d)
                        case .expired: settings.t("status.expired")
                        }
                        GovRow(label: settings.t("claim.surname"), value: c.surnameUpper)
                        GovRow(label: settings.t("claim.firstNames"), value: c.firstNamesUpper)
                        GovRow(label: settings.t("claim.dateOfBirth"), value: CardDate.iso(c.v("dateOfBirth")))
                        GovRow(label: settings.t("claim.licenceNumber"), value: c.v("licenceNumber"))
                        GovRow(label: settings.t("claim.cardVersion"), value: c.v("cardVersion"))
                        GovRow(label: settings.t("claim.licenceClass"), value: c.v("licenceClass"))
                        GovRow(label: settings.t("licence.issued"), value: CardDate.format(c.issuedAt))
                        GovRow(label: settings.t("licence.expiry"), value: c.expiresAt.map(CardDate.format) ?? "—")
                        GovRow(label: settings.t("claim.endorsements"), value: settings.display("endorsements", c.v("endorsements")))
                        GovRow(label: settings.t("claim.donor"), value: settings.display("donor", c.v("donor")))
                        GovRow(label: settings.t("licence.statusLabel"), value: status,
                               valueColor: { if case .expired = c.status() { return Color.red }; return Color(red: 0.18, green: 0.56, blue: 0.19) }(),
                               showDivider: false)
                    }

                    GovPanel(title: settings.t("licence.digital")) {
                        let sigOK = store.issuerSignatureValid(c)
                        GovRow(label: settings.t("licence.points"),
                               value: settings.t("licence.pointsValue", c.value("demeritPoints") ?? "—"))
                        GovRow(label: settings.t("detail.issuer"), value: store.appData.licence.issuingAuthority)
                        GovRow(label: settings.t("detail.signature"),
                               value: settings.t(sigOK ? "detail.sigValid" : "detail.sigInvalid"),
                               valueColor: sigOK ? Color(red: 0.18, green: 0.56, blue: 0.19) : .red)
                        GovRow(label: settings.t("detail.deviceKey"),
                               value: settings.t(store.holderKey.isHardwareBacked ? "key.secureEnclave" : "key.software"))
                        GovRow(label: settings.t("licence.lastRefreshed"),
                               value: settings.date(store.lastRefreshed, time: true), showDivider: false)
                    }

                }
                .padding(16)
            }
        }
        .background(Color.govPage)
        .refreshable { await store.refresh() }
        .govHeader(settings.t("licence.title"))
        .navigationBarBackButtonHidden(true)
        .toolbar {
            // Plain text back link instead of the round glass button.
            if #available(iOS 26.0, *) {
                ToolbarItem(placement: .topBarLeading) { backLink }
                    .sharedBackgroundVisibility(.hidden)
            } else {
                ToolbarItem(placement: .topBarLeading) { backLink }
            }
        }
        .sheet(isPresented: $showQR) {
            ShareLicenceView()
        }
    }
}
