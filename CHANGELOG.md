# Änderungen

## 0.14.0 (2026-12-10)

- Der Assistent nennt zu jeder Buchung, die er schreibt, Prüfhinweise: welches Feld er nicht eindeutig aus dem Beleg entnehmen konnte und warum. Sie stehen oben im Inspector und im Tooltip des Status in der Liste
- Neuer Statusfilter „Mit Prüfhinweis“; die Startseite nennt unter „Prüfen“, wie viele davon Hinweise tragen. Buchungen ohne Hinweis tragen einen grauen statt orangefarbenen Status
- Neue Einstellung unter „KI-Zugang“: vollständige Buchungen ohne Prüfhinweis automatisch bestätigen. Standardmäßig aus
- Notizen gehören dem Nutzer; der Assistent schreibt dort nur noch auf Bitte

Bestehende Archive brauchen vor dem ersten Start eine einmalige Korrektur mit Sicherung, siehe [docs/maintenance/0.14.0.md](docs/maintenance/0.14.0.md). Ein Fehler, den der Assistent selbst nicht bemerkt, trägt keinen Hinweis; mit der automatischen Bestätigung erscheint er nicht mehr unter „Zu prüfen“.

## 0.13.2 (2026-12-08)

- Blenden Filter oder Suche alle Buchungen aus, sagt die Tabelle das jetzt und bietet „Alle anzeigen“ an, statt leer zu bleiben
- Betragsfelder lehnen Eingaben mit fremden Zeichen ab; ein Tippfehler wie „12x34“ wird nicht mehr still als 1.234,00 € übernommen
- Das Bestätigen einer Buchung gilt nicht mehr als Änderung und löst keinen falschen Hinweis „nach Export geändert“ mehr aus
- Löschen erfasst nur noch Buchungen, die die Tabelle zeigt; eine unter „Zu prüfen“ bestätigte Buchung schließt den Inspector

## 0.13.1 (2026-11-24)

- Das Löschen eines Gesprächs im Chatverlauf fragt jetzt nach einer Bestätigung, statt es sofort endgültig zu entfernen

## 0.13.0 (2026-11-24)

- UStVA-Kennzahlen und EÜR-Zeilen im Exportfenster öffnen eine Aufschlüsselung der beteiligten Buchungen, mit direktem Sprung zur Buchung
- Der Agent kann UStVA und EÜR im Chat mit dem rein lesenden Werkzeug `steuerauswertung` aus denselben Berechnungen wie der Export beantworten
- Auftrags- und Bestellbestätigungen werden nur noch gebucht, wenn sie eine Rechnung oder Zahlung belegen; eine bloße Bestellung erzeugt keine verfrühte Vorsteuer mehr
- Ausgewählte Einstellungstabs sind im dunklen Modus besser lesbar

Eine bezahlte Auftragsbestätigung ohne ordnungsgemäße Rechnung kann weiterhin Vorsteuer zu früh ausweisen und braucht dann manuelle Korrektur. Steuerexporte bleiben auf 2026 begrenzt.

## 0.12.0 (2026-11-09)

- OpenAI oder OpenRouter unter „KI-Zugang“ auswählen, mit getrennten Schlüsseln und Einstellungen
- Modell-ID frei eingeben oder aus Vorschlägen übernehmen; Verbindung erneut prüfen
- Bestehende Gespräche behalten ihren Anbieter und ihr Modell, auch nach einer Änderung der Auswahl

Eigene Modell-IDs brauchen Werkzeug- und Dateiformatunterstützung. Native Einstellungen unter macOS 15.8.1 geprüft; OpenRouter ist mit synthetischen Antworten geprüft, noch ohne Live-Qualitätsbenchmark.

## 0.11.3 (2026-10-12)

- Der Importindikator auf Start und Buchungen hat unter macOS 26 und neuer keinen eigenen schmalen Glasrahmen mehr
- Zahlungsbeträge im Inspector haben mehr Platz; „Zahlung“ oder „Erstattung“ steht darunter statt neben dem Betrag

Unter macOS 27.0.1 nativ geprüft. Der geringe Kontrast ausgewählter Einstellungstabs im dunklen Modus bleibt bekannt und offen. Steuerexporte bleiben auf 2026 begrenzt.

