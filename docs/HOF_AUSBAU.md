# Pferd und Steve: Hofausbau ohne Vertonung

## Umfang dieser Fassung
- **250 eigenständige Inhalte:** Die 23 Einträge aus b89 bleiben erhalten, dazu kommen 208 neue optionale Hofereignisse und 19 Einträge der verzweigten Festgeschichte. Nicht jede Zeile zählt als eigenes Ereignis.
- **Der freie Platz** läuft unverändert bis zum bekannten Abschluss. Der Hof öffnet anschließend den optionalen Katalog. Nach ungefähr drei weiteren aktiven Minuten beginnt das Dorffest. Die Hauptwege verlangen weder eine bestimmte Uhrzeit noch niedrige Bedürfnisse oder neue Gegenstände.
- **Drei Vorgehensweisen:** amtlich absagen, selbst feiern, als beendet melden. Nach eigenen Wegszenen gibt es je eine zweite Entscheidung und je zwei unterschiedliche Abschlüsse.
- **Andere Wege spielen:** Nach dem Ende den Knopf über dem bisherigen Pflegebereich wählen; wiederholt nur das Fest mit kürzeren Pausen. Gesehene Nebenereignisse, der erste Bogen und bisher gefundene Enden bleiben erhalten.
- **Nebenereignisse:** vier Bereiche (Hofbüro, Pflege, Nacht, Pferd/Steve), mit Einzelgeschichten und abgeschlossenen Mehrteilern. Auslöser sind unter anderem letzte Pflegeaktion, Ruhe, Tag/Nacht, Pferdestimmung, Wiederkehr nach mindestens zehn Minuten und abgeschlossene Vorereignisse. Mehrere Bereiche wechseln sich ab. Seltene Ereignisse starten erst nach einer längeren aktiven Spielzeit. Nicht alle Ereignisse sind bei einem einzigen Besuch zu sehen; Abwesenheit verändert keine Pflegewerte.
- Die Steigerung bleibt textbasiert und eigenständig: normaler Hofalltag zuerst, später Dorfsatire, gelegentlich derbe Sprache und erzählte Cartoon-Slapstickmomente. Keine Serienfiguren oder kopierten Szenen.

## Geschützt und ausgeklammert
Die Dateien der bestätigten Farm, aller Sprites, des Rigs, der Kollision, der Pflegewerte, der bisherigen Musik und des HUD bleiben gleich. Die Texte liegen separat; Wiederaufnahme/Routenstatus gehören nur zum Story-Spielstand. Alle neuen Zeilen stehen in den Aufnahmebüchern. Noch keine neuen Audioaufnahmen, keine neuen Grafiken, kein Shop, kein nicht freigegebener Steve-/Schlafentwurf. Die offenen Bereiche sind separat in der [Bestandsaufnahme](STORY_MILESTONE.md) dokumentiert.

## Prüfung und Testpaket
- Headless Godot 4.3: `godot --headless --path . --script res://tests/story_flow.gd`. Prüft beide Geschichten, sechs tatsächliche Pfadausgänge per UI-Signal, optionale Bedingungen, den eindeutigen und vollständig erreichbaren Katalog, Spielstand und Wiederholung, die bestehenden Pflegewerte sowie Kartenpositionen in vier Fensterformaten.
- Dieser Build erhält eine separate Android-Paketkennung. Er ersetzt weder die alte App noch die b89-Test-App. Zum Testen nichts deinstallieren. Vollständige physische Fold7-Abnahme und Nutzersichtfreigabe bleiben getrennt von automatischen Tests.
- Der Build-Run dokumentiert Buildnummer, Commit, Datum, APK und deren SHA-256.
