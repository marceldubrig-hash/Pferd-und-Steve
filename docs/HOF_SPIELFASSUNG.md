# Pferd und Steve: neue Spielfassung

**Kein Zwischenauftrag für Marcel.** Diese Fassung richtet Story, sichtbare Szenen, Pflege, Hofladen und Audio technisch zusammen ein. Gesprochene Dialoge bleiben bewusst frei für Marcels Originalaufnahmen.

## Spielinhalt
- **250 Text- und Ereigniseinträge** mit vollständigen deutschen Dialogen, ausgehend von „Der freie Platz“. Das absurde Fest hat drei Vorgehensweisen und sechs tatsächlich unterschiedliche Enden. Fest erneut spielen erhält den sonstigen Fortschritt.
- **Sichtbares Geschehen auf dem Hof:** Vier fotorealistische Cutout-Figuren und 18 neue Requisiten erscheinen passend zum Ereignis und verschwinden danach. Wiederkehrende Gegenstände werden absichtlich mehrfach eingesetzt; bewusst ruhige Szenen bleiben leer. Inszenierungen werden unter dem vorhandenen HUD auf dem Hofboden platziert; schmale Displays können unwichtige Gegenstände ausblenden.
- **Pflegeaktionen** Füttern, Waschen, Trinken und ruhen. Steve läuft dabei mit einer steifen Cutout-Bewegung zum Pferd und kehrt an seine bestätigte Ausgangsposition zurück. Das Pferd senkt bzw. dreht den Kopf passend; während der Ruhe hält es an und baut Müdigkeit ab. Der Lauf- und Kollisionscode wird nicht ersetzt. Trinken ist hilfreich, aber keine neue Bestrafung.
- **Hofladen:** Durch Pflege verdiente Huf-Taler lassen sich für Möhre, Striegeln, Tränke und Strohmatte ausgeben. Kein Echtgeld, keine Werbung, keine Zufallskäufe. Fortschritt, Werte und Käufe werden lokal mit Rückfallkopie gespeichert; keine Nachteile durch Offline-Zeit.
- **Audio:** Vier eigene, dezente Pflegegeräusche. Die bestätigte Hintergrundmusik bleibt unverändert. Spätere WAV-/OGG-Aufnahmen mit den bestehenden Cue-IDs können abgerufen und für Pferdezeilen mit dem vorhandenen primitiven Kiefer-Test verbunden werden. Es gibt keine KI-Stimme, keine Ersatzaufnahmen und keinen Auto-Upload.

## Frozen Baseline
Die bestätigte Comic-Farm bei Tag und Nacht, App-Icon, die Originalsprites für das Pferd sowie Steve C, Rigdefinitionen, Perspektive, Randsolver, Stats-Code und das ursprüngliche Pflege-HUD bleiben bytegleich. Neue visuelle Elemente werden additiv darüber verwendet, nicht als Ersatz. Die Produktions-Paketkennung bleibt stehen; die Android-Pipeline verwendet für die Überprüfung eine separat installierbare Test-Paketkennung.

## Technische Prüfung
- Die fünf Headless-Suiten unter Godot 4.3 prüfen den vollständigen Storypfad (alle sechs Enden), Anlagen und Wiederholung, Shop/Pflege/Persistenz, Bewegungsrückkehr, Szenenausstattung sowie mehrere Fensterformate.
- Abbildungen und Collage-Elemente sind neue, versionierte Projektdateien für dieses Spiel. Sie sind nicht als visuell vom Nutzer freigegeben markiert. Nicht jede im Dialog erzählte Handlung ist als eigene Vollanimation vorhanden: inszeniert wird mit Cutouts, Requisiten und dem existierenden Hof.
- Echte Handhabung auf dem Galaxy Z Fold7, einschließlich Gerätewechsel während einer Szene und Geräte-Audio, ist von Simulation und Export zu unterscheiden. Kein physischer Gerätetest behauptet.
- Buildnummer, Commit, Export-Artifact und SHA-256 stehen im GitHub-Actions-Lauf.