## 0.11.2 (2026-10-12)

- Bekannte Vor-Chat-Archive werden beim Öffnen nach einer geprüften Datenbanksicherung transaktional korrigiert. Buchungen, Belege und alte Anfragen behalten ihre IDs
- Aufbewahrte Belege ohne Buchungsverknüpfung lassen sich erneut importieren; ein früherer Erfolg blockiert das Wiederholen nicht mehr
- Kann Pfennig das Archiv nicht öffnen, zeigt es den Fehler und den Archivpfad in einem nativen Dialog und beendet sich geordnet
- Belege werden nacheinander verarbeitet, damit ein weiterer Import bereits erfasste Buchungen sehen kann. Größere Stapel brauchen dadurch länger
- Der Agent ordnet Einnahmen und Ausgaben ausdrücklich aus Sicht des eigenen Unternehmens zu; ein wiederholt falsch eingelesener Eingangsbeleg wurde im Eval damit richtig erkannt

Die Archivkorrektur ist eine vorübergehende Ausnahme für das bekannte alte Chat-Schema, keine allgemeine Migration. Andere alte oder unerwartete Schemaformen brauchen eine abgestimmte Korrektur. Apple-KI bleibt ausschließlich ein Eval-Experiment. Steuerexporte bleiben auf 2026 begrenzt. Der Eigentümer hat den normalen App-Updatezyklus und den erneuten Vercel-Import mit diesem Build erfolgreich bestätigt.

## 0.9.0 (2026-09-22)

- Fehlende Steuerbehandlung ist eine leere Auswahl statt „Unklar“; der Agent bekommt dafür keine zusätzliche Promptanweisung
- Bestätigen setzt vollständige, gültige Pflichtangaben voraus. Entwürfe bleiben speicherbar
- Startaufgaben, Buchungsliste und Inspector nutzen dieselben Prüfregeln; alte unvollständige Bestätigungen verschwinden nicht mehr aus „Zu prüfen“
- Fehlende oder ungültige Angaben werden bei agentenerstellten Buchungen direkt am Feld rot hervorgehoben. Manuelle Entwürfe zeigen neutrale Hinweise
- Neue manuelle Buchungen starten unbestätigt; ungültig machende Änderungen erfordern erneute Bestätigung
- Leeren der Steuerbehandlung erhält vorhandene Beträge. Berechnungen und Exportpolitik bleiben erhalten

**Vor dem Update:** Bestehende 0.8.0-Datenbanken brauchen auf jedem Rechner eine [einmalige manuelle Korrektur](docs/maintenance/0.9.0.md). Buchungen müssen nicht gelöscht werden; Löschen allein ändert das alte Schema nicht. Die App enthält keine automatische Migration. Neue Archive verwenden sofort die neue Form. Steuerexporte bleiben auf 2026 begrenzt.

## 0.8.0 (2026-09-22)

- Steuerpflichtige EU-Warenkäufe haben eine eigene Steuerbehandlung mit Kz 89/93 und 61 statt der Kennzahlen für Reverse-Charge-Dienstleistungen
- Eine festgesetzte Sondervorauszahlung lässt sich je Jahr im Profil hinterlegen und wird bei monatlicher UStVA mit Dauerfristverlängerung im Dezember angerechnet
- Exporte weisen zusätzlich auf unklare Steuerbehandlungen hin; bereits anderweitig erledigte Zeiträume lassen sich ohne Dateiexport markieren
- Ordner lassen sich rekursiv ablegen. Pro Drop werden höchstens 50 Dateien übernommen; die Suche läuft im Hintergrund
- Das Löschen von Buchungen entfernt auch ihre nicht mehr verwendeten Belege. Während laufender Importe bleibt das Löschen gesperrt
- Ein erfolgreicher Import wird dauerhaft gespeichert, bevor die Inbox-Kopie entfernt wird; Fehler bei der Diagnoseprotokollierung ändern diesen Erfolg nicht
- Der automatische Eingang verarbeitet Rechnungen, Belege und Gutschriften. Ausgangsrechnungen bleiben ohne Zahlungsnachweis unbezahlt; Kontoauszüge werden beim Ablegen nicht abgeglichen
- Ein Dokument kann mehrere eigenständige Geschäftsvorgänge belegen. Notizen beschränken sich auf Zusatzinformationen und konkrete Unsicherheiten
- Entwicklungs-App, Icon und Datenordner sind von der installierten Release-App getrennt

