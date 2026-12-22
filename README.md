# EasyPocket for OctoWoW Forever

Four movable pockets with 2–5 rows and columns. Your original grid is pocket 1.

**0.3.2-alpha · Interface 16001 · VanCleef**
Tested with simulated Lua events. In-game verification is pending.

## Installation

Exit the game. Clone this repository into the Forever client's `Interface/AddOns` folder, or extract the GitHub ZIP and rename the extracted directory to `EasyPocketForever`. Check the exact case and layout:

`Interface/AddOns/EasyPocketForever/EasyPocketForever.toc`

EasyCore is included. No extra downloads or other Easy add-ons are required. Keep Vanilla versions in the Vanilla client.

## First steps

Left-click the minimap icon or a pocket's top-left bag icon to configure pockets (`/ep options`). Choose a pocket, set rows, columns and icon size, then open it. Right-click the minimap icon or use `/ep` to toggle the selected pocket. `/ep 1` through `/ep 4` toggle individual pockets.

Drag spells from the spellbook or items from your bags onto slots. Dropping on a filled slot replaces the shortcut. Left-click to use, right-click to remove only the shortcut. No edit mode. Change slots and sizes outside combat. Clear occupied trailing slots before shrinking.

Drag the **bag icon at the top left of the pocket** onto a free action-bar slot, or use **To action bar** or `/ep bar` for the selected pocket. The first drag creates a character macro; later drags reuse it. Unrelated macros are never overwritten. The macro toggles that pocket through a secure button when available. Combat behavior needs in-game testing. If necessary use a manual macro such as `/ep 1` outside combat.

Drag the title bar to move a window. Use `/ep reset` to reset positions only. `/ep profile` lists profiles for this character. `/ep profile Tank` selects Tank, copying the current settings only if the name is new. Type `/reload` to apply. Use `/ep profile default` and reload to return to the original settings. The alternative command is `/epf`.

## Deutsch

Vier verschiebbare Taschen mit jeweils 2–5 Zeilen und Spalten. Die bisherige Belegung bleibt in Tasche 1.

Die Alpha wurde in Lua simuliert. Der Spieltest steht noch aus. Spiel beenden, entpackten GitHub-Ordner in `EasyPocketForever` umbenennen und direkt in den Forever-Ordner `Interface/AddOns` legen. Groß- und Kleinschreibung beachten. EasyCore ist enthalten.

Linksklick auf das Minimap-Symbol oder das Taschensymbol oben links öffnet die Einstellungen (`/ep options`). Hier Tasche wählen, Spalten, Zeilen und Symbolgröße einstellen und die Tasche öffnen. Rechtsklick auf das Minimap-Symbol oder `/ep` schaltet die gewählte Tasche um. `/ep 1` bis `/ep 4` öffnen und schließen die einzelnen Taschen.

Zauber aus dem Zauberbuch oder Gegenstand aus dem Rucksack hineinziehen. Auf einem belegten Platz wird die Verknüpfung ersetzt. Linksklick führt die Aktion aus, Rechtsklick entfernt nur die Verknüpfung. Es gibt keinen Bearbeitungsmodus. Belegung und Größe außerhalb des Kampfes ändern. Vor dem Verkleinern die letzten belegten Plätze leeren.

Das **Taschensymbol oben links** auf einen freien Aktionsleistenplatz ziehen. Alternativ **Auf Aktionsleiste** oder `/ep bar` für die gewählte Tasche nutzen. Dabei wird bei Bedarf ein Charakter-Makro erstellt und wiederverwendet. Fremde Makros bleiben erhalten. Die Schaltfläche für den Kampf muss im Spiel geprüft werden. Alternativ außerhalb des Kampfes ein Makro mit `/ep 1` anlegen.

Fenster an der Titelleiste verschieben. `/ep reset` setzt nur Positionen zurück. `/ep profile` listet die Profile dieses Charakters auf. `/ep profile Tank` wählt Tank und kopiert bei einem neuen Namen die aktuellen Einstellungen. Mit `/reload` anwenden. Mit `/ep profile default` und erneutem Laden kommst du zurück. Alternativer Befehl: `/epf`.

## License

See [LICENSE](LICENSE). For OctoWoW; use on official Blizzard-operated services is excluded.
