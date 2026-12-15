# Changelog

All notable changes to **W10-RICE** are documented in this file.

The project follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) conventions and uses semantic versioning for the theme package. Author and creator: **philly.weird**.

## v5.2 — 2026-12-15 — Dotfiles organization, documentation and public release

### Added

- English primary documentation: `README.md`, `docs/README.md`, `docs/COLORS.md`, `docs/TECHNICAL-REFERENCE.md`, `docs/HOW-IT-WAS-MADE.md`, `docs/VERIFICATION.md`, `docs/MIGRATION.md` and `dotfiles/README.md`.
- Complementary Brazilian Portuguese technical documentation in `docs/pt-BR/`.
- Community and repository files: `LICENSE` (MIT), `CONTRIBUTING.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `.editorconfig`, `.gitattributes`, `.gitignore`, issue templates and pull request template.
- Static validation script `tools/validate-dotfiles.ps1`, which checks `.reg` encoding and structure, expected palette and key values, the protected Red Amoled v5 base hash, restore values, relative Markdown links and repository hygiene.
- GitHub Actions workflow `.github/workflows/validate.yml` running the static validator on pushes to `main` and pull requests, plus monthly Dependabot checks for workflow updates.
- Public repository publication at [ph1lly-w3ird/W10-RICE](https://github.com/ph1lly-w3ird/W10-RICE).

### Changed

- Reorganized the legacy `Tema-Red-Amoled-Win10` package as the **W10-RICE** dotfiles repository:
  - `dotfiles/themes/red-amoled.reg` — approved Red Amoled v5 main theme.
  - `dotfiles/themes/colors/*.reg` — nine complete color variants with lowercase kebab-case names.
  - `dotfiles/restore/stock-windows10.reg` — restores the modified keys to Windows 10 stock values.
  - `reference/original-preset-red.reg` — original Red preset preserved for historical reference.
  - `tools/verify-themes.ps1` — live pixel-verification harness updated for the new paths.
- Moved proof captures to `docs/verification/red/` (4 crops) and `docs/verification/colors/` (36 crops).
- Updated the live verification harness output path to `docs/verification/colors/`.
- Replaced the previous Portuguese README with the English project README.

### Removed

- Machine-specific pre-theme registry backup and its internal README were removed from the public tree and preserved locally outside the repository.
- Four full-screen Red captures that showed unrelated desktop content were removed from the public tree. Only the cropped proof captures are published.

### Preserved

- **No bytes of the public `.reg` files changed** during the reorganization; files were only moved and renamed. SHA-256 hashes before and after are recorded in `docs/MIGRATION.md` and `docs/pt-BR/MIGRACAO.md`.
- Red Amoled v5 remains the approved, untouched base theme with its protected SHA-256 hash enforced by the validator.
- All dotfiles under `dotfiles/` remain UTF-16 LE with BOM and keep their Brazilian Portuguese comments.
- Live verification results remain 10/10 themes passed on Windows 10 IoT Enterprise LTSC 2021 (21H2, build 19044.7725), 1920×1080.
- Red Amoled v5 remained applied on the development machine after verification.

## v5.1 — 2026-12-15 — Color variants

### Added

- Nine complete, independent color variants in the legacy `Cores/` folder: Roxo, Verde, Laranja, Amarelo, Rosa, Marrom, Ciano, Monocromático and Holográfico Intel.
- Live verification of all nine variants: apply theme, restart Explorer, capture screen and read pixels. Each variant passed every criterion (36 proof captures).
- Documentation of the white active-app indicator trade-off (slot 1 is white).

### Changed

- Each variant uses only its own single accent color. Holográfico Intel is the documented intentional exception: circuit cyan-blue on hover/slider fill and violet on press/slider thumb.
- Red Amoled v5 was reapplied and confirmed in the registry after the variant test run.

## v5 — 2026-12-15 — Red Amoled approved

### Added

- Red Amoled v5 verified live by pixel sampling:
  - Taskbar `0,0,0`
  - Active-app indicator `255,255,255`
  - Start orb hover and pressed `255,0,0`
  - Volume slider fill and thumb `255,0,0`
  - Volume flyout background `0,0,0`
  - Black title bars
- Windows 10 restore file for stock values.

### Fixed

- Corrected the real `AccentPalette` slot map, confirmed by testing one slot at a time:
  - Slot 0: dark accent, accent text/links and base for `MenuHilight`.
  - Slot 1: source of the taskbar indicator (`65% white + 35% slot 1`).
  - Slot 2: Start hover and volume-slider fill.
  - Slot 3: Start pressed and volume-slider thumb.
  - Slots 4–7: Start/Action Center background, taskbar front, taskbar back and unused.
- Removed the incorrect v4 assumption that slot 3 controlled the indicator and slot 0 controlled hover.
- Corrected the volume slider source: it comes from slots 2 and 3, not from `AccentColorMenu`.
- Restored the fourth byte of each palette slot to `00`.

## Earlier (v1–v4)

- Initial iterations of the Red preset. v4 used an incorrect slot map; those files were not preserved. Only the original reference preset remains at `reference/original-preset-red.reg`, credited to **AveYo**.
