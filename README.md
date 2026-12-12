# 🥁 Tung Tung Tung Sahur – Minigames Map (UEFN / Fortnite)

Eine Minigame-Map für **Fortnite (UEFN)** mit:

| Feature | Was es macht |
|---|---|
| 🥁 **Tung Tung Tung Sahur Skin** | Knopf in der Lobby → du läufst als Tung Tung Tung Sahur herum (nochmal drücken = aus) |
| 🌪️ **Zone Wars** | Sturm-Runden, **nur NH AR (Episch)** |
| ⚔️ **1v1** | Gewinner bleibt drin, **sehr viele Waffen**, **unendlich Ressourcen** |
| 💥 **FFA** | Jeder gegen jeden, endlos, **nur Pump + NH AR (beide Episch)**, **unendlich Ressourcen** |
| 🔢 **Geheimcode-Panel** | Ziffernblock, Code **1940** → geheimer Raum mit **OP XP-Trampolin** |
| 🪽 **Flying-Perk** | 300 V-Bucks |
| 🛡️ **Immortal-Perk** | 300 V-Bucks – 10.000 HP, die sich ständig wieder auffüllen |

---

## 📁 Dateien

```
verse/
  utils.verse                 Hilfsfunktionen
  arena_round_device.verse    Zone Wars + 1v1 (gleiches Gerät, 2x platzieren)
  ffa_device.verse            Free For All
  secret_code_device.verse    Geheimcode-Panel (1940)
  xp_trampoline_device.verse  OP XP-Trampolin
  perk_shop_device.verse      Flying + Immortal
  sahur_skin_device.verse     Tung Tung Tung Sahur Skin
```

## 🚀 Installation

1. **UEFN** öffnen → neues Projekt (z. B. „Blank“-Vorlage).
2. Oben **Verse → Verse Explorer** → Rechtsklick auf deinen Projekt-Ordner → **„Add new Verse file“** und den Inhalt jeder Datei aus `verse/` hineinkopieren (gleicher Dateiname).
3. **Verse → Build Verse Code** (Strg+Shift+B).
4. Die Geräte erscheinen jetzt im **Content Browser** unter `CreativeDevices` → in die Map ziehen.
5. Bei jedem Gerät im **Details-Panel** die Felder ausfüllen (siehe unten).

---

## 🗺️ Map-Aufbau (Vorschlag)

```
            ┌──────────── LOBBY ─────────────┐
            │  [Sahur-Skin]   [Flying 300]   │
            │  [Immortal 300] [Code-Panel]   │
            │                                │
            │  [Zone Wars] [1v1] [FFA]       │ ← Beitreten-Knöpfe
            │  Spawn-Pads (alle hier!)       │
            └────────────────────────────────┘
   Zone-Wars-Arena     1v1-Arena       FFA-Arena      Geheimer Raum
   (Sturm)             (2 Spawns)      (8+ Spawns)    (XP-Trampolin)
```

**Wichtig:** Alle **Player Spawner** stehen in der Lobby. Wer stirbt, landet in der Lobby. FFA-Spieler werden automatisch zurück in die FFA geschickt.

**Inseleinstellungen:** *Spawn-Ort* = Spawn-Pads, *Respawn* = An, *Eliminierung: Items behalten* = Aus.

---

## ⚙️ Geräte einrichten

### 🌪️ Zone Wars (`arena_round_device` #1)

| Feld | Wert |
|---|---|
| ModeName | `Zone Wars` |
| JoinButton | Knopf „Zone Wars“ in der Lobby |
| LeaveButton | Knopf „Verlassen“ |
| ArenaSpawns | 8–16 **Teleporter** in der Zone-Wars-Arena (als *Ziel* einstellen) |
| LobbyTeleporter | 1 Teleporter in der Lobby |
| ItemRemover | 1 **Item Remover** |
| WeaponGranters | **1** Item Granter → **NH AR, Episch (lila)** |
| ResourceGranters | leer (oder Holz/Stein/Metall, wenn du willst) |
| Storms | 1 **Advanced Storm Controller** + **Advanced Storm Beacons** für die Phasen |
| MinPlayers / MaxPlayers | `2` / `16` |
| WinnerStays | `false` |

### ⚔️ 1v1 (`arena_round_device` #2)

| Feld | Wert |
|---|---|
| ModeName | `1v1` |
| ArenaSpawns | **2** Teleporter (je einer pro Seite) |
| WeaponGranters | **viele** Item Granter (Liste unten) |
| ResourceGranters | 3 Granter: Holz 999, Stein 999, Metall 999 |
| ResourceRefillSeconds | `5` → wird alle 5 s aufgefüllt = **unendlich** |
| ClassSelectors | optional: Class Selector + Class Designer mit unendlich Baumaterial/Munition |
| Storms | **leer** |
| MinPlayers / MaxPlayers | `2` / `2` |
| WinnerStays | `true` (Gewinner bleibt, nächster aus der Warteschlange kommt rein) |

**Waffen-Vorschlag für 1v1** (je einen Item Granter, Seltenheit Episch/Legendär):
Pump Shotgun · Tactical/Maven Shotgun · NH AR · Hammer AR · Burst AR · SMG · Tac SMG · Pistole · Sniper (Heavy/Hunting) · Raketenwerfer · Granaten · Shockwave-Granaten · Medkit · Schildtrank / Splash · Chug Jug
> Welche Waffen genau verfügbar sind, hängt vom aktuellen UEFN-Itemkatalog ab – im Item Granter einfach aussuchen.

