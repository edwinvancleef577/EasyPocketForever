# EasyPocket for OctoWoW Forever

**v1.1 · Interface 16001 · VanCleef**

[Download ZIP](https://github.com/edwinvancleef577/EasyPocketForever/archive/refs/heads/main.zip) · [Deutsch](#deutsch)

Keep a whole set of actions behind one button on your action bar. For example, put nine combat spells in a pocket that opens when you start attacking. Keep mounts and professions in a second pocket that only appears outside combat.

![A 3 × 3 pocket named Spells in Minimal mode next to its matching action-bar shortcut](docs/images/EasyPocketForever.png)

## Install

1. Close the Forever client and extract the ZIP.
2. Rename the extracted folder to `EasyPocketForever` and put it in `_forever_/Interface/AddOns/`. Check that the file is directly at `EasyPocketForever/EasyPocketForever.toc`.
3. Start the game, enable EasyPocket and enter `/ep options` or left-click the minimap icon.

EasyCore is included. EasyPocket works independently of the other Easy add-ons. If you already had a single pocket, its actions stay in pocket 1.

With EasyTooltip 1.7, customize item shortcuts under **/ett items** and spells, macros and pet actions under **/ett spells**. Edit and save a section to use that layout. EasyPocket shares only the shortcut type, ID and icon for display. Macro commands stay private.

## Make your first pocket

1. Outside combat, select one of the six numbered pocket icons. Give it a name and choose from 54 icons on three pages. You can also drop an action onto a numbered icon to copy its artwork.
2. Choose 2–5 columns and 2–5 rows. **Framed** adds a window around the slots. **Minimal** leaves empty slots transparent. The preview shows the selected pocket's contents at a smaller scale.
3. Click **Open pocket**. Drag spells, abilities, macros, pet actions or usable items into the open grid. Left-click a shortcut to use it. Right-click to remove it. Dropping another action on a filled slot replaces the shortcut.
4. Drag the numbered pocket icon from settings onto a free action-bar slot. Click it to open or close the pocket. The icon in the pocket's title bar works too.

The first drag creates a character macro and later drags reuse it. Leave a character macro slot free. To remove the action-bar shortcut, Shift-drag it off the bar outside combat and clear the cursor. The pocket, its contents and its macro stay intact.

## Choose when it opens

| Open | Behavior |
|---|---|
| Manual | Toggle the pocket yourself. |
| In combat | Open on entering combat and close when combat ends. |
| Out of combat | Hide during combat and reopen afterward. |
| Attack or combat | Open when melee auto-attack starts or you enter combat, whichever comes first. Close when both end. |

Each pocket has its own rule. A manual toggle lasts until the next automatic transition. Attack detection depends on the client reporting auto-attack. If you use EasyCast, select **WoW** for plain hostile right-click to keep native right-click auto-attack. Unsupported automatic modes fall back to Manual.

## Tips and commands

- Drag the title bar to move a pocket. **Normal** slots measure 44 UI units and **Small** slots measure 35. They follow UI scale. Clear occupied trailing slots before shrinking the grid.
- Use uniquely named macros. A pet action follows that slot on your current pet. Edit assignments, sizes and action-bar shortcuts outside combat.
- `/ep` or a right-click on the minimap icon toggles the selected pocket. Use `/ep 1` through `/ep 6` for a particular pocket. `/ep reset` restores positions only.
- `/ep profile` lists profiles for this character. `/ep profile Tank` selects Tank, copying the current settings only for a new name. Type `/reload` to apply. Use `/ep profile default` and reload to return to the original profile. The alternative command is `/epf`.

## Deutsch

**EasyPocket v1.1 für OctoWoW Forever** · [ZIP herunterladen](https://github.com/edwinvancleef577/EasyPocketForever/archive/refs/heads/main.zip)

Ein Platz auf der Aktionsleiste reicht für eine ganze Sammlung von Aktionen. Im Bild oben siehst du neun Zauber in einer Tasche und rechts daneben das passende Symbol auf der Aktionsleiste. Du kannst zum Beispiel eine Tasche beim Angriff öffnen und eine zweite mit Reittieren und Berufen nur außerhalb des Kampfes einblenden.

### Installation

Spiel beenden, ZIP entpacken und den entpackten Ordner in `EasyPocketForever` umbenennen. Die Datei muss direkt unter `_forever_/Interface/AddOns/EasyPocketForever/EasyPocketForever.toc` liegen. Spiel starten und EasyPocket aktivieren. EasyCore ist enthalten. Weitere Add-ons sind nicht erforderlich. Die bisherige Belegung bleibt in Tasche 1 erhalten.

Mit EasyTooltip 1.7 lassen sich die Tooltips für Gegenstände unter **/ett items** und für Zauber, Makros und Begleiteraktionen unter **/ett spells** anpassen. Zum Aktivieren einen Bereich bearbeiten und speichern. EasyPocket übergibt nur Typ, ID und Symbol für die Anzeige. Makrobefehle bleiben privat.

### Erste Tasche einrichten

1. Außerhalb des Kampfes `/ep options` eingeben oder mit der linken Maustaste auf das Minimap-Symbol klicken. Eines der sechs nummerierten Taschensymbole auswählen. Namen vergeben und aus 54 Motiven auf drei Seiten wählen. Eine Aktion auf das nummerierte Symbol ziehen, um ihr Bild zu übernehmen.
2. Je 2–5 Spalten und Zeilen einstellen. **Fenster** zeigt einen Rahmen um die Tasche. Bei **Minimal** bleiben leere Plätze innen durchsichtig. Die Vorschau zeigt die tatsächlichen Aktionen verkleinert.
3. **Tasche öffnen** anklicken. Fähigkeiten, Zauber, Makros, Pet-Aktionen oder Gegenstände in die offene Tasche ziehen. Linksklick führt die Aktion aus, Rechtsklick entfernt die Verknüpfung. Auf einem belegten Platz ersetzt die neue Aktion die bisherige.
4. Das nummerierte Taschensymbol aus den Einstellungen oder das Symbol der geöffneten Tasche auf einen freien Platz der Aktionsleiste ziehen. Ein Klick öffnet oder schließt die Tasche.

Beim ersten Ziehen wird ein Charakter-Makro angelegt und später wiederverwendet. Dafür einen Makroplatz freihalten. Zum Entfernen außerhalb des Kampfes die Umschalttaste gedrückt halten, das Symbol von der Leiste ziehen und den Mauszeiger leeren. Tasche, Inhalt und Makro bleiben erhalten.

### Wann soll die Tasche erscheinen?

Unter **Öffnen** für jede Tasche eine Regel wählen.

| Einstellung | Verhalten |
|---|---|
| Manuell | Du öffnest und schließt die Tasche selbst. |
| Im Kampf | Öffnet zu Kampfbeginn und schließt bei Kampfende. |
| Außer Kampf | Blendet die Tasche im Kampf aus und danach wieder ein. |
| Angriff oder Kampf | Öffnet bereits beim automatischen Nahkampfangriff oder bei Kampfbeginn. Schließt, wenn beides endet. |

Eine manuelle Änderung gilt bis zum nächsten automatischen Wechsel. Die Angriffserkennung hängt von der Meldung des Clients ab. Wer mit EasyCast den automatischen Angriff per Rechtsklick starten möchte, wählt für einfache Rechtsklicks auf Gegner **WoW**. Bei fehlender Unterstützung bleibt die manuelle Bedienung möglich.

### Tipps und Befehle

- Fenster an der Titelleiste verschieben. **Normal** hat 44, **Klein** 35 UI-Einheiten pro Seite. Das Raster folgt der UI-Skalierung. Vor dem Verkleinern die letzten belegten Plätze leeren.
- Makros eindeutig benennen. Pet-Aktionen folgen dem Aktionsplatz des aktuellen Begleiters. Belegung, Größe und Leistenplätze außerhalb des Kampfes ändern.
- Rechtsklick auf das Minimap-Symbol oder `/ep` schaltet die gewählte Tasche um. Mit `/ep 1` bis `/ep 6` eine bestimmte Tasche öffnen oder schließen. `/ep reset` setzt nur die Positionen zurück.
- `/ep profile` listet die Profile dieser Figur auf. `/ep profile Tank` wählt Tank und kopiert bei einem neuen Namen die aktuellen Einstellungen. Mit `/reload` anwenden. Mit `/ep profile default` und erneutem Laden zum ursprünglichen Profil zurückkehren. Alternativbefehl `/epf`.

## License

See [LICENSE](LICENSE). For OctoWoW. Use on official Blizzard-operated services is excluded.
