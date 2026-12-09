extends RefCounted

# Eigenständige späte Handlung, keine neuen Grafiken/Animationen nötig.
const EVENTS := [
	{"id":"hof_01","title":"Ein ganz normaler Hof","delay":175,"lines":[
		["steve","Ich hab heute tatsächlich alles fertig."],
		["pferd","Dann setz dich."],
		["steve","Wenn ich sitze, sehe ich immer aus, als würde ich auf jemanden warten."],
		["pferd","Dann wart halt auf mich."]]},
	{"id":"hof_02","title":"Einladung zur Freifläche","after":"hof_01","lines":[
		["text","Glückwunsch. Ihre unbesetzte Hoffläche wurde zum Austragungsort des ersten großen Dorffestes ohne Besucher erklärt."],
		["steve","Ein Fest ohne Leute kann ich machen."],
		["pferd","Unten steht, dass für den Andrang eine Sicherheitskapelle bestellt wurde."],
		["steve","Ich kann auch einfach nicht rangehen."]]},
	{"id":"hof_03","title":"Der Ausschuss tagt","after":"hof_02","lines":[
		["pferd","Das Dorf hat mich in den Festvorstand gewählt."],
		["steve","Du kennst da keinen."],
		["pferd","Es gab nur ein Formular und das lag im Futter."],
		["text","Kein Abmelden über das Formular möglich. Sie sind jetzt die Beschwerdestelle."],
		["steve","Na, dann beschwer ich mich bei uns."]]},
	{"id":"hof_wahl","title":"Drei miese Möglichkeiten","after":"hof_03","lines":[
		["pferd","Wir können den Mist amtlich absagen, das Fest selber abhalten oder beweisen, dass schon alles vorbei ist."],
		["steve","Das dritte klingt gelogen."],
		["pferd","Das erste klingt nach Arbeit. Such dir was aus."]],
		"choice_key":"weg","choices":[["amtlich","Absagen"],["feier","Selber feiern"],["vorbei","Beendet melden"]]},
	{"id":"hof_amt_01","title":"Amtlich: Antragsgrund","after":"hof_wahl","need":{"weg":"amtlich"},"lines":[
		["text","Bitte begründen Sie die Absage. „Keiner wollte das“ ist kein zulässiger Grund."],
		["steve","Was ist denn zulässig?"],
		["pferd","Ein anderes Fest auf demselben Hof."],
		["steve","Dann melde ich für dieselbe Zeit eine Absage an."]]},
	{"id":"hof_amt_02","title":"Amtlich: Hausrecht","after":"hof_amt_01","lines":[
		["text","Ihr Absagefest wurde genehmigt. Erwarteter Andrang: null. Verpflichtende Toiletten: vier."],
		["steve","Ich hab eine, die geht nicht mal richtig zu."],
		["pferd","Dann hast du eine barrierefreie. Schreib das."],
		["steve","Ich schreib denen gleich was ganz anderes."]]},
	{"id":"hof_amt_03","title":"Amtlich: Eröffnungsrede","after":"hof_amt_02","lines":[
		["steve","Die Sicherheitskapelle steht angeblich am falschen Hof und verlangt Eintritt von sich selbst."],
		["pferd","Dann haben sie endlich die richtige Zielgruppe."],
		["text","Ausschussentscheidung: Hat Steve die Absage persönlich zu vertreten?"],
		["steve","Entweder bleib ich ehrlich, oder ich erkläre die Scheiße zum Dienstbetrieb."]],
		"choice_key":"urteil","choices":[["ehrlich","Fehler zugeben"],["trick","Dienstbetrieb erklären"]]},
	{"id":"hof_amt_ende_a","title":"Amtlich: Steve unterschreibt","after":"hof_amt_03","need":{"urteil":"ehrlich"},"ending":true,"lines":[
		["steve","Ich hab geschrieben: Das war mein Fehler. Ich brauch heute keinen zweiten Job."],
		["pferd","Und die?"],
		["text","Absage akzeptiert. Steve wird aus der Beschwerdestelle entlassen."],
		["steve","Frag mich morgen noch mal, wie es war."],
		["pferd","Morgen haben wir frei."]]},
	{"id":"hof_amt_ende_b","title":"Amtlich: Dienstbetrieb","after":"hof_amt_03","need":{"urteil":"trick"},"ending":true,"lines":[
		["text","Nicht stattgefunden: 100 Prozent. Steve erhält eine Urkunde für vollständige Abwesenheit."],
		["steve","Häng sie nicht auf."],
		["pferd","Wo leg ich sie hin?"],
		["steve","Auf den freien Platz."],
		["pferd","Dann ist er wieder nicht frei. Entscheide dich, Mann."]]},
	{"id":"hof_feier_01","title":"Feier: Gästeliste","after":"hof_wahl","need":{"weg":"feier"},"lines":[
		["steve","Zwei Gäste. Wir bleiben beide hier und tun, als wären wir eingeladen."],
		["pferd","Ich will nichts vorführen."],
		["steve","Du sollst auch nichts. Das hier ist kein Scheißbetrieb für Kindergeburtstage."],
		["pferd","Dann zieh ich mir nichts anderes an."]]},
	{"id":"hof_feier_02","title":"Feier: Festprogramm","after":"hof_feier_01","lines":[
		["text","Programmpunkt 2: Gegen halb Schnauze ein Schweigeminütchen. Programmpunkt 3: Weggehen optional."],
		["steve","Die Sicherheitskapelle hat die Hälfte der Luftballonfigur zerfetzt. Der Kopf hängt noch im Zaun."],
		["pferd","Ist das die Figur, die vorhin Eintritt verlangt hat?"],
		["steve","Ja. Die Kasse haben sie wiederbelebt."]]},
	{"id":"hof_feier_03","title":"Feier: Der Pokal","after":"hof_feier_02","lines":[
		["pferd","Die verlangen ein Ergebnis. Wer hat den Wettbewerb im Nichts-Tun gewonnen?"],
		["steve","Du hast dich zweimal gedreht, ich nur einmal."],
		["pferd","Ich hab mich beim zweiten Mal zurückgedreht. Zählt netto null."],
		["steve","Wir können denen auch einfach sagen, dass es keinen Wettbewerb gab."]],
		"choice_key":"urteil","choices":[["ehrlich","Keinen Sieger melden"],["trick","Pferd zum Sieger erklären"]]},
	{"id":"hof_feier_ende_a","title":"Feier: Zwei Reste","after":"hof_feier_03","need":{"urteil":"ehrlich"},"ending":true,"lines":[
		["text","Der Wettbewerb fiel ersatzlos aus. Eine Ausgleichsveranstaltung wird nicht angeboten."],
		["steve","Ich hab noch zwei Stücke Kuchen."],
		["pferd","Willst du eins?"],
		["steve","Ich hatte gehofft, dass du fragst."]]},
	{"id":"hof_feier_ende_b","title":"Feier: Unbesiegtes Pferd","after":"hof_feier_03","need":{"urteil":"trick"},"ending":true,"lines":[
		["text","Gold im Nichts-Tun. Preis: ein leerer Umschlag."],
		["steve","Reiß ihn nicht auf, sonst ist er kaputt."],
		["pferd","Ich hab eine Goldmedaille nicht gewonnen, um mir Vorschriften machen zu lassen."],
		["steve","Na dann. Herzlichen Glückwunsch."]]},
	{"id":"hof_vorbei_01","title":"Vorbei: Beweisfoto","after":"hof_wahl","need":{"weg":"vorbei"},"lines":[
		["steve","So. Ich schicke ein Foto vom aufgeräumten Hof als Beweis."],
		["pferd","Ist es das gleiche Foto wie vorher?"],
		["steve","Nein. Vorher war's leer. Jetzt ist hier hinterher leer."],
		["pferd","Hat man sofort gesehen."]]},
	{"id":"hof_vorbei_02","title":"Vorbei: Augenzeugen","after":"hof_vorbei_01","lines":[
		["text","Zur Anerkennung benötigen wir einen Zeugen, der nicht da war."],
		["steve","Das Dorf hat in seiner eigenen Sitzung ein leeres Sitzkissen als Zeugen aufgerufen."],
		["pferd","Hat es ausgesagt?"],
		["steve","Einer hat sich draufgesetzt. Das war die ganze Gegenrede."]]},
	{"id":"hof_vorbei_03","title":"Vorbei: Protokollkorrektur","after":"hof_vorbei_02","lines":[
		["text","In Ihrem Abschlussprotokoll fehlt der Beginn der Veranstaltung."],
		["pferd","Wir können denen die Wahrheit sagen. Oder schreiben, es war schon vorbei, als es anfangen sollte."],
		["steve","Wird man dafür eingebuchtet?"],
		["pferd","Nur in den Bericht. Das ist schlimmer."]],
		"choice_key":"urteil","choices":[["ehrlich","Wahrheit melden"],["trick","Zeitfehler behaupten"]]},
	{"id":"hof_vorbei_ende_a","title":"Vorbei: Ungefaltet","after":"hof_vorbei_03","need":{"urteil":"ehrlich"},"ending":true,"lines":[
		["steve","Ich hab's hingeschrieben: Wir hatten keinen Bock, also war keiner da."],
		["text","Auskünfte zur Veranstaltung finden sich im Leeren Anhang."],
		["pferd","Den heb ich auf."],
		["steve","Falt ihn nicht. Ich will einmal ein leeres Blatt ohne Knick."]]},
	{"id":"hof_vorbei_ende_b","title":"Vorbei: Vorausgefallen","after":"hof_vorbei_03","need":{"urteil":"trick"},"ending":true,"lines":[
		["text","Die Feier ist als vorausgefallen eingetragen. Bitte keine Glückwünsche nachreichen."],
		["steve","Das ist doch nicht mal ein Wort."],
		["pferd","Dann ist es jetzt eins."],
		["steve","Na gut. Schreib nicht auf, von wem."]]},
]
