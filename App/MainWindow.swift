import Agent
import Core
import SwiftUI

/// The ledger: the table of bookings with the intake strip above and the
/// totals footer below. The inspector beside it belongs to `WorkspaceView`.
struct MainWindow: View {
    @Bindable var model: AppModel
    @State private var toDelete: [Buchung] = []
    @SceneStorage("columns") private var columns: TableColumnCustomization<Buchung>

    var body: some View {
        let rows = model.visible
        VStack(spacing: 0) {
            if model.messages.isEmpty == false {
                IntakeMessages(model: model)
                Divider()
            }
            ledgerTable(rows)
                // Without this an active filter leaves a blank table that
                // looks like lost data.
                .overlay {
                    if rows.isEmpty, model.isFiltered {
                        ContentUnavailableView {
                            Label("Keine passenden Buchungen", systemImage: "line.3.horizontal.decrease.circle")
                        } description: {
                            Text("Filter oder Suche blenden alle Buchungen aus.")
                        } actions: {
                            Button("Alle anzeigen") { model.clearFilters() }
                        }
                    }
                }
            Divider()
            Footer(totals: Overview.totals(rows))
        }
        .toolbar { toolbarItems }
        // The table shrinks with the inspector; only the Unternehmen column gives.
        .frame(minWidth: WorkspaceView.tableMinimumWidth)
        // The Delete key and the context menu take the same way out.
        .onDeleteCommand {
            guard model.deleteLocked == false else { return }
            toDelete = model.selectedBookings
        }
        .confirmationDialog(
            deleteConfirmationTitle,
            isPresented: deleteConfirmationPresented
        ) {
            Button("Löschen", role: .destructive) { model.delete(toDelete) }
                .disabled(model.deleteLocked)
        } message: {
            Text(deleteConfirmationMessage)
        }
        .alert("Fehler", isPresented: $model.showsError, presenting: model.errorMessage) { _ in
            Button("OK") {}
        } message: { text in
            Text(text)
        }
    }

    private func ledgerTable(_ rows: [Buchung]) -> some View {
        Table(rows, selection: selectionBinding, sortOrder: $model.sortOrder, columnCustomization: $columns) {
            TableColumn("Unternehmen", value: \.unternehmen) { buchung in
                HStack(spacing: 8) {
                    Image(systemName: buchung.categorySymbol)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.secondary)
                        .frame(width: 22, height: 22)
                        .help(buchung.categoryName.isEmpty ? "Keine Kategorie" : buchung.categoryName)
                        .overlay(alignment: .bottomTrailing) { reviewBadge(buchung) }
                    VStack(alignment: .leading, spacing: 1) {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(buchung.unternehmen)
                                .fontWeight(.semibold)
                                .lineLimit(1)
                            if buchung.belege.isEmpty == false {
                                Image(systemName: "paperclip")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .help("Beleg vorhanden")
                            }
                        }
                        Text(buchung.secondaryLine)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .ledgerCell()
            }
            .width(min: 160, ideal: 200)
            .customizationID("unternehmen")
            .disabledCustomizationBehavior(.visibility)

            TableColumn("Datum", value: \.datum) { buchung in
                Text(buchung.datum.formatted)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .ledgerCell()
            }
            .width(84)
            .customizationID("datum")

            TableColumn("Betrag", value: \.signedAmount) { buchung in
                Text(buchung.signedAmount.formatted)
                    .monospacedDigit()
                    // Income is green; expenses stay in the primary text color.
                    .foregroundStyle(buchung.richtung == .einnahme ? Color.green : Color.primary)
                    .ledgerCell(.trailing)
            }
            .width(84)
            .alignment(.trailing)
            .customizationID("betrag")

            // The label remains a button so clicking it keeps the existing
            // one-click payment behavior without taking selection from the row.
            TableColumn("Bezahlt") { buchung in
                Button {
                    model.togglePayment(buchung)
                } label: {
                    PaymentLabel(status: buchung.zahlungsstand)
                }
                .buttonStyle(.borderless)
                .help(buchung.zahlungsstand.name)
                .ledgerCell()
            }
            .width(84)
            .customizationID("zahlung")

            TableColumn("Status") { buchung in
                ReviewStatusLabel(
                    status: buchung.reviewStatus(profile: model.currentProfile),
                    highlightsMissingInput: highlightsMissingInput(buchung)
                )
                .ledgerCell()
            }
            .width(84)
            .customizationID("status")
            // The badge on the category symbol carries it by default.
            .defaultVisibility(.hidden)

            TableColumn("Kategorie", value: \.categoryName)
                .width(min: 100, ideal: 150)
                .customizationID("kategorie")
                .defaultVisibility(.hidden)

            TableColumn("Steuersatz", value: \.highestTaxRate) { buchung in
                Text(buchung.taxRateText).monospacedDigit()
            }
            .width(90)
            .customizationID("steuersatz")
            .defaultVisibility(.hidden)

            TableColumn("Art", value: \.art.name)
                .width(110)
                .customizationID("art")
                .defaultVisibility(.hidden)
        }
        .contextMenu(forSelectionType: Buchung.ID.self) { ids in
            let selectedIDs = Set(ids.compactMap(\.self))
            if selectedIDs.isEmpty == false {
                Button("Löschen", role: .destructive) {
                    guard model.deleteLocked == false else { return }
                    model.selection = selectedIDs
                    toDelete = model.selectedBookings
                }
                .disabled(model.deleteLocked)
            }
        }
    }

