# Das Dorffest

## Ein ganz normaler Hof (`hof_01`)

- `hof_01_01` **Steve**: Ich hab heute tatsächlich alles fertig.
- `hof_01_02` **Pferd**: Dann setz dich.
- `hof_01_03` **Steve**: Wenn ich sitze, sehe ich immer aus, als würde ich auf jemanden warten.
- `hof_01_04` **Pferd**: Dann wart halt auf mich.

## Einladung zur Freifläche (`hof_02`)

- `hof_02_01` **Hofnotiz (stumm)**: Glückwunsch. Ihre unbesetzte Hoffläche wurde zum Austragungsort des ersten großen Dorffestes ohne Besucher erklärt.
- `hof_02_02` **Steve**: Ein Fest ohne Leute kann ich machen.
- `hof_02_03` **Pferd**: Unten steht, dass für den Andrang eine Sicherheitskapelle bestellt wurde.
- `hof_02_04` **Steve**: Ich kann auch einfach nicht rangehen.

## Der Ausschuss tagt (`hof_03`)

- `hof_03_01` **Pferd**: Das Dorf hat mich in den Festvorstand gewählt.
- `hof_03_02` **Steve**: Du kennst da keinen.
- `hof_03_03` **Pferd**: Es gab nur ein Formular und das lag im Futter.
- `hof_03_04` **Hofnotiz (stumm)**: Kein Abmelden über das Formular möglich. Sie sind jetzt die Beschwerdestelle.
- `hof_03_05` **Steve**: Na, dann beschwer ich mich bei uns.

## Drei miese Möglichkeiten (`hof_wahl`)

- `hof_wahl_01` **Pferd**: Wir können den Mist amtlich absagen, das Fest selber abhalten oder beweisen, dass schon alles vorbei ist.
- `hof_wahl_02` **Steve**: Das dritte klingt gelogen.
- `hof_wahl_03` **Pferd**: Das erste klingt nach Arbeit. Such dir was aus.

Auswahl (stumm): Absagen / Selber feiern / Beendet melden

## Amtlich: Antragsgrund (`hof_amt_01`)

Pfad: weg=amtlich

- `hof_amt_01_01` **Hofnotiz (stumm)**: Bitte begründen Sie die Absage. „Keiner wollte das“ ist kein zulässiger Grund.
- `hof_amt_01_02` **Steve**: Was ist denn zulässig?
- `hof_amt_01_03` **Pferd**: Ein anderes Fest auf demselben Hof.
- `hof_amt_01_04` **Steve**: Dann melde ich für dieselbe Zeit eine Absage an.

## Amtlich: Hausrecht (`hof_amt_02`)

- `hof_amt_02_01` **Hofnotiz (stumm)**: Ihr Absagefest wurde genehmigt. Erwarteter Andrang: null. Verpflichtende Toiletten: vier.
- `hof_amt_02_02` **Steve**: Ich hab eine, die geht nicht mal richtig zu.
- `hof_amt_02_03` **Pferd**: Dann hast du eine barrierefreie. Schreib das.
- `hof_amt_02_04` **Steve**: Ich schreib denen gleich was ganz anderes.

## Amtlich: Eröffnungsrede (`hof_amt_03`)

- `hof_amt_03_01` **Steve**: Die Sicherheitskapelle steht angeblich am falschen Hof und verlangt Eintritt von sich selbst.
- `hof_amt_03_02` **Pferd**: Dann haben sie endlich die richtige Zielgruppe.
- `hof_amt_03_03` **Hofnotiz (stumm)**: Ausschussentscheidung: Hat Steve die Absage persönlich zu vertreten?
- `hof_amt_03_04` **Steve**: Entweder bleib ich ehrlich, oder ich erkläre die Scheiße zum Dienstbetrieb.

Auswahl (stumm): Fehler zugeben / Dienstbetrieb erklären

## Amtlich: Steve unterschreibt (`hof_amt_ende_a`)

Pfad: urteil=ehrlich

- `hof_amt_ende_a_01` **Steve**: Ich hab geschrieben: Das war mein Fehler. Ich brauch heute keinen zweiten Job.
- `hof_amt_ende_a_02` **Pferd**: Und die?
- `hof_amt_ende_a_03` **Hofnotiz (stumm)**: Absage akzeptiert. Steve wird aus der Beschwerdestelle entlassen.
- `hof_amt_ende_a_04` **Steve**: Frag mich morgen noch mal, wie es war.
- `hof_amt_ende_a_05` **Pferd**: Morgen haben wir frei.

## Amtlich: Dienstbetrieb (`hof_amt_ende_b`)

Pfad: urteil=trick

- `hof_amt_ende_b_01` **Hofnotiz (stumm)**: Nicht stattgefunden: 100 Prozent. Steve erhält eine Urkunde für vollständige Abwesenheit.
- `hof_amt_ende_b_02` **Steve**: Häng sie nicht auf.
- `hof_amt_ende_b_03` **Pferd**: Wo leg ich sie hin?
- `hof_amt_ende_b_04` **Steve**: Auf den freien Platz.
- `hof_amt_ende_b_05` **Pferd**: Dann ist er wieder nicht frei. Entscheide dich, Mann.

## Feier: Gästeliste (`hof_feier_01`)

Pfad: weg=feier

- `hof_feier_01_01` **Steve**: Zwei Gäste. Wir bleiben beide hier und tun, als wären wir eingeladen.
- `hof_feier_01_02` **Pferd**: Ich will nichts vorführen.
- `hof_feier_01_03` **Steve**: Du sollst auch nichts. Das hier ist kein Scheißbetrieb für Kindergeburtstage.
- `hof_feier_01_04` **Pferd**: Dann zieh ich mir nichts anderes an.