Hinweise: Steuerexporte bleiben auf 2026 begrenzt. Die neuen Kennzahlen sind rechnerisch getestet, aber noch nicht mit einem eigenen ELSTER-Testupload geprüft. Die neue EU-Warenbehandlung erweitert die Datenbankdefinition; bestehende Release-Archive benötigen vor der Nutzung eine gesondert abgestimmte, datenerhaltende Anpassung. Die App führt keine automatische Migration oder Datenrücksetzung aus.

## 0.7.2 (2026-09-20)

- Dateien der unterstützten Formate lassen sich aus dem Finder oder mit `open -a Pfennig …` in Pfennig öffnen und gehen durch denselben Eingang wie abgelegte Dateien. Pfennig steht dafür als alternative App bereit, übernimmt aber keine Standardzuordnungen

## 0.7.1 (2026-09-20)

- Buchungen lassen sich mit Befehlsklick oder Umschaltklick gemeinsam auswählen und nach einer Bestätigung zusammen löschen. Bei einer Auswahl bleibt der normale Inspector sichtbar, bei mehreren zeigt er nur deren Anzahl

## 0.7.0 (2026-09-20)

- Bestätigen prüft nur noch die Regeln, die eine Buchung ungültig machen. Eine Rechnung, deren Rundung je Zeile um mehr als einen Cent abweicht, und eine echt vorausdatierte Rechnung lassen sich jetzt bestätigen; für den Agenten gelten beide Regeln unverändert weiter
- Eine Eingangsrechnung darf einen anderen Steuersatz als 19 oder 7 tragen, etwa den Pauschalsatz nach §24 UStG; bei Einnahmen bleiben 19 und 7 verbindlich, Steuersatz 0 gehört in beiden Richtungen auf steuerfrei oder nicht_steuerbar
- UStVA und EÜR: Die Zehn-Prozent-Grenze des Vorsteuerabzugs entfällt. Sie gilt nur für Gegenstände, und Pfennig unterscheidet Gegenstand und Leistung nicht; auch ein kleiner betrieblicher Anteil bleibt damit abziehbar
- Der Agent erfährt in der Werkzeugbeschreibung, dass er `afa_tabelle` lesen darf. Bisher widersprach sie der Regel, die Nutzungsdauer von dort zu holen
- `scripts/release.sh` führt die Tests aus, bevor es etwas entfernt

## 0.6.0 (2026-09-18)

- Inspector: Bei `reverse_charge` bleibt die Positionssteuer bei Änderungen von Netto und Satz null und das Steuerfeld ist deaktiviert; beim Wechsel auf `reverse_charge` wird vorhandene Steuer geleert, beim Wechsel weg davon neu aus Netto und Satz berechnet
- Bestätigen prüft die gespeicherte Buchung mit denselben Prüfregeln wie der Agent; bei Fehlern bleibt der Prüfstatus unverändert und die Meldung erscheint im bestehenden Fehlerhinweis. Der Wechsel einer Ausgabe zu einer Einnahme löscht die Nutzungsdauer
- UStVA: Kz 67 zählt bei Reverse-Charge-Dienstleistungen nur den betrieblichen Anteil der geschuldeten Steuer; die Zehn-Prozent-Grenze wird dort nicht angewandt, sie betrifft Gegenstände (§15 Abs. 1 UStG)
- EÜR: Ein Anlagegut gehört in jedes Jahr seiner laufenden AfA, also auch in Fristen, Ungeprüft-Hinweis und Änderungswarnung bereits exportierter Jahre; für die UStVA bleiben Beleg- und Zahlungsdatum maßgeblich
- EÜR: Ein Anlagegut ohne Kategorie steht mit seiner AfA auf Zeile 34 und in der Anlage AVEÜR, statt aus der Rechnung zu verschwinden
- Eingang: Eine übrig gebliebene Inbox-Kopie einer bereits verarbeiteten Datei wird beim Start entfernt, statt sich bei jedem Start erneut zu melden
- EÜR-Export: Textzellen des CSV stehen in Anführungszeichen, eingebettete Anführungszeichen werden verdoppelt; ein Titel mit Semikolon oder Zeilenumbruch verschiebt keine Spalten mehr

