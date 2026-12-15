# Technical Reference

What each `.reg` changes on Windows 10, how `AccentPalette` behaves, and the exact values used by every theme.

> Measurements were taken on **Windows 10 IoT Enterprise LTSC 2021 (21H2, build 19044.7725)**. Behavior can vary across other Windows 10 builds; this mapping does not apply to Windows 11.

## Registry keys written by themes

Every file in `dotfiles/themes/` (main theme and color variants) uses the same structure:

| Key | Value | Notes |
|---|---|---|
| `HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Accent` | `AccentColorMenu = dword:ff000000` | Menu/flyout color (opaque black, ARGB) |
| | `StartColorMenu = dword:ff000000` | Base for UWP modals (opaque black, ARGB) |
| | `AccentPalette = hex:...` | 8 slots × `R,G,B,00` — see below |
| `HKCU\Control Panel\Colors` | `HotTrackingColor = "R G B"` | 80.8% of the accent (rounded) |
| | `Hilight = "R G B"` | Full accent |
| | `MenuHilight = "R G B"` | Same as slot 0 (74.5% of the accent) |
| `HKCU\SOFTWARE\Microsoft\Windows\DWM` | `AccentColor = dword:ff000000` | Active title bars: black |
| | `AccentColorInactive = dword:ff000000` | Inactive title bars: black |
| | `ColorPrevalence = dword:00000001` | Required for the palette to control the taskbar |
| | `ColorizationColor = dword:c4000000` | Colorization color (alpha `c4`, black) |
| | `ColorizationAfterglow = dword:c4000000` | Afterglow color (alpha `c4`, black) |
| `HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize` | `ColorPrevalence = dword:00000001` | Keeps the accent color visible |
| | `AppsUseLightTheme = dword:00000000` | Dark mode for apps |
| | `SystemUsesLightTheme = dword:00000000` | Dark mode for the shell |
| | `EnabledBlurBehind = dword:00000000` | No blur |
| | `EnableTransparency = dword:00000000` | No transparency (AMOLED) |
| `HKU\.DEFAULT\...` | Mirror of `Accent`, `Colors`, `DWM` and `Personalize` | Sign-in screen / default account |
| `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon` | `Background = "0 0 0"` | Sign-in screen background |
| `HKLM\Software\Policies\Microsoft\Windows\Personalization` | `PersonalColors_Background = "#000000"` | Secure screen background (Ctrl+Alt+Del) |
| | `PersonalColors_Accent = "-"` | Removes custom accent from the secure screen |

**Privilege notes:** `HKCU` sections apply without administrator rights. `HKU\.DEFAULT` and `HKLM` sections require elevation — merging through Explorer and accepting UAC writes everything. Without elevation, `reg import` can stop at the protected keys and leave the theme partially applied.

**Value formats:**

- `dword`: 32-bit value in ARGB (`AARRGGBB`) notation for shell colors; e.g. `ff000000` = opaque black, `c4000000` = black with alpha `0xC4`.
- `AccentPalette`: 32-byte binary, 8 slots of 4 bytes in `R,G,B,00` order (the fourth byte is always `00`, matching Windows defaults).
- `Control Panel\Colors`: decimal `"R G B"` strings separated by spaces.

## Real `AccentPalette` mapping

| Slot | Bytes | Role on Windows 10 |
|---|---|---|
| 0 | `R,G,B,00` | Dark accent — accent text/links; base of `MenuHilight` |
| 1 | `R,G,B,00` | Main accent — **source of the taskbar indicator**: `65% white + 35% slot 1` |
| 2 | `R,G,B,00` | **Start orb hover** + **volume-slider fill** |
| 3 | `R,G,B,00` | **Start orb pressed** + **slider thumb** |
| 4 | `R,G,B,00` | Start / Action Center background |
| 5 | `R,G,B,00` | Taskbar (front) |
| 6 | `R,G,B,00` | Taskbar (back) |
| 7 | `R,G,B,00` | Unused |

### The white-indicator trade-off

Windows 10 has no separate value for the active-app indicator: it always derives from slot 1. For the indicator to be `255,255,255`, slot 1 must be white in **every** variant — which also leaves a few secondary accents white (the "New" badge in Start, Settings accent icons, etc.). Hover, pressed and slider colors come from slots 2 and 3 and are unaffected.