    private func highlightsMissingInput(_ buchung: Buchung) -> Bool {
        buchung.id.map { model.agentCreatedBookingIDs.contains($0) } == true
            && ValidationRules.issues(buchung, profile: model.currentProfile).isEmpty == false
    }

    /// Only a booking that still needs attention carries a badge, so the
    /// reviewed majority stays quiet.
    @ViewBuilder private func reviewBadge(_ buchung: Buchung) -> some View {
        let status = buchung.reviewStatus(profile: model.currentProfile)
        if status != .geprueft {
            Image(systemName: status.symbol)
                .font(.system(size: 9, weight: .bold))
                .symbolRenderingMode(.palette)
                .foregroundStyle(.white, badgeColor(buchung, status, highlighted: highlightsMissingInput(buchung)))
                .offset(x: 3, y: 2)
                .help(([status.name] + buchung.offenePruefhinweise.map(\.text)).joined(separator: "\n"))
        }
    }

    /// Orange asks for a review; a missing receipt and an agent booking without
    /// check hints stay neutral. Missing agent input is red either way.
    private func badgeColor(_ buchung: Buchung, _ status: ReviewStatus, highlighted: Bool) -> Color {
        if highlighted {
            return .red
        }
        return status == .zuPruefen && buchung.pruefhinweise != [] ? .orange : .secondary
    }

    /// Stored rows always have an id. The table still sees the optional id from
    /// `Buchung`, so selection drops the impossible nil value at the boundary.
    private var selectionBinding: Binding<Set<Buchung.ID>> {
        Binding(
            get: { Set(model.selection.map { Optional($0) }) },
            set: { model.selection = Set($0.compactMap(\.self)) }
        )
    }

    private var deleteConfirmationPresented: Binding<Bool> {
        Binding(
            get: { toDelete.isEmpty == false },
            set: {
                if $0 == false {
                    toDelete = []
                }
            }
        )
    }

    private var deleteConfirmationTitle: String {
        toDelete.count == 1 ? "Buchung löschen?" : "Buchungen löschen?"
    }

    private var deleteConfirmationMessage: String {
        if let buchung = toDelete.first, toDelete.count == 1 {
            return "„\(buchung.titel)“ wird endgültig entfernt, mit Belegen, die keine andere Buchung trägt."
        }
        return "\(toDelete.count) Buchungen werden endgültig entfernt, mit Belegen, die keine verbleibende Buchung trägt."
    }

    @ToolbarContentBuilder private var toolbarItems: some ToolbarContent {
        // Visible for as long as there is something in the queue.
        if model.progress.visible {
            IntakeProgress()
        }
        ToolbarItem(placement: .primaryAction) {
            Picker("Richtung", selection: $model.filter) {
                ForEach(BookingFilter.allCases) { Text($0.name).tag($0) }
            }
            .pickerStyle(.menu)
            .labelsHidden()
        }
        ToolbarItem(placement: .primaryAction) {
            Menu {
                Picker("Status", selection: $model.reviewFilter) {
                    ForEach(ReviewFilter.allCases) { Text($0.menuTitle).tag($0) }
                }
            } label: {
                Label(
                    "Status",
                    systemImage: model.reviewFilter != .alle
                        ? "line.3.horizontal.decrease.circle.fill"
                        : "line.3.horizontal.decrease.circle"
                )
            }
            .pickerStyle(.inline)
            .menuIndicator(.hidden)
            .help("Status")
        }
        // The same two actions as on the start page, in the same place.
        ToolbarItem(placement: .primaryAction) {
            Button("Neue Buchung", systemImage: "plus") { model.createBooking() }
        }
        ToolbarItem(placement: .primaryAction) {
            Button("Export", systemImage: "square.and.arrow.up") {
                model.exportPeriod = nil
                model.exportVisible = true
            }
        }
    }
}