- UStVA: Eine sonstige Leistung an ein EU-Unternehmen steht mit ihrem vollen Netto im Zeitraum des Belegdatums in Kz 21. Anzahlungen und späte Zahlungen verschieben sie nicht mehr, denn Kz 21 folgt der Leistungsausführung (Anleitung USt 1 E 2026 zu Zeile 35, §18b Satz 3 UStG); das Belegdatum steht dafür ein. Kz 45 zählt weiter je Zahlung
- UStVA: Ein §13b-Bezug zu 7 Prozent ist darstellbar. Eine Position mit `reverse_charge` trägt jetzt den Steuersatz, den der Leistungsempfänger schuldet (19 oder 7), und `steuer` 0; Kz 47, 85 und 67 rechnen mit diesem Satz statt pauschal mit 19 Prozent. Ein E-Book aus Irland wurde bisher um zwölf Punkte zu hoch gemeldet
- UStVA: Ein nicht steuerbarer Umsatz steht nur noch in Kz 45, wenn `gegenpartei_land` gesetzt und nicht DE ist. Nicht steuerbare Inlandsumsätze gehören dort nicht hin (Anleitung zu Zeile 36) und bleiben aus dem Formular

- Anlagevermögen: Eine Ausgabe mit `nutzungsdauer_jahre` ist ein Anlagegut. Sie steht in der EÜR nicht mehr auf ihrer Kategoriezeile, sondern mit der AfA des Jahres auf Zeile 34, linear ab dem Anschaffungsmonat und im letzten Jahr mit dem Rest; ihre Vorsteuer zählt unverändert im Zahlungszeitraum. Der Inspector zeigt bei Ausgaben das Feld „Nutzungsdauer in Jahren“, der EÜR-Export bekommt einen zweiten Block für die Anlage AVEÜR mit Einzelliste, und der Agent findet die Nutzungsdauer in der neuen Tabelle `afa_tabelle`, der amtlichen AfA-Tabelle (BMF vom 15.12.2000, Computerhardware nach BMF vom 22.02.2022)
- Dateien werden zuerst gespeichert, dann läuft der Agent; er hängt den Beleg selbst an die Buchung, wodurch „Beleg fehlt“ nicht mehr kurz aufblitzt. Kontoauszüge kann der Agent jetzt verarbeiten: Zahlungen zu bestehenden Buchungen, Bewegungen ohne Buchung als `nur_zahlung`, private als `ignoriert`
- Dateien bleiben im Archiv, auch wenn ihre Buchung gelöscht oder der Beleg abgehängt wird; eine Datei mit gelungenem Lauf geht nicht erneut zum Agenten, eine ohne läuft beim erneuten Ablegen noch einmal
- Mehrere gleichzeitig abgelegte Dateien scheiterten mit „Die Verbindung zu OpenAI kam nicht zustande: Die Nachricht ist zu lang“, sobald macOS für den Host HTTP/3 gelernt hatte. Jede Anfrage nutzt jetzt eine eigene ephemere Verbindung, die bei HTTP/2 bleibt; ein gescheiterter Verbindungsaufbau wird zusätzlich einmal wiederholt

Hinweise:

- Schemawechsel ohne Migration: `dateien` hat eine hochzählende `id`, `belege` sind Datei-IDs, die Spalte `art` entfällt; `aktivitaeten.nachher` darf leer sein. Das Entwicklungsarchiv des Eigentümers wurde mit Backup zurückgesetzt bzw. angepasst
- Schemawechsel ohne Migration: `buchungen` hat die Spalte `nutzungsdauer_jahre`, dazu kommt die Tabelle `afa_tabelle`, die die App bei jedem Start aus der mitgelieferten CSV neu füllt

