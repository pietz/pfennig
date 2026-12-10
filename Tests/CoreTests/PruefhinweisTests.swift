@testable import Core
import Foundation
import GRDB
import Testing

private func tool() throws -> (Repository, SQLTool) {
    let repository = try Repository.inMemory()
    try repository.saveProfile(Profil())
    return try (repository, SQLTool(repository))
}

/// A complete domestic expense with the given hints column value.
private func buchung(_ hinweise: String?) -> String {
    let value = hinweise.map { "'\($0)'" } ?? "NULL"
    return """
    INSERT INTO buchungen (richtung, art, datum, titel, kategorie, positionen, steuerbehandlung, pruefhinweise)
    VALUES ('ausgabe', 'beleg', '2026-09-01', 'Strom', 'software',
        '[{"netto": 10000, "steuersatz": 19, "steuer": 1900}]', 'inland', \(value))
    """
}

private let kategorieHinweis = #"[{"feld": "kategorie", "grund": "Software oder Bürobedarf"}]"#

@Test func agentMussJedeBuchungEinschaetzen() throws {
    let (repository, tool) = try tool()
    #expect(tool.execute(buchung(nil)).text.contains("pruefhinweise fehlt"))
    #expect(tool.execute(buchung(#"[{"feld": "farbe", "grund": "x"}]"#)).text.contains("unbekannte Felder: farbe"))
    #expect(tool.execute(buchung(#"[{"feld": "kategorie", "grund": " "}]"#)).text.contains("braucht einen grund"))
    #expect(tool.execute(buchung("kein json")).text.contains("pruefhinweise"))
    #expect(try repository.allBookings().isEmpty)

    #expect(tool.execute(buchung("[]")).touched == [1])
    #expect(tool.execute(buchung(kategorieHinweis)).touched == [2])
    let saved = try repository.allBookings().sorted { $0.id! < $1.id! }
    #expect(saved[0].pruefhinweise == [])
    #expect(saved[1].pruefhinweise == [Pruefhinweis(feld: "kategorie", grund: "Software oder Bürobedarf")])
}

@Test func keineEntwarnungBeiFehlendenPflichtangaben() throws {
    let (repository, tool) = try tool()
    let ohneSteuer = """
    INSERT INTO buchungen (richtung, art, datum, titel, kategorie, positionen, pruefhinweise)
    VALUES ('ausgabe', 'beleg', '2026-09-01', 'Strom', 'software',
        '[{"netto": 10000, "steuersatz": 19, "steuer": 1900}]', '%@')
    """
    #expect(tool.execute(ohneSteuer.replacingOccurrences(of: "%@", with: "[]")).text.contains("Pflichtangaben"))
    let begruendet = #"[{"feld": "steuerbehandlung", "grund": "Keine Steuerangabe auf dem Beleg"}]"#
    #expect(tool.execute(ohneSteuer.replacingOccurrences(of: "%@", with: begruendet)).touched == [1])
    #expect(try repository.allBookings().first?.steuerbehandlung == nil)
}

@Test func bestaetigungVerbrauchtDieHinweiseUndDasProtokollBehaeltSie() throws {
    let (repository, tool) = try tool()
    _ = tool.execute(buchung(kategorieHinweis))
    try repository.confirm(id: 1)

    let confirmed = try #require(try repository.allBookings().first)
    #expect(confirmed.geprueftAm != nil)
    #expect(confirmed.pruefhinweise == nil)
    #expect(confirmed.offenePruefhinweise.isEmpty)
    let log = try repository.database
        .read { try Aktivitaet.fetchAll($0, sql: "SELECT * FROM aktivitaeten ORDER BY id") }
    #expect(log.last?.vorher?.pruefhinweise?.first?.feld == "kategorie")
}

@Test func nutzeraenderungLaesstOffeneHinweiseStehen() throws {
    let (repository, tool) = try tool()
    _ = tool.execute(buchung(kategorieHinweis))
    var draft = try #require(try repository.allBookings().first)
    draft.titel = "Strom September"
    try repository.save(draft, akteur: .nutzer)
    #expect(try repository.allBookings().first?.offenePruefhinweise.map(\.feld) == ["kategorie"])
}

@Test func automatischeBestaetigungNurOhneHinweisUndNurWennEingeschaltet() throws {
    let (repository, tool) = try tool()
    _ = tool.execute(buchung("[]"))
    #expect(try repository.allBookings().first { $0.id == 1 }?.geprueftAm == nil)

    try repository.setAutoAccept(true)
    #expect(try repository.autoAccept())
    _ = tool.execute(buchung("[]"))
    _ = tool.execute(buchung(kategorieHinweis))
    let byID = try Dictionary(uniqueKeysWithValues: repository.allBookings().map { ($0.id!, $0) })
    #expect(byID[2]?.geprueftAm != nil)
    #expect(byID[2]?.needsReview(profile: Profil()) == false)
    #expect(byID[3]?.geprueftAm == nil)

    // A later write with a doubt takes the confirmation back.
    _ = tool.execute("UPDATE buchungen SET pruefhinweise = '\(kategorieHinweis)' WHERE id = 2")
    #expect(try repository.allBookings().first { $0.id == 2 }?.geprueftAm == nil)
}

@Test func filterUndStartZaehlenOffeneHinweise() throws {
    let (repository, tool) = try tool()
    _ = tool.execute(buchung("[]"))
    _ = tool.execute(buchung(kategorieHinweis))
    let all = try repository.allBookings()

    #expect(Overview.visible(all, filter: .alle, reviewFilter: .mitPruefhinweis, search: "").map(\.id) == [2])
    let pruefen = try #require(Start.aufgaben(all).first { $0.art == .pruefen })
    #expect(pruefen.anzahl == 2)
    #expect(pruefen.mitPruefhinweis == 1)
}

@Test func alteProtokollzeilenOhneHinweiseBleibenLesbar() throws {
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601
    encoder.keyEncodingStrategy = .convertToSnakeCase
    let current = try encoder.encode(Buchung(
        richtung: .ausgabe,
        art: .beleg,
        datum: LocalDate(jahr: 2026, monat: 9, tag: 1),
        titel: "Alt"
    ))
    var object = try #require(try JSONSerialization.jsonObject(with: current) as? [String: Any])
    object.removeValue(forKey: "pruefhinweise")
    let old = try JSONSerialization.data(withJSONObject: object)

    let decoded = try Aktivitaet.databaseJSONDecoder(for: "vorher").decode(Buchung.self, from: old)
    #expect(decoded.titel == "Alt")
    #expect(decoded.pruefhinweise == nil)
}