### Variant generation rule

For an accent `(R,G,B)`:

```text
slot 0 = round(0.745 × (R,G,B))   # dark accent (75%)
slot 1 = 255,255,255              # white (white indicator)
slot 2 = (R,G,B)                  # full accent
slot 3 = (R,G,B)                  # full accent
slot 4..7 = 0,0,0                 # black
```

`Control Panel\Colors`:

```text
Hilight          = full accent                  ("R G B")
HotTrackingColor = round(0.808 × accent)         ("R G B")
MenuHilight      = slot 0                        ("R G B")
```

The `0.745` factor was chosen because it reproduces the Red slot 0 (`190,0,0`); `0.808` reproduces Red's `HotTrackingColor` (`206,0,0`).

## Values per theme

Slots 4–7 are always `0,0,0` in every theme.

### Red Amoled (main theme)

| Slot | RGB | Hex |
|---|---|---|
| 0 | `190,0,0` | `#BE0000` |
| 1 | `255,255,255` | `#FFFFFF` |
| 2 | `255,0,0` | `#FF0000` |
| 3 | `255,0,0` | `#FF0000` |

`Hilight = "255 0 0"` · `HotTrackingColor = "206 0 0"` · `MenuHilight = "190 0 0"`

### Color variants

| Theme | Slot 0 | Slot 1 | Slot 2 (hover/fill) | Slot 3 (press/thumb) | `Hilight` | `HotTrackingColor` | `MenuHilight` |
|---|---|---|---|---|---|---|---|
| Roxo | `125,63,184` | `255,255,255` | `168,85,247` | `168,85,247` | `168 85 247` | `136 69 200` | `125 63 184` |
| Verde | `0,171,88` | `255,255,255` | `0,230,118` | `0,230,118` | `0 230 118` | `0 186 95` | `0 171 88` |
| Laranja | `190,91,0` | `255,255,255` | `255,122,0` | `255,122,0` | `255 122 0` | `206 99 0` | `190 91 0` |
| Amarelo | `190,159,7` | `255,255,255` | `255,214,10` | `255,214,10` | `255 214 10` | `206 173 8` | `190 159 7` |
| Rosa | `190,59,121` | `255,255,255` | `255,79,163` | `255,79,163` | `255 79 163` | `206 64 132` | `190 59 121` |
| Marrom | `137,86,38` | `255,255,255` | `184,115,51` | `184,115,51` | `184 115 51` | `149 93 41` | `137 86 38` |
| Ciano | `0,171,190` | `255,255,255` | `0,229,255` | `0,229,255` | `0 229 255` | `0 185 206` | `0 171 190` |
| Monocromático | `190,190,190` | `255,255,255` | `255,255,255` | `255,255,255` | `255 255 255` | `206 206 206` | `190 190 190` |
| Holográfico Intel | `0,137,190` | `255,255,255` | `0,184,255` | `110,86,255` | `0 184 255` | `0 149 206` | `0 137 190` |

## Restore file

`dotfiles/restore/stock-windows10.reg` restores the same keys to Windows 10 stock values:

- `Explorer\Accent`: `AccentColorMenu = ffd77800`, `StartColorMenu = ff9e5a00`, `AccentPalette = a6d8ff00 76b9ed00 429ce300 0078d700 005a9e00 00427500 00264200 f7630c00`
- `Control Panel\Colors`: `HotTrackingColor = "0 102 204"`, `Hilight = "0 120 215"`, `MenuHilight = "0 120 215"`
- `DWM`: `AccentColor = ffd77800`, `ColorizationColor = c40078d7`, `ColorizationAfterglow = c40078d7`, `EnableWindowColorization = 0` (`HKCU`) / `00000044` (`.DEFAULT`); removes `AccentColorInactive`
- `Themes\Personalize`: `ColorPrevalence = 0`, `AppsUseLightTheme = 1`, `SystemUsesLightTheme = 1`, `EnabledBlurBehind = 0`, `EnableTransparency = 1`
- `Winlogon\Background = "0 0 0"`; policies `PersonalColors_Background` and `PersonalColors_Accent` removed

The public repository intentionally does **not** ship machine-specific backups. Export the keys on your own PC or create a System Restore point before applying a theme.
