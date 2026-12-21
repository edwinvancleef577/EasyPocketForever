# EasyPocket for OctoWoW Forever

Keep up to 16 spells and items in a compact, movable pocket.

**0.2.1-alpha · Interface 16001 · VanCleef**  
Tested with simulated Lua events. In-game verification is pending.

## Installation

Exit the game. Clone this repository into the Forever client's `Interface/AddOns` folder, or extract the GitHub ZIP and rename the extracted directory to `EasyPocketForever`. Check the exact case and layout:

`Interface/AddOns/EasyPocketForever/EasyPocketForever.toc`

EasyCore is included. No extra downloads or other Easy add-ons are required. Keep Vanilla versions in the Vanilla client.

## First steps

Open `/ep`, choose **Edit** and drag spells or items into the grid. Click two slots to swap them. Right-click removes a shortcut, not the item. Choose **Done** to use actions. Entering combat ends editing. Start with a harmless buff. Use +/– to switch sizes.

Drag the title bar to move a window. Use `/ep reset` to reset positions only. `/ep profile` lists profiles for this character. `/ep profile Tank` selects Tank, copying the current settings only if the name is new. Type `/reload` to apply. Use `/ep profile default` and reload to return to the original settings. The alternative command is `/epf`.

## Deutsch

Verwalte bis zu 16 Zauber und Gegenstände in einer kompakten, verschiebbaren Tasche.

Die Alpha wurde in Lua simuliert. Der Spieltest steht noch aus. Spiel beenden, entpackten GitHub-Ordner in `EasyPocketForever` umbenennen und direkt in den Forever-Ordner `Interface/AddOns` legen. Groß- und Kleinschreibung beachten. EasyCore ist enthalten.

Öffne `/ep`, wähle **Bearbeiten** und ziehe Zauber oder Gegenstände in die Tasche. Klicke zwei Plätze zum Tauschen an. Rechtsklick entfernt nur die Verknüpfung. **Fertig** aktiviert die Aktionen. Kampfbeginn beendet die Bearbeitung. Teste zuerst einen harmlosen Buff. +/– wechselt die Größe.

Fenster an der Titelleiste verschieben. `/ep reset` setzt nur Positionen zurück. `/ep profile` listet die Profile dieses Charakters auf. `/ep profile Tank` wählt Tank und kopiert bei einem neuen Namen die aktuellen Einstellungen. Mit `/reload` anwenden. Mit `/ep profile default` und erneutem Laden kommst du zurück. Alternativer Befehl: `/epf`.

## License

See [LICENSE](LICENSE). For OctoWoW; use on official Blizzard-operated services is excluded.