## Feier: Festprogramm (`hof_feier_02`)

- `hof_feier_02_01` **Hofnotiz (stumm)**: Programmpunkt 2: Gegen halb Schnauze ein Schweigeminütchen. Programmpunkt 3: Weggehen optional.
- `hof_feier_02_02` **Steve**: Die Sicherheitskapelle hat die Hälfte der Luftballonfigur zerfetzt. Der Kopf hängt noch im Zaun.
- `hof_feier_02_03` **Pferd**: Ist das die Figur, die vorhin Eintritt verlangt hat?
- `hof_feier_02_04` **Steve**: Ja. Die Kasse haben sie wiederbelebt.

## Feier: Der Pokal (`hof_feier_03`)

- `hof_feier_03_01` **Pferd**: Die verlangen ein Ergebnis. Wer hat den Wettbewerb im Nichts-Tun gewonnen?
- `hof_feier_03_02` **Steve**: Du hast dich zweimal gedreht, ich nur einmal.
- `hof_feier_03_03` **Pferd**: Ich hab mich beim zweiten Mal zurückgedreht. Zählt netto null.
- `hof_feier_03_04` **Steve**: Wir können denen auch einfach sagen, dass es keinen Wettbewerb gab.

Auswahl (stumm): Keinen Sieger melden / Pferd zum Sieger erklären

## Feier: Zwei Reste (`hof_feier_ende_a`)

Pfad: urteil=ehrlich

- `hof_feier_ende_a_01` **Hofnotiz (stumm)**: Der Wettbewerb fiel ersatzlos aus. Eine Ausgleichsveranstaltung wird nicht angeboten.
- `hof_feier_ende_a_02` **Steve**: Ich hab noch zwei Stücke Kuchen.
- `hof_feier_ende_a_03` **Pferd**: Willst du eins?
- `hof_feier_ende_a_04` **Steve**: Ich hatte gehofft, dass du fragst.

## Feier: Unbesiegtes Pferd (`hof_feier_ende_b`)

Pfad: urteil=trick

- `hof_feier_ende_b_01` **Hofnotiz (stumm)**: Gold im Nichts-Tun. Preis: ein leerer Umschlag.
- `hof_feier_ende_b_02` **Steve**: Reiß ihn nicht auf, sonst ist er kaputt.
- `hof_feier_ende_b_03` **Pferd**: Ich hab eine Goldmedaille nicht gewonnen, um mir Vorschriften machen zu lassen.
- `hof_feier_ende_b_04` **Steve**: Na dann. Herzlichen Glückwunsch.

## Vorbei: Beweisfoto (`hof_vorbei_01`)

Pfad: weg=vorbei

- `hof_vorbei_01_01` **Steve**: So. Ich schicke ein Foto vom aufgeräumten Hof als Beweis.
- `hof_vorbei_01_02` **Pferd**: Ist es das gleiche Foto wie vorher?
- `hof_vorbei_01_03` **Steve**: Nein. Vorher war's leer. Jetzt ist hier hinterher leer.
- `hof_vorbei_01_04` **Pferd**: Hat man sofort gesehen.

## Vorbei: Augenzeugen (`hof_vorbei_02`)

- `hof_vorbei_02_01` **Hofnotiz (stumm)**: Zur Anerkennung benötigen wir einen Zeugen, der nicht da war.
- `hof_vorbei_02_02` **Steve**: Das Dorf hat in seiner eigenen Sitzung ein leeres Sitzkissen als Zeugen aufgerufen.
- `hof_vorbei_02_03` **Pferd**: Hat es ausgesagt?
- `hof_vorbei_02_04` **Steve**: Einer hat sich draufgesetzt. Das war die ganze Gegenrede.

## Vorbei: Protokollkorrektur (`hof_vorbei_03`)

- `hof_vorbei_03_01` **Hofnotiz (stumm)**: In Ihrem Abschlussprotokoll fehlt der Beginn der Veranstaltung.
- `hof_vorbei_03_02` **Pferd**: Wir können denen die Wahrheit sagen. Oder schreiben, es war schon vorbei, als es anfangen sollte.
- `hof_vorbei_03_03` **Steve**: Wird man dafür eingebuchtet?
- `hof_vorbei_03_04` **Pferd**: Nur in den Bericht. Das ist schlimmer.

Auswahl (stumm): Wahrheit melden / Zeitfehler behaupten

## Vorbei: Ungefaltet (`hof_vorbei_ende_a`)

Pfad: urteil=ehrlich

- `hof_vorbei_ende_a_01` **Steve**: Ich hab's hingeschrieben: Wir hatten keinen Bock, also war keiner da.
- `hof_vorbei_ende_a_02` **Hofnotiz (stumm)**: Auskünfte zur Veranstaltung finden sich im Leeren Anhang.
- `hof_vorbei_ende_a_03` **Pferd**: Den heb ich auf.
- `hof_vorbei_ende_a_04` **Steve**: Falt ihn nicht. Ich will einmal ein leeres Blatt ohne Knick.

## Vorbei: Vorausgefallen (`hof_vorbei_ende_b`)

Pfad: urteil=trick

- `hof_vorbei_ende_b_01` **Hofnotiz (stumm)**: Die Feier ist als vorausgefallen eingetragen. Bitte keine Glückwünsche nachreichen.
- `hof_vorbei_ende_b_02` **Steve**: Das ist doch nicht mal ein Wort.
- `hof_vorbei_ende_b_03` **Pferd**: Dann ist es jetzt eins.
- `hof_vorbei_ende_b_04` **Steve**: Na gut. Schreib nicht auf, von wem.