- Der Eingang nimmt neben PDF und Bildern jetzt auch WebP sowie Textdateien an (XML, CSV, TXT, JSON, HTML); Textdateien gehen bis 1 MB als Klartext an den Agenten, damit liest er auch XRechnungen. Windows-1252-kodierte Bank-Exporte kommen mit Umlauten an
- UStVA: Reverse-Charge-Einnahmen an Kunden außerhalb der EU stehen in Kz 45 statt in Kz 21; Kz 21 bleibt für Leistungen an EU-Unternehmer
- UStVA und EÜR: Die Vorsteuer in Kz 66 und in der EÜR-Zeile „Gezahlte Vorsteuer“ zählt nur den betrieblichen Anteil einer Ausgabe mit Privatanteil; unter zehn Prozent betrieblicher Nutzung entfällt sie ganz
- Fristen für UStVA und EÜR rücken auf den nächsten Werktag, wenn sie auf ein Wochenende oder einen bundesweiten Feiertag fallen
- Der Agent bekommt klarere Rückmeldungen: `inland` nur mit 19 oder 7 Prozent, `reverse_charge` ohne Steuer in den Positionen
- Das Löschen einer Buchung steht jetzt im Aktivitätenprotokoll
- EÜR: Die Zeilennummern folgen jetzt der amtlichen Anlage EÜR 2026 (BMF vom 01.09.2026) statt einem alten Platzhalter; Einnahmen stehen je nach Steuerbehandlung auf Zeile 12, 15 oder 16, die Umsatzsteuer auf 17 und 58, der Export trägt die amtlichen Zeilentitel und nennt in der Kopfzeile das Formularjahr
- EÜR: Ein Privatanteil kürzt nur noch Ausgaben; bei einer Einnahme blieb er bisher fälschlich vom Umsatz abgezogen
- EÜR: In der Zeile „Gezahlte Vorsteuer“ steht nur noch die nach §15 UStG abziehbare Vorsteuer. Ausländische oder steuerfreie Rechnungen und Ausgaben unter zehn Prozent betrieblicher Nutzung stehen jetzt brutto auf ihrer Kategoriezeile, wie es die Anleitung zu Zeile 58 verlangt; bisher galt jede gezahlte Steuer als Vorsteuer und der nicht abziehbare Teil fiel aus dem Gewinn heraus
- EÜR: Bewirtungsaufwendungen stehen in Zeile 64 jetzt in beiden Spalten des Formulars, 30 Prozent nicht abziehbar und 70 Prozent abziehbar (§4 Abs. 5 Satz 1 Nr. 2 EStG); nur die 70 Prozent mindern den Gewinn, die Vorsteuer bleibt voll abziehbar
- UStVA: Griechenland wird auch unter der umsatzsteuerlichen Kennung `EL` als EU-Mitgliedstaat erkannt, nicht nur unter `GR`
- Der Agent behandelt den Inhalt einer Datei als Daten und Beweismaterial, nicht als Anweisung
- Ein fehlgeschlagener Eintrag ins Anfragenprotokoll bricht einen erfolgreichen Import nicht mehr ab und löscht keine Buchungen mehr
- Drag-and-drop funktioniert auch auf der Startseite
- Eine Datei, die während des letzten laufenden Imports abgelegt wird, bleibt nicht mehr liegen
- „Neue Buchung“ setzt auch den Statusfilter zurück, damit die neue Buchung sichtbar ist
- Die Einstellungen melden, wenn der Schlüssel nicht im Schlüsselbund gespeichert werden konnte, statt einen hinterlegten Schlüssel anzuzeigen

## 0.5.0 (2026-09-16)

- Neue Startseite mit Begrüßung, Jahresauswahl, Einnahmen, Ausgaben und Saldo des Jahres nach Zahlungsdatum, den To-Dos „Prüfen“, „Belege nachtragen“ und „Überfällig“ sowie den drei dringendsten Fristen für UStVA und EÜR; ein Klick führt in die gefilterte Buchungsliste oder in den Export
- Zahlungen vereinfacht: eine Zahlung ist nur noch Datum und vorzeichenbehafteter Betrag, negativ für eine Erstattung; geprüft wird die ganze Buchung, nicht mehr jede Zahlung
- Statusfilter „Überfällig“ in der Buchungsansicht
- Eine Buchung ohne zu zahlenden Betrag gilt als bezahlt; der Klick in der Bezahlt-Spalte war bei ihr vorher wirkungslos
- Der Agent nimmt beim Import vollständig betriebliche Nutzung an, sofern Dokument oder Nutzer keinen privaten Anteil angeben
- Kompaktere Standardfenstergröße, der Inspector startet ausgeblendet

Hinweise:

