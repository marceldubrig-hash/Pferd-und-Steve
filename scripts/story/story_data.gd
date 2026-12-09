extends RefCounted

# Reihenfolge innerhalb einer Szene bildet die stabilen Aufnahme-IDs.
const MAIN := [
	{"id":"m01_hofalltag","title":"Auf dem Hof","at":25,"lines":[
		["steve","Die Hufe mach ich zum Schluss. Sonst fang ich im Dreck wieder von vorne an."],
		["steve","Ich bin noch kurz hier."]]},
	{"id":"m02_post","title":"Post","at":65,"lines":[
		["pferd","Hier ist Post für den freien Platz."],
		["steve","Seit wann redest du?"],
		["pferd","Seit eben mit dir."],
		["steve","Welcher freie Platz?"],
		["pferd","Auf dem Hof. Da, wo du gerade nicht stehst."]]},
	{"id":"m03_abnahme","title":"Zuständigkeitsbereich","at":125,"lines":[
		["text","Betreff: Abnahme einer unbesetzten Hoffläche. Bitte die Fläche bis zur Abnahme unbesetzt lassen."],
		["steve","Was wollen die denn abnehmen?"],
		["pferd","Dass hier nichts steht. Danach steht das schriftlich da."],
		["steve","Hier steht jetzt schon nichts."],
		["pferd","Privat."]]},
	{"id":"m04_vorbereitung","title":"Platz machen","at":185,"lines":[
		["steve","Warte. Wenn du da rüberläufst, ist der Platz nicht mehr frei."],
		["pferd","Doch. Dann ist er hinter mir."],
		["steve","Können wir den irgendwo festmachen?"],
		["pferd","Womit?"],
		["steve","Mit … nee."]]},
	{"id":"m05_warten","title":"Öffnungszeiten","at":255,"lines":[
		["text","Zeitfenster für den Besuch: zwischen gleich und sobald möglich."],
		["steve","Wenn jemand fragt, ich arbeite."],
		["pferd","Was machst du?"],
		["steve","Ich warte, bis jemand fragt."]]},
	{"id":"m06_antrag","title":"Die Rückseite","at":320,"lines":[
		["pferd","Hinten steht dein Name."],
		["text","Antragsteller: Steve. Grund: Sonst merkt es keiner."],
		["steve","Ach so. Das hab ich doch nur ausgefüllt, weil hier den ganzen Tag keiner was sagt."],
		["pferd","Ich merk das schon."],
		["steve","Was denn?"],
		["pferd","Dass du immer bis zum Schluss mit den Hufen wartest."],
		["steve","Ist das gut?"],
		["pferd","Ich hab mich drauf eingestellt."]]},
	{"id":"m07_bescheid","title":"Abnahme erfolgt","at":390,"lines":[
		["text","Prüfbericht: Nicht angetroffen. Sollzustand erfüllt. Eine Nachprüfung ist nicht erforderlich."],
		["steve","Wen haben die nicht angetroffen?"],
		["pferd","Den freien Platz."],
		["steve","Aber der war doch …"],
		["pferd","Ja."]]},
	{"id":"m08_wieder_hof","title":"Wieder Hof","at":460,"lines":[
		["steve","Ich bin noch kurz hier."],
		["pferd","Musst du was machen?"],
		["steve","Nee."],
		["pferd","Gut."],
		["text","Die Geschichte um den freien Platz ist abgeschlossen. Auf dem Hof geht der Alltag weiter."]]},
]

const SIDE := [
	{"id":"s01_name","title":"Beschriftung","lines":[
		["steve","Morgen, Pferd."],["pferd","Morgen, Steve."],
		["steve","Ich wusste nicht, dass du weißt, wie ich heiß."],
		["pferd","Du hast den Brief unterschrieben."]]},
	{"id":"s02_eimer","title":"Farbe des Wassers","when":"clean","lines":[
		["steve","Das Wasser wird sofort braun."],["pferd","Ja."],
		["steve","Ich hab extra sauberes geholt."],["pferd","Ich war auch frisch schmutzig."]]},
	{"id":"s03_futter","title":"Bestandsaufnahme","when":"feed","lines":[
		["pferd","Vorhin war da mehr."],["steve","Du hast die Hälfte gerade gegessen."],
		["pferd","Ach so. Dann weiß ich, wo sie ist."]]},
	{"id":"s04_dunkel","title":"Anwesenheit","when":"night","lines":[
		["pferd","Kann man sehen, dass ich da bin?"],["steve","Ich hör dich."],
		["pferd","Gut. Ich wollt sowieso nichts zeigen."]]},
	{"id":"s05_scheune","title":"Frühschicht","when":"day","lines":[
		["steve","Die Scheune ist schon auf."],["pferd","Die war gestern auch auf."],
		["steve","Ja. Ich mach die nicht zu. Ich guck nur morgens, ob's noch stimmt."]]},
	{"id":"s06_nachpruefung","title":"Der Nachtrag","at":900,"lines":[
		["text","Rückfrage: Gab es während der Prüfung ungewöhnliche Vorkommnisse?"],
		["pferd","Nein."],["steve","Du hast angefangen zu sprechen."],["pferd","Das war vorher."]]},
	{"id":"b01_feed","title":"Zwischendurch","at":1000,"when":"feed","lines":[
		["pferd","Kannst stehen lassen. Ich bin noch dran."]]},
	{"id":"b02_clean","title":"Zwischendurch","at":1000,"when":"clean","lines":[
		["pferd","Jetzt ist die andere Seite dran. Die weiß noch von nichts."]]},
	{"id":"b03_happy","title":"Zwischendurch","at":1000,"when":"mood","mood":0,"lines":[
		["pferd","Ich hab grad nichts. Also mir fehlt nichts."]]},
	{"id":"b04_neutral","title":"Zwischendurch","at":1000,"when":"mood","mood":1,"lines":[
		["pferd","Nö. War keine Frage. Wollt nur schon mal Bescheid sagen."]]},
	{"id":"b05_sad","title":"Zwischendurch","at":1000,"when":"mood","mood":2,"lines":[
		["pferd","Kann das morgen auch schon gestern sein?"]]},
	{"id":"b06_angry","title":"Zwischendurch","at":1000,"when":"mood","mood":3,"lines":[
		["pferd","Ich hab bis drei gezählt. Jetzt bin ich immer noch sauer, aber bei drei."]]},
	{"id":"b07_scared","title":"Zwischendurch","at":1000,"when":"mood","mood":4,"lines":[
		["pferd","Hab mich selber gehört. War nur kurz komisch."]]},
	{"id":"b08_confused","title":"Zwischendurch","at":1000,"when":"mood","mood":5,"lines":[
		["pferd","Was war zuerst da, das Futter oder ich? Ich mein heute."]]},
	{"id":"b09_dread","title":"Zwischendurch","at":1000,"when":"mood","mood":6,"lines":[
		["pferd","Bin ich eigentlich ein Pferd, wenn keiner guckt? Warte. Guck kurz weg."]]},
]
