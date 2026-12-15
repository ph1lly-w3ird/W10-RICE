<div align="center">

# W10-RICE

**A pixel-verified AMOLED red theme and nine color variants for Windows 10 — packaged as clean registry dotfiles.**

[![Validation](https://github.com/ph1lly-w3ird/W10-RICE/actions/workflows/validate.yml/badge.svg?branch=main)](https://github.com/ph1lly-w3ird/W10-RICE/actions/workflows/validate.yml)
[![License: MIT](https://img.shields.io/github/license/ph1lly-w3ird/W10-RICE?color=3DA639&style=flat-square)](LICENSE)
[![Windows 10 only](https://img.shields.io/badge/Windows%2010-only-0078D6?style=flat-square&logo=windows&logoColor=white)](#compatibility)
[![GitHub stars](https://img.shields.io/github/stars/ph1lly-w3ird/W10-RICE?style=flat-square&logo=github)](https://github.com/ph1lly-w3ird/W10-RICE/stargazers)

By **[philly.weird](https://github.com/ph1lly-w3ird)**

</div>

---

## Overview

**W10-RICE** packages the approved **Red Amoled v5** Windows 10 theme and **nine independent color variants** as versionable `.reg` dotfiles. The goal is a clean, minimal AMOLED look: pure black taskbar and shell surfaces, a white active-app indicator, accent colors applied only where they belong, and a safe stock restore file.

Every published theme was applied on a real Windows 10 machine, Explorer was restarted, the screen was captured and the result was checked by reading pixels. No compatibility, coverage or performance numbers are claimed beyond what is documented in [Verification](docs/VERIFICATION.md).

## Preview — Red Amoled

| Start · hover | Start · pressed | Volume slider |
|:---:|:---:|:---:|
| <img src="docs/verification/red/2a-zoom-iniciar-hover.png" width="170" alt="Red Amoled Start orb on hover"> | <img src="docs/verification/red/3a-zoom-iniciar-pressionado.png" width="170" alt="Red Amoled Start orb pressed"> | <img src="docs/verification/red/4a-zoom-slider.png" width="380" alt="Red Amoled volume slider"> |

<p align="center">
  <img src="docs/verification/red/1a-zoom-taskbar.png" alt="Red Amoled black taskbar with white active-app indicator" width="82%">
</p>

### Color variants

| | | |
|:---:|:---:|:---:|
| **Roxo** `#A855F7`<br><img src="docs/verification/colors/Roxo-4-slider.png" width="260" alt="Roxo volume slider"> | **Verde** `#00E676`<br><img src="docs/verification/colors/Verde-4-slider.png" width="260" alt="Verde volume slider"> | **Laranja** `#FF7A00`<br><img src="docs/verification/colors/Laranja-4-slider.png" width="260" alt="Laranja volume slider"> |
| **Amarelo** `#FFD60A`<br><img src="docs/verification/colors/Amarelo-4-slider.png" width="260" alt="Amarelo volume slider"> | **Rosa** `#FF4FA3`<br><img src="docs/verification/colors/Rosa-4-slider.png" width="260" alt="Rosa volume slider"> | **Marrom** `#B87333`<br><img src="docs/verification/colors/Marrom-4-slider.png" width="260" alt="Marrom volume slider"> |
| **Ciano** `#00E5FF`<br><img src="docs/verification/colors/Ciano-4-slider.png" width="260" alt="Ciano volume slider"> | **Monocromático** `#FFFFFF`<br><img src="docs/verification/colors/Monocromatico-4-slider.png" width="260" alt="Monocromatico volume slider"> | **Holográfico Intel** `#00B8FF` → `#6E56FF`<br><img src="docs/verification/colors/Holografico-Intel-4-slider.png" width="260" alt="Holografico Intel volume slider"> |

## Features

- **Red Amoled v5 base:** pure black taskbar (`0,0,0`), white active-app indicator (`255,255,255`), red Start hover/pressed (`255,0,0`) and red volume slider fill/thumb (`255,0,0`), with black title bars.
- **Nine standalone color variants:** Roxo, Verde, Laranja, Amarelo, Rosa, Marrom, Ciano, Monocromático and Holográfico Intel.
- **One accent per theme:** each variant uses a single accent color with no mixing. **Holográfico Intel** is the documented exception, pairing circuit cyan-blue on hover/fill with violet on press/thumb for an iridescent effect.
- **Complete themes, not patches:** each `.reg` writes the full palette and related keys; the last merged file wins.
- **Safe restore:** `dotfiles/restore/stock-windows10.reg` returns the modified keys to Windows 10 stock values.
- **Live-verified results:** 10/10 themes passed pixel checks; 40 cropped proof captures are published in [`docs/verification/`](docs/verification/).
- **Clean dotfiles:** UTF-16 LE with BOM, Brazilian Portuguese comments inside each file, lowercase `kebab-case` names and byte-preserved content.
- **Documented reverse engineering:** the real Windows 10 `AccentPalette` slot map is explained in [`docs/TECHNICAL-REFERENCE.md`](docs/TECHNICAL-REFERENCE.md).
- **Static CI validation:** GitHub Actions checks encodings, registry structure, palettes, restore values, protected base hash, documentation links and repository hygiene.

## Themes

All apply-ready files live in [`dotfiles/themes/`](dotfiles/themes/).

| Theme | Dotfile | Accent | RGB | Hex | Preview |
|---|---|---|---|---|---|
| **Red Amoled** | [`red-amoled.reg`](dotfiles/themes/red-amoled.reg) | Red | `255,0,0` | `#FF0000` | [slider](docs/verification/red/4a-zoom-slider.png) |
| Roxo | [`colors/roxo.reg`](dotfiles/themes/colors/roxo.reg) | Purple | `168,85,247` | `#A855F7` | [slider](docs/verification/colors/Roxo-4-slider.png) |
| Verde | [`colors/verde.reg`](dotfiles/themes/colors/verde.reg) | Green | `0,230,118` | `#00E676` | [slider](docs/verification/colors/Verde-4-slider.png) |
| Laranja | [`colors/laranja.reg`](dotfiles/themes/colors/laranja.reg) | Orange | `255,122,0` | `#FF7A00` | [slider](docs/verification/colors/Laranja-4-slider.png) |
| Amarelo | [`colors/amarelo.reg`](dotfiles/themes/colors/amarelo.reg) | Yellow | `255,214,10` | `#FFD60A` | [slider](docs/verification/colors/Amarelo-4-slider.png) |
| Rosa | [`colors/rosa.reg`](dotfiles/themes/colors/rosa.reg) | Pink | `255,79,163` | `#FF4FA3` | [slider](docs/verification/colors/Rosa-4-slider.png) |
| Marrom | [`colors/marrom.reg`](dotfiles/themes/colors/marrom.reg) | Brown | `184,115,51` | `#B87333` | [slider](docs/verification/colors/Marrom-4-slider.png) |
| Ciano | [`colors/ciano.reg`](dotfiles/themes/colors/ciano.reg) | Cyan | `0,229,255` | `#00E5FF` | [slider](docs/verification/colors/Ciano-4-slider.png) |
| Monocromático | [`colors/monocromatico.reg`](dotfiles/themes/colors/monocromatico.reg) | White | `255,255,255` | `#FFFFFF` | [slider](docs/verification/colors/Monocromatico-4-slider.png) |
| Holográfico Intel | [`colors/holografico-intel.reg`](dotfiles/themes/colors/holografico-intel.reg) | Cyan-blue → violet | `0,184,255` / `110,86,255` | `#00B8FF` / `#6E56FF` | [slider](docs/verification/colors/Holografico-Intel-4-slider.png) |

Full catalog, slot values and generation rules: [`docs/COLORS.md`](docs/COLORS.md).

## Compatibility

| Item | Details |
|---|---|
| **Operating system** | **Windows 10 only.** Verified on Windows 10 IoT Enterprise LTSC 2021 (21H2, build 19044.7725). The palette mapping differs on Windows 11, which is not supported. |
| **Verification display** | 1920×1080 with per-monitor DPI awareness. Live-test sampling coordinates are tuned for this resolution. |
| **Privileges** | `HKCU` sections apply without administrator rights. `HKU\.DEFAULT` (sign-in screen) and `HKLM` (secure screen) sections require elevation; merge through Explorer and accept UAC for the complete theme. |
| **Dependencies** | None. No third-party software, services or background processes. |
| **Tested behavior** | 10/10 themes passed the live pixel verification documented in [`docs/VERIFICATION.md`](docs/VERIFICATION.md). Other Windows 10 builds may behave differently. |

> **Not affiliated with Microsoft.** Registry changes can affect your system. Create a System Restore point or export your own backup before applying any theme.

## Installation

### 1. Get the repository

```bash
git clone https://github.com/ph1lly-w3ird/W10-RICE.git
cd W10-RICE
```

Or download the repository as a ZIP and extract it.

### 2. Back up your current configuration

Create a System Restore point and/or export your registry. This public repository intentionally does **not** include machine-specific backups.

### 3. Apply one theme

Pick **one** file from `dotfiles/themes/`:

- **Main theme:** `dotfiles/themes/red-amoled.reg`
- **Color variant:** `dotfiles/themes/colors/<color>.reg`

**Through Explorer (recommended):** right-click the `.reg` file → **Merge** → confirm the Registry Editor prompt → accept the UAC elevation.

**Through an elevated terminal:**

```powershell
reg import .\dotfiles\themes\red-amoled.reg
```

### 4. Reload the shell

Sign out and sign back in for the full effect. To restart Explorer instead:

```powershell
Stop-Process -Name explorer -Force
```

> **Apply only one theme at a time.** Each file is complete and independent; the last merged file is active. The same palette is written to `HKU\.DEFAULT` and `HKLM`, so non-elevated imports can stop partway and leave a partial theme.

## Usage

### Switch to another color

Merge the desired file from `dotfiles/themes/colors/`, then sign out and back in (or restart Explorer). The previous theme is replaced.

### Restore Windows 10 stock values

Merge [`dotfiles/restore/stock-windows10.reg`](dotfiles/restore/stock-windows10.reg) with elevation, then sign out and back in.

| Goal | File |
|---|---|
| Apply Red Amoled v5 | [`dotfiles/themes/red-amoled.reg`](dotfiles/themes/red-amoled.reg) |
| Apply a color variant | [`dotfiles/themes/colors/`](dotfiles/themes/colors/) |
| Restore Windows 10 stock values | [`dotfiles/restore/stock-windows10.reg`](dotfiles/restore/stock-windows10.reg) |

### Validate the repository without touching the registry

```powershell
pwsh -NoProfile -File .\tools\validate-dotfiles.ps1
```

This static validator is the same one used by GitHub Actions.

## Verification

Measured on Windows 10 IoT Enterprise LTSC 2021 (21H2, build 19044.7725) at 1920×1080:

| Theme | Taskbar | Indicator | Hover / fill | Pressed / thumb | Flyout background |
|---|---|---|---|---|---|
| Red Amoled | `0,0,0` | `255,255,255` | `255,0,0` | `255,0,0` | `0,0,0` |
| Roxo | `0,0,0` | `255,255,255` | `168,85,247` | `168,85,247` | `0,0,0` |
| Verde | `0,0,0` | `255,255,255` | `0,230,118` | `0,230,118` | `0,0,0` |
| Laranja | `0,0,0` | `255,255,255` | `255,122,0` | `255,122,0` | `0,0,0` |
| Amarelo | `0,0,0` | `255,255,255` | `255,214,10` | `255,214,10` | `0,0,0` |
| Rosa | `0,0,0` | `255,255,255` | `255,79,163` | `255,79,163` | `0,0,0` |
| Marrom | `0,0,0` | `255,255,255` | `184,115,51` | `184,115,51` | `0,0,0` |
| Ciano | `0,0,0` | `255,255,255` | `0,229,255` | `0,229,255` | `0,0,0` |
| Monocromático | `0,0,0` | `255,255,255` | `255,255,255` | `255,255,255` | `0,0,0` |
| Holográfico Intel | `0,0,0` | `255,255,255` | `0,184,255` | `110,86,255` | `0,0,0` |

**Result: 10/10 themes passed.** In every theme the Start tiles also preserved their `25,25,25` (hover) and `13,13,13` (press) backgrounds.

- Methods, sampling points and reproduction steps: [`docs/VERIFICATION.md`](docs/VERIFICATION.md)
- Published proof captures (40 cropped PNGs): [`docs/verification/red/`](docs/verification/red/) and [`docs/verification/colors/`](docs/verification/colors/)
- Live test harness: [`tools/verify-themes.ps1`](tools/verify-themes.ps1)

### Known trade-off: white active-app indicator

Windows 10 derives the active-app indicator from slot 1 of `AccentPalette`; there is no separate value for it. To keep the indicator pure white, slot 1 is white in every theme. As a result, a few secondary accents also become white (for example, the "New" badge in Start). Hover, pressed and volume-slider colors come from slots 2 and 3 and are unaffected.

## Project Structure

```text
W10-RICE/
├─ .github/
│  ├─ ISSUE_TEMPLATE/                 # bug report, feature request, config
│  ├─ workflows/validate.yml          # GitHub Actions static validation
│  ├─ dependabot.yml
│  └─ pull_request_template.md
├─ dotfiles/
│  ├─ README.md                       # dotfile conventions and usage
│  ├─ themes/
│  │  ├─ red-amoled.reg               # main theme v5 (approved base)
│  │  └─ colors/                      # 9 complete color variants
│  └─ restore/
│     └─ stock-windows10.reg          # restores Windows 10 stock values
├─ docs/
│  ├─ README.md                       # documentation index
│  ├─ COLORS.md                       # color catalog and generation rules
│  ├─ TECHNICAL-REFERENCE.md          # registry keys, slot map, exact values
│  ├─ HOW-IT-WAS-MADE.md              # research, generation and test method
│  ├─ VERIFICATION.md                 # measured results and proof index
│  ├─ MIGRATION.md                    # legacy layout map and SHA-256 hashes
│  ├─ verification/                   # 40 cropped PNG proof captures
│  │  ├─ red/
│  │  └─ colors/
│  └─ pt-BR/                          # complementary Portuguese technical docs
├─ reference/
│  ├─ README.md
│  └─ original-preset-red.reg         # original Red preset by AveYo
├─ tools/
│  ├─ validate-dotfiles.ps1           # static CI validator (no registry writes)
│  └─ verify-themes.ps1               # live pixel-verification harness
├─ CODE_OF_CONDUCT.md
├─ CONTRIBUTING.md
├─ CHANGELOG.md
├─ LICENSE
├─ README.md
├─ SECURITY.md
├─ .editorconfig
├─ .gitattributes
└─ .gitignore
```

## Documentation

| English (primary) | Português (PT-BR, complementary) |
|---|---|
| [Documentation index](docs/README.md) | [Índice da documentação](docs/README.md#português-pt-br--documentação-técnica-complementar) |
| [Color catalog](docs/COLORS.md) | [Catálogo de cores](docs/pt-BR/CORES.md) |
| [Technical reference](docs/TECHNICAL-REFERENCE.md) | [Referência técnica](docs/pt-BR/REFERENCIA-TECNICA.md) |
| [How it was made](docs/HOW-IT-WAS-MADE.md) | [Como foi feito](docs/pt-BR/COMO-FOI-FEITO.md) |
| [Verification](docs/VERIFICATION.md) | [Verificação](docs/pt-BR/VERIFICACAO.md) |
| [Migration and hashes](docs/MIGRATION.md) | [Migração e hashes](docs/pt-BR/MIGRACAO.md) |
| [Dotfile guide](dotfiles/README.md) | — |

## Contributing

Contributions are welcome. Please read [`CONTRIBUTING.md`](CONTRIBUTING.md) and follow the [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md).

- Use the issue templates for bug reports and feature requests.
- Run `pwsh -NoProfile -File .\tools\validate-dotfiles.ps1` before opening a pull request.
- Never include private backups, credentials, personal data, or full desktop screenshots.
- Keep `.reg` files UTF-16 LE with BOM and preserve the approved Red Amoled v5 base.

Security-sensitive reports should use GitHub's private advisory flow described in [`SECURITY.md`](SECURITY.md).

## Credits

- **Author, creator and maintainer:** [philly.weird](https://github.com/ph1lly-w3ird)
- **Original Red preset reference:** AveYo (see [`reference/original-preset-red.reg`](reference/original-preset-red.reg))
- **Palette reverse engineering, variant generation, live verification, documentation and repository maintenance:** developed by philly.weird with OpenCode as an AI copilot.

## License

[MIT](LICENSE) © 2026 philly.weird.