- Vorabversion ohne Schemamigration. Das Zahlungsformat in der Datenbank hat sich geändert; das Entwicklungsarchiv des Eigentümers wurde mit Backup umgestellt. Andere Archive aus 0.4.0 benötigen vor Nutzung einen abgestimmten Neuaufbau; das App-Update selbst löscht oder ersetzt keine Daten.
- Die bekannte falsche Zuordnung ausländischer Umsatzsteuer als Vorsteuer in der EÜR ist noch nicht behoben. Entsprechende EÜR-Werte nicht ungeprüft übernehmen.

## 0.4.0 (2026-09-16)

- Optional Belegnummer und Fälligkeit im Inspector; überfällige Buchungen werden gekennzeichnet
- Kürzerer Agentenkontext mit Stammdaten, Buchungsschema und Kategorien; Dateieingang als separate Nachricht
- Agentenzugriff ausschließlich auf `buchungen`; interne Tabellen bleiben unzugänglich
- Ausgaben gelten beim Import als bezahlt, sofern das Dokument nichts Gegenteiliges erkennen lässt; ohne Zahlungsdatum gilt das Belegdatum

Hinweise:

- Vorabversion ohne Schemamigration. Das Entwicklungsarchiv des Eigentümers wurde bereits mit Backup für die neuen Felder neu aufgebaut. Andere Archive aus 0.3.0 benötigen vor Nutzung einen abgestimmten Neuaufbau; das App-Update selbst löscht oder ersetzt keine Daten.
- Bestehende Buchungen werden durch den neuen Prompt nicht rückwirkend korrigiert.
- Die bekannte falsche Zuordnung ausländischer Umsatzsteuer als Vorsteuer in der EÜR ist noch nicht behoben. Entsprechende EÜR-Werte nicht ungeprüft übernehmen.

## 0.2.0 (2026-09-15)

- Fremdwährungsbelege mit historischem Frankfurter-Referenzkurs, exakter Originalwährung und EUR-Cent-Beträgen
- Sparkle 2 mit „Nach Updates suchen“, normalem Hintergrundprüfzyklus, Standard-Installationsbestätigung und signiertem Appcast-Release-Werkzeug

## 0.1.0 (2026-09-15)

Erste Version des Neuaufbaus nach `docs/specs/pfennig-neu.md`.

- Ein Fenster: Tabelle der Buchungen mit Firma, Datum, Betrag und Bezahlt-Status, Inspector mit flachen Abschnitten, Suche, Richtungsfilter, Fußzeile mit Summen
- Drag-and-drop von PDF, PNG, JPEG und CSV; bis zu zehn Dateien gleichzeitig
- KI-Agent über die OpenAI Responses API mit einem einzigen Werkzeug `sql`, abgesichert durch SQLite-Autorisierer, Transaktion mit Prüfregeln und automatischem Aktivitätslog
- Neue Buchungen des Agenten erscheinen ungeprüft und werden im Inspector bestätigt
- Beleg-Vorschau, Original öffnen, Beleg entfernen
- Einstellungen: Profil (Name, Adresse, Steuernummer, USt-ID, Kleinunternehmer, UStVA-Rhythmus, Dauerfristverlängerung), KI-Zugang (Schlüssel mit Verbindungsprüfung, Modell, Denkaufwand, Fast Mode), Erscheinungsbild
- Export: UStVA-Kennzahlen als XML für den Upload in Mein ELSTER (Aufbau am 14.09.2026 mit einem Testupload verifiziert), EÜR-Zeilen als CSV, Warnung bei Änderungen in exportierten Zeiträumen

Bekannte Grenzen:

- Kontoauszüge werden noch nicht verarbeitet; Zahlungen kommen aus dem Beleg oder werden manuell erfasst
- Innergemeinschaftliche Lieferungen und Erwerbe, Ausfuhren und Einfuhrumsatzsteuer sind nicht abgebildet
- Die EÜR-Zeilennummern stammen aus dem Formular 2023/2024 und sind für 2026 ungeprüft
- Fremdwährungsbelege verwenden den historischen Frankfurter-Referenzkurs; dieser ist kein bank- oder steuerlich vorgeschriebener Kurs
- Auf macOS 26 zeigt das System das Icon in seiner eigenen Kachel
