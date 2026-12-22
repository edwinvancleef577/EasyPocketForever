# EasyPocket for OctoWoW Forever

Four movable pockets with 2–5 rows and columns. Your original grid is pocket 1.

**0.3.1-alpha · Interface 16001 · VanCleef**
Tested with simulated Lua events. In-game verification is pending.

## Installation

Exit the game. Clone this repository into the Forever client's `Interface/AddOns` folder, or extract the GitHub ZIP and rename the extracted directory to `EasyPocketForever`. Check the exact case and layout:

`Interface/AddOns/EasyPocketForever/EasyPocketForever.toc`

EasyCore is included. No extra downloads or other Easy add-ons are required. Keep Vanilla versions in the Vanilla client.

## First steps

Outside combat open a pocket with `/ep 1` through `/ep 4` or switch with < and >. Drag the **bag icon at the top left of the window** onto a free action-bar slot. This creates a character macro on first drag and reuses it. Existing unrelated macros are never overwritten. The macro toggles that pocket through a secure button when available. Combat behavior needs in-game testing. If necessary use a manual macro such as `/ep 1` outside combat. `/ep bar` picks up the pocket selected with the arrows.

Open `/ep`, choose **Edit** and drag spells or items into the grid. Click two slots to swap them. Right-click removes a shortcut, not the item. Choose **Done** to use actions. Entering combat ends editing. Start with a harmless buff. Width and height cycle from 2 through 5. Move occupied slots before shrinking. Larger/Smaller changes icon size.

Drag the title bar to move a window. Use `/ep reset` to reset positions only. `/ep profile` lists profiles for this character. `/ep profile Tank` selects Tank, copying the current settings only if the name is new. Type `/reload` to apply. Use `/ep profile default` and reload to return to the original settings. The alternative command is `/epf`.

## Deutsch

Vier verschiebbare Taschen mit jeweils 2–5 Zeilen und Spalten. Die bisherige Belegung bleibt in Tasche 1.

Die Alpha wurde in Lua simuliert. Der Spieltest steht noch aus. Spiel beenden, entpackten GitHub-Ordner in `EasyPocketForever` umbenennen und direkt in den Forever-Ordner `Interface/AddOns` legen. Groß- und Kleinschreibung beachten. EasyCore ist enthalten.

Außerhalb des Kampfes `/ep 1` bis `/ep 4` verwenden oder mit < und > wechseln. Das **Taschensymbol oben links im Fenster** auf einen freien Aktionsleistenplatz ziehen. Dabei wird bei Bedarf ein Charakter-Makro erstellt und wiederverwendet. Fremde Makros bleiben erhalten. Die Schaltfläche für den Kampf muss im Spiel geprüft werden. Alternativ außerhalb des Kampfes ein Makro mit `/ep 1` anlegen. `/ep bar` nimmt die mit den Pfeilen ausgewählte Tasche auf den Cursor.

Öffne `/ep`, wähle **Bearbeiten** und ziehe Zauber oder Gegenstände in die Tasche. Klicke zwei Plätze zum Tauschen an. Rechtsklick entfernt nur die Verknüpfung. **Fertig** aktiviert die Aktionen. Kampfbeginn beendet die Bearbeitung. Teste zuerst einen harmlosen Buff. Breite und Höhe wechseln von 2 bis 5. Vor dem Verkleinern die letzten belegten Plätze verschieben.

Fenster an der Titelleiste verschieben. `/ep reset` setzt nur Positionen zurück. `/ep profile` listet die Profile dieses Charakters auf. `/ep profile Tank` wählt Tank und kopiert bei einem neuen Namen die aktuellen Einstellungen. Mit `/reload` anwenden. Mit `/ep profile default` und erneutem Laden kommst du zurück. Alternativer Befehl: `/epf`.

## License

See [LICENSE](LICENSE). For OctoWoW; use on official Blizzard-operated services is excluded.
