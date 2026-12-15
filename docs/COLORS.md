# Color Catalog

All themes live in [`../dotfiles/themes/`](../dotfiles/themes/). The main theme is `red-amoled.reg`; color variants live in `colors/`.

Each variant is a **complete, independent theme**: pure black taskbar, white active-app indicator, black title bars, black sign-in background and black flyouts. Every variant uses **only its own accent color**, with no mixing between themes. The single intentional exception is **Holográfico Intel**, which uses two stops for an iridescent effect.

## Overview

| Theme | File | Accent | RGB | Hex | Hover / fill | Pressed / thumb |
|---|---|---|---|---|---|---|
| **Red Amoled** | `red-amoled.reg` | Red | `255,0,0` | `#FF0000` | `255,0,0` | `255,0,0` |
| Roxo | `colors/roxo.reg` | Purple | `168,85,247` | `#A855F7` | `168,85,247` | `168,85,247` |
| Verde | `colors/verde.reg` | Green | `0,230,118` | `#00E676` | `0,230,118` | `0,230,118` |
| Laranja | `colors/laranja.reg` | Orange | `255,122,0` | `#FF7A00` | `255,122,0` | `255,122,0` |
| Amarelo | `colors/amarelo.reg` | Yellow | `255,214,10` | `#FFD60A` | `255,214,10` | `255,214,10` |
| Rosa | `colors/rosa.reg` | Pink | `255,79,163` | `#FF4FA3` | `255,79,163` | `255,79,163` |
| Marrom | `colors/marrom.reg` | Brown | `184,115,51` | `#B87333` | `184,115,51` | `184,115,51` |
| Ciano | `colors/ciano.reg` | Cyan | `0,229,255` | `#00E5FF` | `0,229,255` | `0,229,255` |
| Monocromático | `colors/monocromatico.reg` | White | `255,255,255` | `#FFFFFF` | `255,255,255` | `255,255,255` |
| Holográfico Intel | `colors/holografico-intel.reg` | Cyan-blue + violet | `0,184,255` / `110,86,255` | `#00B8FF` / `#6E56FF` | `0,184,255` | `110,86,255` |

## Palette slots and classic colors

Summary of what each theme writes. Slots 4–7 are always `0,0,0`; slot 1 is always white.

| Theme | Slot 0 | Slot 1 | Slot 2 | Slot 3 | `Hilight` | `HotTrackingColor` | `MenuHilight` |
|---|---|---|---|---|---|---|---|
| Red Amoled | `190,0,0` | `255,255,255` | `255,0,0` | `255,0,0` | `255 0 0` | `206 0 0` | `190 0 0` |
| Roxo | `125,63,184` | `255,255,255` | `168,85,247` | `168,85,247` | `168 85 247` | `136 69 200` | `125 63 184` |
| Verde | `0,171,88` | `255,255,255` | `0,230,118` | `0,230,118` | `0 230 118` | `0 186 95` | `0 171 88` |
| Laranja | `190,91,0` | `255,255,255` | `255,122,0` | `255,122,0` | `255 122 0` | `206 99 0` | `190 91 0` |
| Amarelo | `190,159,7` | `255,255,255` | `255,214,10` | `255,214,10` | `255 214 10` | `206 173 8` | `190 159 7` |
| Rosa | `190,59,121` | `255,255,255` | `255,79,163` | `255,79,163` | `255 79 163` | `206 64 132` | `190 59 121` |
| Marrom | `137,86,38` | `255,255,255` | `184,115,51` | `184,115,51` | `184 115 51` | `149 93 41` | `137 86 38` |
| Ciano | `0,171,190` | `255,255,255` | `0,229,255` | `0,229,255` | `0 229 255` | `0 185 206` | `0 171 190` |
| Monocromático | `190,190,190` | `255,255,255` | `255,255,255` | `255,255,255` | `255 255 255` | `206 206 206` | `190 190 190` |
| Holográfico Intel | `0,137,190` | `255,255,255` | `0,184,255` | `110,86,255` | `0 184 255` | `0 149 206` | `0 137 190` |

Full key map and slot behavior: [`TECHNICAL-REFERENCE.md`](TECHNICAL-REFERENCE.md).

## Color rules

- **Slot 0:** 74.5% of the accent (rounded) — dark accent, accent text/links and base for `MenuHilight`.
- **Slot 1:** white in every theme — required to keep the Windows 10 active-app indicator pure white.
- **Slots 2 and 3:** full accent — hover/fill and pressed/thumb.
- **Control Panel\Colors:** `Hilight` = full accent; `HotTrackingColor` = 80.8% of the accent (rounded); `MenuHilight` = slot 0.

### Holográfico Intel

Inspired by Intel stickers and circuit blue:

- **Slot 2 — `0,184,255` (`#00B8FF`):** circuit cyan-blue; Start hover and volume-slider fill.
- **Slot 3 — `110,86,255` (`#6E56FF`):** violet; Start pressed and slider thumb.
- **Slot 0 — `0,137,190` (`#0089BE`):** dark circuit blue; accent text/links.

On interaction (hover → press, or dragging the slider), the color shifts from cyan to violet, echoing the holographic gradient of the sticker.

## Usage

1. Pick **one** file — the last merged file wins.
2. Right-click → **Merge** → accept the UAC prompt.
3. Sign out and back in (or restart Explorer).

> **Do not mix files.** Variants are not add-ons: each one writes the full palette and replaces the previous theme.