Granter-Einstellung: **Grant: An Spieler**, **On Grant Action: Keep All**, **Equip: Erstes Item**.

### 💥 FFA (`ffa_device`)

| Feld | Wert |
|---|---|
| JoinButton | Knopf „FFA“ in der Lobby |
| LeaveButton | Knopf **in der FFA-Arena** zum Verlassen |
| ArenaSpawns | 8+ Teleporter, verteilt in der Arena |
| WeaponGranters | **2** Granter: **Pump (Episch)**, **NH AR (Episch)** |
| ResourceGranters | Holz/Stein/Metall 999 → **unendlich** |
| LobbySpawners | **alle** Player Spawner der Lobby |
| ElimScore | optional Score Manager (+1 pro Kill) |

### 🔢 Geheimcode-Panel (`secret_code_device`)

| Feld | Wert |
|---|---|
| OpenPanelButton | Knopf am Panel (z. B. auf ein Wand-Prop mit „???“ setzen) |
| SecretCode | `1940` |
| SecretRoomTeleporter | Teleporter-Ziel im geheimen Raum |
| Trampoline | dein `xp_trampoline_device` |

Beim Drücken erscheint ein Ziffernblock (0–9, **C** = löschen, **OK**, **X** = schließen).

### 🟢 OP XP-Trampolin (`xp_trampoline_device`)

| Feld | Wert |
|---|---|
| BounceTriggers | **Trigger-Gerät** direkt auf das Trampolin (Bouncer/Trampolin-Prop). *Times Can Trigger* = unbegrenzt, *Trigger Delay* = 0 |
| Accolades | **Accolades-Gerät**, XP auf das Maximum stellen |
| AwardsPerBounce | `3` (Belohnungen pro Sprung) |
| CooldownSeconds | `0.5` |
| RequireUnlock | `true` = nur mit Code 1940 |

### 🪽🛡️ Perk-Shop (`perk_shop_device`)

| Feld | Wert |
|---|---|
| FlyBuyButton / ImmortalBuyButton | 2 Knöpfe in der Lobby (Text: „Flying – 300 V-Bucks“ usw.) |
| FlyItemGranter | Granter mit einem Flug-Item (z. B. **Jetpack**, wenn im Katalog) |
| AllSpawners | alle Player Spawner (Perks nach Respawn wieder geben) |
| ImmortalMaxHealth | `10000` |
| FreeTestMode | `true` zum Testen, für Veröffentlichung siehe unten |

Gekaufte Perks werden **gespeichert** (Verse Persistence) und bleiben auch beim nächsten Besuch.

### 🥁 Tung Tung Tung Sahur Skin (`sahur_skin_device`)

1. Ein **Tung-Tung-Tung-Sahur-3D-Modell** (`.fbx`) in UEFN importieren (z. B. selbst in Blender gemacht, oder eins mit passender Lizenz).
2. Rechtsklick → **Blueprint Class** → Elternklasse **Creative Prop** → das Mesh hinein → **Kollision aus** (sonst blockiert es dich selbst).
3. Im Gerät: `SkinButton` = Knopf in der Lobby, `SahurAsset` = dein Prop, `HeightOffset` anpassen, falls das Modell im Boden steckt.
4. Optional: das Modell zusätzlich als **große Statue** in die Lobby stellen. 🥁

---

## ⚠️ Ehrliche Hinweise

- **Echte Skins gehen nicht:** In UEFN kann man keine eigenen Spieler-Skins hochladen. Darum versteckt das Gerät deinen Charakter, und ein Sahur-Modell folgt dir. Das sieht gut aus, bei schnellen Bewegungen kann es aber leicht ruckeln, und Animationen (Laufen, Schießen) hat das Modell nicht.
- **V-Bucks:** Echte V-Bucks kann man **nur über Epics offizielles In-Island-Transactions-System** verlangen (deine Insel muss dafür veröffentlicht und freigeschaltet sein, den Preis von 300 V-Bucks legst du dort fest). Mein Code zieht selbst **keine** V-Bucks ab. Nach einem bestätigten Kauf rufst du `GrantFly(Agent)` bzw. `GrantImmortal(Agent)` auf. Bis dahin: `FreeTestMode = true`.
- **Fliegen:** Verse hat keine direkte „Fliegen“-Funktion, darum gibt der Perk ein Flug-Item (z. B. Jetpack).
- **Immortal** heilt alle 0,1 s auf 10.000 HP. Ein einziger Treffer mit über 10.000 Schaden oder der Fall aus der Map tötet trotzdem.
- **XP:** Epic begrenzt Accolade-XP pro Spieler. Reine XP-Farm-Maps verstoßen gegen die Island-Regeln und werden bei der Veröffentlichung oft abgelehnt. Das Trampolin ist hinter dem Geheimcode versteckt, „unendlich XP“ gibt es aber trotzdem nicht.
- **Tung Tung Tung Sahur** ist ein Internet-Meme. Prüf vor der Veröffentlichung, ob das Modell die Epic-Inhaltsrichtlinien erfüllt.
- Der Verse-Code wurde **nicht in UEFN kompiliert** (das geht nur unter Windows/UEFN). Wenn beim Build ein Fehler kommt, kopier mir die Fehlermeldung, dann fixe ich sie.
