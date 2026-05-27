# clp_richpresence

Ein modernes, vollständig konfigurierbares **Discord Rich Presence System für FiveM**.

Zeigt Spielern im Discord-Profil an, dass sie auf deinem Server spielen — inkl.
Servername, Spieler-ID, Online-Spieler, Job, Rang, Fraktion, Standort, Status und
klickbaren Buttons.

- Standalone lauffähig
- ESX Legacy wird **automatisch erkannt** und liefert Job/Rang
- Mehrere Presets (Cyberpunk, Hardcore, Police, EMS, Mechanic, Minimal, …)
- Job-basiertes Auto-Preset (Polizei → `police`, EMS → `ems`, …)
- Custom Zones, GTA Zones, Straßennamen
- Status-Detection (zu Fuß, Fahrer, Beifahrer, Heli, Boot, tot, bewaffnet, im Dienst, …)
- Privacy-Mode per Command
- Saubere Exports für andere Resourcen
- Performance-schonend (Cache verhindert unnötige Native-Calls)

---

## Inhalt

1. [Installation](#installation)
2. [Discord Application erstellen](#discord-application-erstellen)
3. [Assets hochladen](#assets-hochladen)
4. [Konfiguration](#konfiguration)
5. [Presets](#presets)
6. [Templates und Platzhalter](#templates-und-platzhalter)
7. [Buttons](#buttons)
8. [Custom Zones](#custom-zones)
9. [Status-System](#status-system)
10. [Privacy-Mode](#privacy-mode)
11. [Commands](#commands)
12. [Exports](#exports)
13. [ESX Integration](#esx-integration)
14. [Multi-Server Branding](#multi-server-branding)
15. [Häufige Fehler](#häufige-fehler)

---

## Installation

1. Resource in den `resources`-Ordner kopieren: `resources/[clp]/clp_richpresence`
2. `server.cfg` ergänzen:
   ```
   ensure clp_richpresence
   ```
3. `clp_richpresence/config.lua` öffnen und anpassen (siehe unten).
4. Server neustarten oder `refresh && ensure clp_richpresence`.

**Voraussetzungen:**

- FiveM (jeder aktuelle Build)
- Optional: `es_extended` (ESX Legacy) für Job/Rang-Daten
- Keine weiteren Dependencies

---

## Discord Application erstellen

1. Öffne das [Discord Developer Portal](https://discord.com/developers/applications).
2. Klick auf **"New Application"**, vergib einen Namen (z.B. „Noun City RP").
3. Wechsle in den Tab **„General Information"** und kopiere die **Application ID**.
4. Trag die ID in `config.lua` ein:
   ```lua
   Config.DiscordAppId = 1234567890123456789
   ```
   Wichtig: ohne Anführungszeichen, als Zahl.

---

## Assets hochladen

1. Im Discord Developer Portal: deine App auswählen → **„Rich Presence" → „Art Assets"**.
2. Lade beliebig viele Bilder hoch (PNG, mindestens 512×512 empfohlen).
3. Vergib **eindeutige, lowercase, kurze Asset-Namen** (z.B. `logo`, `cyber_logo`, `police`).
4. Trag die exakten Namen in `config.lua` → `Config.Presets[...]` ein (`largeAsset`, `smallAsset`).

> **Hinweis:** Discord cached Asset-Namen aggressiv. Es kann **bis zu 10 Minuten** dauern,
> bis ein neu hochgeladenes Asset wirklich erscheint. Wenn das Asset nicht angezeigt wird,
> liegt es meistens daran (oder am falsch geschriebenen Namen). Beleidigt nicht Lua.

---

## Konfiguration

Die zentrale Datei ist `config.lua`. Ein paar Schlüsseloptionen:

| Option | Bedeutung |
|---|---|
| `Config.Debug` | F8-Konsole bekommt strukturierte Logs |
| `Config.DiscordAppId` | Application ID aus dem Developer Portal |
| `Config.ServerName` | Servername (Fallback) |
| `Config.MaxPlayers` | Maximale Spielerzahl (Fallback) |
| `Config.ActiveServerProfile` | Aktives Profil aus `Config.ServerProfiles` |
| `Config.UpdateInterval` | Wie oft Presence aktualisiert wird (ms) |
| `Config.StatusCheckInterval` | Wie oft Status (zu Fuß/Auto/…) geprüft wird |
| `Config.RotationInterval` | Rotations-Intervall für `templates`-Listen (0 = aus) |
| `Config.ActivePreset` | Standard-Preset |
| `Config.AllowClientPresetChange` | Darf der Spieler `/presencepreset` benutzen? |
| `Config.MissingPlaceholderBehavior` | `empty`, `unknown`, `keep` |

---

## Presets

Jedes Preset darf eigene Assets, Texte, Templates und Buttons definieren.

```lua
Config.Presets = {
    cyberpunk = {
        largeAsset = 'cyber_logo',
        largeText  = '{serverName} – Neon District',
        smallAsset = 'pulse',
        smallText  = '{status}',
        -- Mehrere Templates -> Rotation
        templates  = {
            '⚡ {name} | {jobLabel} | {players}/{maxPlayers} online',
            '⚡ Neon Streets | {zone} | {players}/{maxPlayers}'
        },
        -- Preset-spezifische Buttons überschreiben Config.Buttons
        buttons = {
            { enabled = true, label = 'Discord', url = 'https://discord.gg/…' }
        }
    }
}
```

Mitgeliefert: `default`, `cyberpunk`, `hardcore`, `police`, `ems`, `mechanic`,
`underground`, `minimal`.

### Job-basierte Presets (automatisch)

```lua
Config.JobPresets = {
    police    = 'police',
    ambulance = 'ems',
    mechanic  = 'mechanic'
}
```

Sobald ein Spieler einen passenden ESX-Job hat, wird automatisch das passende
Preset gewählt — überschrieben nur durch `/presencepreset` oder
`exports['clp_richpresence']:SetPreset(...)`.

---

## Templates und Platzhalter

In Templates können folgende Platzhalter verwendet werden:

| Platzhalter | Bedeutung |
|---|---|
| `{serverName}` | Servername (aus Profil oder `Config.ServerName`) |
| `{id}` | Server-ID des Spielers |
| `{name}` | Spielername (ESX oder GetPlayerName) |
| `{players}` | Online-Spielerzahl |
| `{maxPlayers}` | Maximale Spielerzahl |
| `{job}` | Jobname (intern, z.B. `police`) |
| `{jobLabel}` | Jobname (Label, z.B. „Polizist") |
| `{jobGrade}` | Job-Grade (Zahl) |
| `{jobGradeLabel}` | Job-Grade-Label (z.B. „Sergeant") |
| `{zone}` | Aktuelle Zone (Custom Zone > GTA Zone > Straße) |
| `{street}` | Straßenname |
| `{status}` | Aktueller Status (siehe unten) |
| `{ping}` | Spieler-Ping |
| `{uptime}` | Server-Uptime in Sekunden |

Fehlt ein Wert, wird er gemäß `Config.MissingPlaceholderBehavior` ersetzt:
- `'empty'` → leer
- `'unknown'` → `Config.UnknownLabel` (Default: "Unbekannt")
- `'keep'` → Platzhalter bleibt stehen (nur für Debug)

---

## Buttons

```lua
Config.Buttons = {
    { enabled = true, label = 'Discord beitreten', url = 'https://discord.gg/…' },
    { enabled = true, label = 'Server joinen',     url = 'fivem://connect/127.0.0.1:30120' }
}
```

- Maximal 2 Buttons (Discord-Limit)
- Buttons können pro Preset überschrieben werden (`Config.Presets[...].buttons`)
- URLs werden validiert (`https://`, `http://`, `fivem://`)
- Ungültige Buttons werden geräuschlos verworfen (im Debug geloggt)

---

## Custom Zones

```lua
Config.CustomZones = {
    { label = 'Pillbox Medical Center', coords = vector3(306.0, -590.0, 43.0), radius = 100.0 },
    { label = 'Red Circle Nightclub',   coords = vector3(-561.0, 286.0, 82.0), radius = 90.0 }
}
```

Sobald sich der Spieler im Radius einer Custom Zone befindet, wird `{zone}` durch
deren Label ersetzt — andernfalls fällt das System auf die GTA-Zone und dann auf
den Straßennamen zurück.

---

## Status-System

Folgende Status werden automatisch erkannt:

- `walking` – Zu Fuß
- `driving` – Fahrer
- `passenger` – Beifahrer
- `flying` – Heli/Flugzeug
- `boating` – Boot
- `swimming` – Im Wasser
- `dead` – Bewusstlos
- `armed` – Bewaffnet (zu Fuß)
- `duty` – Im Dienst (wenn Job in `JobPresets`)
- `default` – Fallback

Texte sind in `Config.StatusTexts` frei überschreibbar — und können selbst
Platzhalter enthalten:

```lua
Config.StatusTexts.duty = 'Im Dienst als {jobLabel}'
```

---

## Privacy-Mode

Spieler können per Command `/presenceprivacy` umschalten. Standardmäßig werden
Name, Job und Zone ausgeblendet und ein Override-Template verwendet:

```lua
Config.Privacy = {
    hideName     = true,
    hideJob      = true,
    hideZone     = true,
    hideStatus   = false,
    nameLabel    = 'Anonym',
    jobLabel     = 'Privat',
    zoneLabel    = 'Privat',
    forceTemplate = '{serverName} | {players}/{maxPlayers} Spieler'
}
```

`forceTemplate` auf `false` setzen, wenn nur einzelne Werte ersetzt werden sollen.

---

## Commands

| Command | Beschreibung |
|---|---|
| `/presence` | Zeigt aktuelles Preset, Status und Presence-Text |
| `/presencepreset <name>` | Setzt lokal ein anderes Preset (sofern erlaubt) |
| `/presenceprivacy` | Schaltet Privacy-Mode um |

---

## Exports

Andere Resourcen können dynamisch eingreifen:

```lua
-- Custom Status (z.B. „Im Einsatz", „Im Rennen", „Im Gefängnis")
exports['clp_richpresence']:SetCustomStatus('Im Einsatz')

-- Custom Status wieder entfernen (Status-Detection übernimmt wieder)
exports['clp_richpresence']:ClearCustomStatus()

-- Preset programmatisch setzen
exports['clp_richpresence']:SetPreset('police')

-- Aktuelle Presence-Daten abfragen (für Debug/UI)
local data = exports['clp_richpresence']:GetCurrentPresenceData()

-- Privacy-Mode steuern
exports['clp_richpresence']:SetPrivacy(true)
```

Server-seitig:

```lua
local n = exports['clp_richpresence']:GetOnlinePlayers()
local u = exports['clp_richpresence']:GetUptimeSeconds()
```

---

## ESX Integration

Wenn `es_extended` läuft, wird ESX automatisch über `getSharedObject` erkannt
(Legacy 1.10+ und ältere Forks via Event). Daraus werden gezogen:

- Spielername (ESX `name`/`firstName`)
- `job.name`, `job.label`
- `job.grade`, `job.grade_label`

Ohne ESX gibt es saubere Fallbacks (`GetPlayerName`, leere Job-Felder), **keine
nil-Crashes**, **keine Pflichtabhängigkeit**.

---

## Multi-Server Branding

```lua
Config.ActiveServerProfile = 'event'

Config.ServerProfiles = {
    default = { serverName = 'Noun City RP',           maxPlayers = 128 },
    test    = { serverName = 'Noun City RP – Test',    maxPlayers =  32 },
    event   = { serverName = 'Noun City RP – Event',   maxPlayers = 200 }
}
```

So kannst du dieselbe Resource für mehrere Server nutzen — nur den Profil-Key
umschalten, fertig.

---

## Häufige Fehler

**Rich Presence wird gar nicht angezeigt**
- Discord muss laufen und der gleiche User wie in FiveM eingeloggt sein.
- `Config.DiscordAppId` korrekt? Ohne Anführungszeichen, als Zahl?
- Discord → Einstellungen → Aktivitätsstatus → „Aktuelle Aktivität als
  Statusmeldung anzeigen" muss aktiviert sein.

**Assets erscheinen nicht / das Discord-Bild bleibt leer**
- Asset-Namen exakt wie im Developer Portal? Lowercase, ohne Leerzeichen?
- Nach dem Hochladen kann es **bis zu 10 Minuten** dauern, bis das Asset live ist.
- Manche Bildgrößen werden von Discord gnadenlos abgelehnt — 512×512 PNG ist sicher.

**Buttons funktionieren nicht / werden nicht angezeigt**
- URLs müssen mit `https://`, `http://` oder `fivem://` beginnen.
- Discord zeigt Buttons **nur anderen Personen** an, nicht dir selbst.

**FiveM oder Discord starten als Administrator (eines davon)**
- Beide Programme müssen mit den **gleichen Rechten** laufen, sonst „sehen" sie sich nicht.

**Spielerzahl bleibt bei 1**
- Stats werden per Event abgefragt, das passiert alle `Config.UpdateInterval` ms.
- Im Singleplayer-Test ist 1 völlig korrekt.

**ESX-Daten erscheinen nicht**
- `es_extended` muss **vor** `clp_richpresence` in der `server.cfg` starten.
- Im Debug-Modus erscheint „ESX erkannt", wenn alles passt.

---

## Lizenz

MIT — siehe `LICENSE`.
