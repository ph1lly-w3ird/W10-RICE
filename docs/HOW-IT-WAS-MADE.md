# How W10-RICE Was Made

This document explains how the **Red Amoled** theme and its **color variants** were researched, built, verified and organized. One rule guided the work: **no guessing — everything measured on the real machine**.

- **Author and creator:** philly.weird
- **Test environment:** Windows 10 IoT Enterprise LTSC 2021 (21H2, build 19044.7725), 1920×1080 display, interactive session with per-monitor DPI awareness
- **Starting point:** [`reference/original-preset-red.reg`](../reference/original-preset-red.reg) (original Red preset by AveYo)

## 1. Starting point and the problem

The starting point was a Red preset for Windows 10. Early iterations (up to v4) had the wrong color map: they claimed slot 3 of `AccentPalette` controlled the taskbar indicator and slot 0 controlled the Start hover. The result did not match expectations.

Instead of continuing with trial and error, the approach was to **isolate each `AccentPalette` slot** and observe its real effect on the interface.

## 2. Reverse-engineering `AccentPalette` (v5)

`AccentPalette` is a 32-byte `REG_BINARY` value: **8 slots of 4 bytes** in `R,G,B,00` order. The mapping was discovered by changing slots in a controlled way, restarting Explorer, capturing the screen and reading pixels with `GetPixel`.

Real mapping confirmed on Windows 10:

| Slot | Observed effect |
|---|---|
| 0 | Dark accent — accent text and links (Red: `190,0,0`; also the base for `MenuHilight`) |
| 1 | Main accent — source of the taskbar indicator; the indicator is **65% white + 35% of this slot** |
| 2 | Start orb hover + volume-slider fill |
| 3 | Start orb pressed + volume-slider thumb |
| 4 | Start / Action Center background |
| 5 | Taskbar (front) |
| 6 | Taskbar (back) |
| 7 | Unused |

Red Amoled v5 was therefore defined as:

| Slot | RGB | Result |
|---|---|---|
| 0 | `190,0,0` | `BE 00 00` — dark accent |
| 1 | `255,255,255` | Pure white indicator |
| 2 | `255,0,0` | Red hover/fill |
| 3 | `255,0,0` | Red press/thumb |
| 4–7 | `0,0,0` | Start background, taskbar and flyouts black |

### The white indicator

Windows 10 has no dedicated value for the active-app indicator: it is calculated from slot 1. To keep the indicator **pure white**, slot 1 must be white. This also leaves some secondary accents white (the "New" badge in Start, for example). It is an unavoidable Windows 10 trade-off, documented in the [`README.md`](../README.md) and in the `.reg` file header.

Hover, pressed and slider reds do **not** depend on slot 1 — they come from slots 2 and 3. That is why the theme stays red even with a white slot 1.

### Other adjusted keys

Besides the palette, the theme adjusts:

- `Control Panel\Colors` — `Hilight`, `HotTrackingColor` and `MenuHilight` (`"R G B"` format).
- `SOFTWARE\Microsoft\Windows\DWM` — black `AccentColor` and `AccentColorInactive`, `ColorPrevalence = 1`, `ColorizationColor` and `ColorizationAfterglow` = `c4000000` (black title bars).
- `Themes\Personalize` — `ColorPrevalence = 1`, dark mode (`AppsUseLightTheme = 0`, `SystemUsesLightTheme = 0`), transparency off (`EnableTransparency = 0`, `EnabledBlurBehind = 0`).
- `HKU\.DEFAULT` — mirror of the settings for the sign-in screen/default account.
- `HKLM` — sign-in background (`Winlogon\Background = "0 0 0"`) and personalization policy (`PersonalColors_Background = "#000000"`, `PersonalColors_Accent = "-"`).

`ColorPrevalence = 1` is required for `AccentPalette` to control the taskbar on Windows 10.

## 3. Red Amoled v5 — live approval

Red v5 was applied, Explorer was restarted and the screen was captured. Pixel readings:

| Element | Measured |
|---|---|
| Taskbar | `0,0,0` |
| Active-app indicator | `255,255,255` |
| Start orb (hover) | `255,0,0` |
| Start orb (pressed) | `255,0,0` |
| Volume slider (fill) | `255,0,0` |
| Volume slider (thumb) | `255,0,0` |
| Volume flyout background | `0,0,0` |
| Title bars | black |

With v5 approved, it became the untouched base for all variants.

## 4. Creating the color variants

The rule was to keep **the exact same structure** as Red v5 and change only what defines the accent color, ensuring each variant used **one single accent color**, with no mixing.

For each accent `(R,G,B)`:

| Slot | Rule |
|---|---|
| 0 | 74.5% of the accent (rounded) — same factor that produces `190,0,0` in Red |
| 1 | `255,255,255` — white indicator in every variant |
| 2 | Full accent — Start hover and slider fill |
| 3 | Full accent — pressed and slider thumb |
| 4–7 | `0,0,0` — black |