private extension View {
    /// The table has no row height of its own, every cell carries it.
    func ledgerCell(_ alignment: Alignment = .leading) -> some View {
        frame(maxWidth: .infinity, minHeight: 40, alignment: alignment)
    }
}

/// What the intake had to say: files that stayed in the inbox and short notes
/// about files that were already there. The strip is only there while there is
/// something in it.
private struct IntakeMessages: View {
    let model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(model.messages) { message in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Image(systemName: message.kind == .failure ? "exclamationmark.triangle.fill" : "info.circle")
                        .foregroundStyle(message.kind == .failure ? Color.orange : .secondary)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(message.name).fontWeight(.medium)
                        Text(message.text)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                    Spacer()
                    if message.kind == .failure {
                        Button("Erneut versuchen") { model.retry(message) }
                        Button("Verwerfen") { model.discard(message) }
                    } else {
                        Button("Schließen", systemImage: "xmark") { model.discard(message) }
                            .labelStyle(.iconOnly)
                            .buttonStyle(.borderless)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.quaternary.opacity(0.4))
    }
}

private struct PaymentLabel: View {
    let status: Zahlungsstand

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: status.symbol)
                .foregroundStyle(status == .bezahlt ? Color.green : Color.secondary)
            Text(status.name)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }
}

private struct ReviewStatusLabel: View {
    let status: ReviewStatus
    let highlightsMissingInput: Bool

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: status.symbol)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(status == .geprueft ? Color.green : highlightsMissingInput ? .red : .secondary)
            Text(status.name)
                .foregroundStyle(.primary)
                .lineLimit(1)
        }
    }
}

private extension ReviewStatus {
    var symbol: String {
        switch self {
        case .geprueft: "checkmark.circle.fill"
        case .zuPruefen: "exclamationmark.circle.fill"
        case .belegFehlt: "xmark.circle.fill"
        }
    }

    var name: String {
        switch self {
        case .geprueft: "Geprüft"
        case .zuPruefen: "Zu prüfen"
        case .belegFehlt: "Beleg fehlt"
        }
    }
}

/// Income, expenses and balance of the rows the table currently shows.
private struct Footer: View {
    let totals: Totals

    var body: some View {
        HStack(spacing: 24) {
            Spacer()
            value("Einnahmen", totals.einnahmen)
            value("Ausgaben", totals.ausgaben)
            value("Saldo", totals.saldo)
        }
        .font(.callout)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private func value(_ titel: String, _ betrag: Cent) -> some View {
        HStack(spacing: 6) {
            Text(titel).foregroundStyle(.secondary)
            Text(betrag.formatted).monospacedDigit()
        }
    }
}

extension Buchung {
    /// The first line of the Unternehmen column: the counterparty, or the title when
    /// there is none.
    var unternehmen: String {
        if let name = gegenparteiName, name.isEmpty == false {
            return name
        }
        return titel.isEmpty ? "Ohne Titel" : titel
    }

    /// The caption under it. It is always there, so every row keeps the same
    /// height; a space holds the line when the title is already the first one.
    var secondaryLine: String {
        guard let name = gegenparteiName, name.isEmpty == false else { return " " }
        return titel.isEmpty ? "Ohne Titel" : titel
    }

    /// Income counts positive and an expense negative, in the column as in the
    /// sort order.
    var signedAmount: Cent {
        richtung == .einnahme ? brutto : -brutto
    }

    var categoryName: String {
        kategorie.map(Kategorie.name) ?? ""
    }

    var categorySymbol: String {
        Kategorie.symbol(kategorie)
    }

    var highestTaxRate: Decimal {
        positionen.map(\.steuersatz).max() ?? 0
    }

    var taxRateText: String {
        let saetze = Set(positionen.map(\.steuersatz)).sorted()
        return saetze.isEmpty ? "" : saetze.map { "\($0)" }.joined(separator: "/") + " %"
    }
}

extension Zahlungsstand {
    var symbol: String {
        switch self {
        case .offen: "circle"
        case .bezahlt: "checkmark.circle.fill"
        }
    }

    var name: String {
        switch self {
        case .offen: "Offen"
        case .bezahlt: "Bezahlt"
        }
    }
}

extension Art {
    var name: String {
        switch self {
        case .rechnung: "Rechnung"
        case .beleg: "Beleg"
        case .gutschrift: "Gutschrift"
        case .steuerzahlung: "Steuerzahlung"
        case .nurZahlung: "Nur Zahlung"
        case .ignoriert: "Ignoriert"
        case .sonstiges: "Sonstiges"
        }
    }
}
