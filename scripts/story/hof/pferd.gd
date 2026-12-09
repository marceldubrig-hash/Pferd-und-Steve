extends RefCounted

# Pferd und Steve: Beziehungen, Erinnerungen und Kleinigkeiten.
const EVENTS := [
	{"id":"pferd_ruf_1", "title":"Von weitem", "when":"idle", "lines":[
		["pferd","Woran merkst du eigentlich, dass ich gerade dich meine?"],
		["steve","Ich bin der Einzige hier."],
		["pferd","Ja. So mach ich das bei dir auch."]]},
	{"id":"pferd_ruf_2", "title":"Nur bei Bedarf", "after":"pferd_ruf_1", "lines":[
		["steve","Hast du eigentlich mal anders geheißen?"],
		["pferd","Einmal hieß ich fünf Minuten lang Hopp. Dann waren die fünf Minuten rum."],
		["steve","Und dann?"],
		["pferd","Dann konnte ich wieder normal dastehen."]]},
	{"id":"pferd_ruf_3", "title":"Zum Ausprobieren", "after":"pferd_ruf_2", "lines":[
		["steve","Ich könnte dich auch anders nennen. Wenn du willst."],
		["pferd","Sag erst mal Pferd."],
		["steve","Pferd."],
		["pferd","Ja?"]]},
	{"id":"pferd_ruf_4", "title":"Passt", "after":"pferd_ruf_3", "lines":[
		["pferd","Ich glaub, wir können's so lassen."],
		["steve","Für immer?"],
		["pferd","Bis ich nicht mehr antworte."],
		["steve","Okay, Pferd."],
		["pferd","Ja."]]},
	{"id":"pferd_strasse_1", "title":"Weiter weg", "when":"day", "lines":[
		["pferd","An meinem alten Hof fuhr morgens ein Bus vorbei."],
		["steve","Und wo ist der hingefahren?"],
		["pferd","Weiß ich nicht. Ich war ja auf dem Hof."]]},
	{"id":"pferd_strasse_2", "title":"Der zweite Bus", "after":"pferd_strasse_1", "lines":[
		["pferd","Da war noch ein Bus am Nachmittag. Der war genau gleich laut."],
		["steve","War das nicht derselbe, der zurückkam?"],
		["pferd","Dann war sein Tag aber ganz schön lang."]]},
	{"id":"pferd_strasse_3", "title":"An der Straße", "after":"pferd_strasse_2", "lines":[
		["steve","Vermisst du den Bus?"],
		["pferd","Ich vermiss, dass er immer kam. Wenn er da war, hab ich mich erschrocken."],
		["steve","Hier kommt keiner."],
		["pferd","Ja. Ich warte manchmal trotzdem kurz."]]},
	{"id":"pferd_strasse_4", "title":"Pünktlich", "after":"pferd_strasse_3", "lines":[
		["steve","Ich geh dann wieder rein."],
		["pferd","Morgen kommst du aber wieder raus?"],
		["steve","Ja. So ungefähr um die Zeit."],
		["pferd","Muss nicht auf die Minute sein."]]},
	{"id":"pferd_sprung_1", "title":"Was ich mal konnte", "when":"idle", "lines":[
		["pferd","Früher bin ich mal über was drübergesprungen."],
		["steve","Über ein Hindernis?"],
		["pferd","Nachher hieß es, es war keins."]]},
	{"id":"pferd_sprung_2", "title":"Das Maß", "after":"pferd_sprung_1", "lines":[
		["steve","Wie hoch war's denn?"],
		["pferd","Der Strich war so hoch wie der Boden."],
		["steve","Welcher Strich?"],
		["pferd","Der auf dem Boden. Die waren noch am Aufbauen."]]},
	{"id":"pferd_sprung_3", "title":"Der Anlauf", "after":"pferd_sprung_2", "lines":[
		["pferd","Das Peinliche war der Anlauf."],
		["steve","Weil alle geguckt haben?"],
		["pferd","Nee, weil ich unterwegs schon wusste, dass ich auch drübergehen könnte."],
		["steve","Warum bist du dann gesprungen?"],
		["pferd","Ich war schon so weit gelaufen."]]},
	{"id":"pferd_sprung_4", "title":"Rüber", "after":"pferd_sprung_3", "lines":[
		["steve","Ich find gut, dass du gesprungen bist."],
		["pferd","Ehrlich?"],
		["steve","Ist doch schön, wenn einmal einer mehr Hufe hebt als nötig."],
		["pferd","Ich hab's seitdem nie wieder gemacht."],
		["steve","War ja auch schon passiert."]]},
	{"id":"pferd_pause_1", "title":"Nicht jetzt", "when":"idle", "lines":[
		["pferd","Steve? Gerade mal kurz nicht."],
		["steve","Ich hab gar nichts gesagt."],
		["pferd","Das war gut. Davon bitte noch ein bisschen."]]},
	{"id":"pferd_pause_2", "title":"Probeweise", "after":"pferd_pause_1", "lines":[
		["steve","Ich war eben drinnen. Damit du mal für dich bist."],
		["pferd","Ja, hab ich gemerkt."],
		["steve","War gut?"],
		["pferd","Ich hab mich gefragt, wo du bist. Das ging auch für mich."]]},
	{"id":"pferd_pause_3", "title":"Der Abstand", "after":"pferd_pause_2", "lines":[
		["steve","Sag einfach, wie weit ich weg soll."],
		["pferd","Musst du nicht. Nur nicht sofort fragen, wenn ich nichts sage."],
		["steve","Und wenn ich auch nichts sage?"],
		["pferd","Dann hab ich dasselbe Problem."]]},
	{"id":"pferd_pause_4", "title":"Gleichzeitig", "after":"pferd_pause_3", "lines":[
		["steve","Ich bleib hier. Du kannst ja trotzdem kurz allein sein."],
		["pferd","Okay."],
		["text","Eine Weile sagt keiner was."],
		["pferd","War gut."],
		["steve","Ja."]]},
	{"id":"pferd_blick_1", "title":"Guck da mal", "lines":[
		["steve","Was ist denn da?"],
		["pferd","Wo?"],
		["steve","Da, wo du hinguckst."],
		["pferd","Weiß ich nicht. Deswegen guck ich ja."]]},
	{"id":"pferd_blick_2", "title":"Ferngespräch", "after":"pferd_blick_1", "lines":[
		["pferd","Manchmal guck ich auch einfach über alles drüber."],
		["steve","Und was siehst du dann zuerst?"],
		["pferd","Das, was am höchsten ist."],
		["steve","Ich meinte im Kopf."],
		["pferd","Da guck ich grad nicht rein."]]},
	{"id":"pferd_blick_3", "title":"Woran man es merkt", "after":"pferd_blick_2", "lines":[
		["pferd","Du guckst auch manchmal so. Dann denk ich, du hast was vergessen."],
		["steve","Stimmt meistens."],
		["pferd","Muss ich dich erinnern?"],
		["steve","Nee. Vergiss es am besten auch."]]},
	{"id":"pferd_blick_4", "title":"Diesmal war was", "after":"pferd_blick_3", "lines":[
		["pferd","Da hinten war gerade was."],
		["steve","Soll ich gucken?"],
		["pferd","Nee. Jetzt ist wieder Hof."],
		["steve","Sicher?"],
		["pferd","Ja, ich guck noch hin."]]},
	{"id":"pferd_kiesel_1", "title":"Der kleinere Stein", "when":"day", "lines":[
		["steve","Ich heb den Stein gleich auf, bevor ich wieder drauftrete."],
		["pferd","Du trittst erstaunlich zuverlässig drauf."],
		["steve","Danke. Das ist bei mir sonst nicht so."]]},
	{"id":"pferd_kiesel_2", "title":"Der neue Platz", "after":"pferd_kiesel_1", "lines":[
		["pferd","Wo ist der Stein jetzt?"],
		["steve","Ein Stück weiter links."],
		["pferd","Warum?"],
		["steve","Ich wollte ihn nicht gleich ganz aus seinem Leben reißen."]]},
	{"id":"pferd_kiesel_3", "title":"Eingelaufen", "after":"pferd_kiesel_2", "lines":[
		["steve","Ich bin zweimal extra links lang. Wegen dem Stein."],
		["pferd","Um wieder draufzutreten?"],
		["steve","Um zu gucken, ob dort sonst noch was ist."],
		["pferd","War da was?"],
		["steve","Ein guter Weg ist da."]]},
	{"id":"pferd_kiesel_4", "title":"Auch so rum", "after":"pferd_kiesel_3", "lines":[
		["pferd","Gehst du jetzt nur noch links lang?"],
		["steve","Nee. Jetzt weiß ich, dass beides geht."],
		["pferd","Und der Stein?"],
		["steve","Der weiß nur von links."]]},
	{"id":"pferd_falten","title":"Mittagspause", "when":"day", "lines":[
		["steve","Ich hab das Pausenbrot heute nicht eingepackt."],
		["pferd","Dann isst du was anderes in der Pause."],
		["steve","Nee. Die freie Stelle im Papier nehm ich mit."],
		["pferd","Kannst ordentlich falten. Ist ja nichts drin."]]},
	{"id":"pferd_woanders","title":"Wieder da", "when":"return", "lines":[
		["pferd","Warst du anderswo?"],
		["steve","Ja."],
		["pferd","Dann geh erst mal wieder hier ankommen."],
		["steve","Bin schon dabei."]]},
	{"id":"pferd_nasenwind","title":"Nasenwind", "lines":[
		["steve","Du atmest heute laut."],
		["pferd","Du hörst heute laut."],
		["steve","Stimmt. War ein stiller Morgen."]]},
	{"id":"pferd_geradeaus","title":"Der Anfang vom Weg", "lines":[
		["pferd","Ich geh ein Stück."],
		["steve","Wohin?"],
		["pferd","Das nächste Stück kommt erst danach."]]},
	{"id":"pferd_bis_acht","title":"Bis acht", "lines":[
		["steve","Ich zähl beim Warten immer bis acht. Danach wart ich normal weiter."],
		["pferd","Warum acht?"],
		["steve","Bei neun frag ich mich, wann ich aufhöre."],
		["pferd","Acht ist gut."]]},
	{"id":"pferd_schulter","title":"Auf der anderen Seite", "when":"clean", "lines":[
		["steve","Deine rechte Schulter ist ziemlich fest."],
		["pferd","Ich geb mir mit der linken auch weniger Mühe."],
		["steve","Da komm ich noch hin."]]},
	{"id":"pferd_wiederholbar","title":"Genau so", "when":"feed", "lines":[
		["pferd","Gibst du mir das morgen wieder genau so?"],
		["steve","Was hast du heute anders gefunden?"],
		["pferd","Nichts. Lass das mal drin."]]},
	{"id":"pferd_kinn","title":"Richtung Wind", "when":"day", "lines":[
		["steve","Wenn Wind kommt, halt ich das Kinn davor. Dann ist dahinter ein bisschen weniger."],
		["pferd","Und wem hilft das?"],
		["steve","Mir unterhalb vom Kinn."]]},
	{"id":"pferd_halbsatz","title":"Der halbe Satz", "mood":1, "lines":[
		["pferd","Was wolltest du vorhin sagen?"],
		["steve","Nur, dass ich dachte, du wärst vielleicht …"],
		["pferd","Ja, genau danach war Schluss."],
		["steve","War auch ungefähr alles."]]},
	{"id":"pferd_foto","title":"Ohne Anlass", "when":"day", "lines":[
		["steve","Wenn jemand ein Foto macht, tu ich immer, als hätte ich gerade was erreicht."],
		["pferd","Ich hab auf Fotos meistens einfach Beine."],
		["steve","Das reicht doch."]]},
	{"id":"pferd_halbes_ohr","title":"Ein Ohr weiter", "lines":[
		["pferd","Mit dem einen Ohr hör ich dir zu."],
		["steve","Und mit dem anderen?"],
		["pferd","Da ist Hof."],
		["steve","Sind wir gleich laut?"],
		["pferd","Nicht wenn du fragst."]]},
	{"id":"pferd_luft","title":"Ungefähr zufrieden", "mood":0, "lines":[
		["pferd","Ich bin grad so zufrieden, dass ich nicht weiß, womit."],
		["steve","Kannst du's so lassen?"],
		["pferd","Ja. Ich sag's dir nur, falls es nicht hält."]]},
	{"id":"pferd_zu_viel","title":"Weniger Hilfe", "mood":3, "lines":[
		["steve","Soll ich dir was bringen?"],
		["pferd","Bring mir bitte nicht schon wieder eine Frage."],
		["steve","Okay."],
		["pferd","Danke. Das war die richtige Länge."]]},
	{"id":"pferd_rueckenwind","title":"Der Rücken", "mood":4, "lines":[
		["pferd","Wie machst du das, dass du nicht dauernd nach hinten guckst?"],
		["steve","Ich geh davon aus, da ist ungefähr dasselbe wie vorhin."],
		["pferd","Kannst du kurz nachgucken?"],
		["steve","Kann ich."]]},
	{"id":"pferd_verlegt","title":"Suchrichtung", "mood":5, "lines":[
		["steve","Was suchst du?"],
		["pferd","Den Moment, wo ich loswollte."],
		["steve","War der hier?"],
		["pferd","Nee. Hier ist jetzt der Moment, wo ich stehe."]]},
	{"id":"pferd_schwere_luft","title":"Heute nicht", "mood":2, "lines":[
		["steve","Heute müssen wir nicht so tun, als wär viel los."],
		["pferd","Das kann ich heute gut."],
		["steve","Dann machen wir das."]]},
	{"id":"pferd_umlauf","title":"Die andere Möglichkeit", "mood":6, "lines":[
		["pferd","Wenn ich mal aufhör, Pferd zu sein, was machst du dann?"],
		["steve","Frag dich, ob du Hunger hast."],
		["pferd","Und wenn ich Ja sag?"],
		["steve","Dann gucken wir danach, was du bist."]]},
	{"id":"pferd_knicks","title":"Hosenknick", "lines":[
		["pferd","Du stehst jeden Tag anders."],
		["steve","Ich hab jeden Tag dieselbe Hose an."],
		["pferd","Ich meinte dich. Die Hose steht sehr konstant."]]},
	{"id":"pferd_bevor","title":"Bevor wir loslegen", "when":"care_both", "lines":[
		["steve","Eigentlich wollt ich gerade erst anfangen."],
		["pferd","Hast du doch längst."],
		["steve","Ich hatte noch nicht entschieden, wie schnell."]]},
	{"id":"pferd_wechselgeld","title":"In der Hosentasche", "lines":[
		["steve","Manchmal steck ich beide Hände in dieselbe Hosentasche."],
		["pferd","Weil's kalt ist?"],
		["steve","Nee. Damit die sich auch mal begegnen."],
		["pferd","Ah. Grüße."]]},
	{"id":"pferd_zeichnung","title":"Fast getroffen", "lines":[
		["steve","Als Kind hab ich Pferde immer mit drei Beinen gemalt."],
		["pferd","Damit's schneller geht?"],
		["steve","Nee. Weil ich beim vierten immer den Körper zu Ende hatte."],
		["pferd","Ist mir auch mal fast passiert. Im Liegen."]]},
	{"id":"pferd_ausflucht","title":"Kein Zwischenstand", "lines":[
		["steve","Wie geht's voran?"],
		["pferd","Ich geh nicht voran. Ich geh da lang."],
		["steve","Wie geht's da lang?"],
		["pferd","Geht."]]},
	{"id":"pferd_abstand","title":"Ungefähr deine Höhe", "lines":[
		["pferd","Du siehst weiter hinten aus wie ein anderer Steve."],
		["steve","Wie ein besserer?"],
		["pferd","Das weiß ich nicht. Der ist so weit hinten."]]},
	{"id":"pferd_leere_hand","title":"Noch nicht", "when":"feed", "lines":[
		["pferd","Hast du da noch was?"],
		["steve","Die leere Hand."],
		["pferd","Zeig mal. Kannst behalten."]]},
	{"id":"pferd_zaungruss","title":"Nicht zurückrufen", "rare":true, "lines":[
		["steve","Manchmal grüß ich den Zaun, wenn mir keiner begegnet."],
		["pferd","Grüßt der zurück?"],
		["steve","Nee. Genau deswegen trau ich mich."]]},
	{"id":"pferd_wanne","title":"Warm genug", "when":"clean", "lines":[
		["steve","Als Kind hab ich die Hand erst nach dem Fuß ins Badewasser gehalten."],
		["pferd","Warum?"],
		["steve","Damit der Fuß nicht weiß, dass ich Schiss hab."],
		["pferd","Der Fuß hatte bestimmt zuerst Schiss."]]},
	{"id":"pferd_samstag","title":"Wochentagsgefühl", "rare":true, "lines":[
		["pferd","Heute fühlt sich an wie Samstag, aber nur hinten."],
		["steve","Was ist denn vorne?"],
		["pferd","Da bin ich noch nicht fertig mit Freitag."]]},
	{"id":"pferd_bitte_nichts","title":"Das reicht", "lines":[
		["steve","War noch was?"],
		["pferd","Nee. Danke fürs Fragen."],
		["steve","Gerne."],
		["pferd","Sag's nicht noch mal. Sonst muss ich wieder antworten."]]},
]