Classic colors (`Control Panel\Colors`):

- `Hilight` = full accent (`"R G B"`)
- `HotTrackingColor` = 80.8% of the accent
- `MenuHilight` = same value as slot 0

### Chosen colors

Roxo `168,85,247` · Verde `0,230,118` · Laranja `255,122,0` · Amarelo `255,214,10` · Rosa `255,79,163` · Marrom `184,115,51` · Ciano `0,229,255` · Monocromático `255,255,255`

### Deliberate exception: Holográfico Intel

Holográfico Intel was inspired by Intel stickers and circuit blue. Because Windows 10 accepts only one color per state, the iridescent effect was built with **two stops**:

- Slot 2 = cyan-blue `0,184,255` (`#00B8FF`) → Start hover and slider fill.
- Slot 3 = violet `110,86,255` (`#6E56FF`) → Start pressed and slider thumb.
- Slot 0 = dark circuit blue `0,137,190` (`#0089BE`).

On interaction (hover → press, or dragging the slider), the color shifts from cyan to violet, echoing the holographic gradient of the sticker. It is the only intentionally multi-tone theme.

Each variant was saved as a **complete, independent `.reg` file** (UTF-16 LE with BOM, Portuguese comments), with the same `HKCU`, `HKU\.DEFAULT` and `HKLM` sections as Red v5.

## 5. Live verification of the variants

All nine variants were applied one at a time with a PowerShell harness ([`tools/verify-themes.ps1`](../tools/verify-themes.ps1)):

1. **Apply:** extract only the `HKCU` sections of the variant `.reg` to a temporary file, import it with `reg import`, restart Explorer (`Stop-Process -Name explorer -Force`) and wait for the session to settle.
2. **Capture:** with a 1920×1080 screen and DPI awareness, capture via `Graphics.CopyFromScreen`.
3. **Interact:** move the cursor to the Start button (hover), press the mouse button (pressed), open the volume flyout from the tray and read the slider.
4. **Read pixels:** sample fixed points — taskbar, indicator band, Start orb (brightest pixel in the region), hover/press tile, slider fill, thumb and flyout background.
5. **Compare:** require exact equality with each theme's expected values.

### Why the harness extracts only `HKCU`

The test session had no administrator privileges. Importing the complete `.reg` writes the initial `HKCU` sections and then **aborts** at protected keys (`HKU\.DEFAULT` and `HKLM`), potentially leaving later `HKCU` sections unapplied. The harness therefore builds a temporary `.reg` containing only `HKEY_CURRENT_USER` sections, ensuring palette, classic colors, DWM and personalization are fully applied.

> During development, an early extractor dropped non-`HKCU` section headers but let their value lines leak into the previous section, corrupting the import (the palette reverted to stock blue). The extractor was fixed to skip the entire section, including values and continuations, until the next header. Only then did the tests pass.

### Acceptance criteria

For each theme, every point had to match exactly:

- Taskbar = `0,0,0`
- Active-app indicator = `255,255,255`
- Start orb hover = expected color
- Start orb pressed = expected color
- Slider fill = expected color
- Slider thumb = expected color
- Flyout background = `0,0,0`
- Start tiles (hover `25,25,25` and press `13,13,13`) preserved

### Result

**9/9 variants passed** every criterion; Red v5 was also reconfirmed. Proof captures are published in [`verification/colors/`](verification/colors/) (36 crops) and [`verification/red/`](verification/red/) (4 Red crops). Full-screen captures were kept local because they show unrelated desktop content. Measured values are in [`VERIFICATION.md`](VERIFICATION.md).

After testing, **Red Amoled v5 was reapplied** to the machine and the palette was checked in the registry (`BE000000FFFFFF00FF000000FF000000...`).

## 6. Organization as a dotfiles repository

With the package validated, the files were organized for the public GitHub repository **`W10-RICE`**:

- Package folder renamed from `Tema-Red-Amoled-Win10` to `W10-RICE`.
- `.reg` files treated as **dotfiles**, with `kebab-case` names separated by role: `dotfiles/themes/`, `dotfiles/themes/colors/` and `dotfiles/restore/`.
- Proof captures moved to `docs/verification/red/` and `docs/verification/colors/`.
- Documentation split into an English primary set, complementary Brazilian Portuguese technical docs (`docs/pt-BR/`) and community files.
- **No bytes of the public `.reg` files were changed** during reorganization; before/after SHA-256 hashes are in [`MIGRATION.md`](MIGRATION.md).
- Machine-specific backups and full-screen captures were removed from the public tree and preserved locally outside the repository.
- GitHub CLI (`gh`) and Git were installed locally and added to the user `PATH` for versioning and publishing.

---

Made with care by **philly.weird** (with OpenCode as copilot).
