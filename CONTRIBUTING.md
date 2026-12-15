# Contributing to W10-RICE

Thank you for considering a contribution! W10-RICE is a small, focused project: Windows 10 registry dotfiles for the Red Amoled theme and its color variants. Contributions that keep it clean, accurate, and safe are welcome.

By participating, you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Before you start

- **Scope:** Windows 10 only. Do not target Windows 11 or add unrelated tweaks.
- **Preserve the base:** `dotfiles/themes/red-amoled.reg` is the approved v5 theme. Do not change its registry values.
- **No new functionality in existing theme files:** color variants are generated from the same template, not by mixing colors.
- **No personal data:** never commit machine-specific backups, computer names, usernames, credentials, tokens, or full-screen captures that show unrelated desktop content.
- **Dotfiles are UTF-16 LE with BOM:** `.reg` files in `dotfiles/` must keep their encoding, byte layout, and existing Portuguese comments. `.gitattributes` marks them `-text`; do not convert them to UTF-8 or LF.

## Reporting bugs and proposing changes

1. Search [existing issues](https://github.com/ph1lly-w3ird/W10-RICE/issues) before opening a new one.
2. Use the issue templates (bug report or feature request).
3. For a change, open a pull request from a topic branch. Keep each PR focused on one topic.

## Adding or updating a color variant

1. Edit or add the `.reg` file in `dotfiles/themes/colors/` using the existing structure:
   - slot 0: 74.5% of the accent color (rounded)
   - slot 1: `255,255,255` (keeps the active-app indicator white)
   - slot 2 and slot 3: the accent color
   - slots 4–7: `0,0,0`
   - `Control Panel\Colors`: `Hilight` = full accent, `HotTrackingColor` = 80.8% rounded, `MenuHilight` = slot 0
2. Update [docs/COLORS.md](docs/COLORS.md), [docs/TECHNICAL-REFERENCE.md](docs/TECHNICAL-REFERENCE.md), and [CHANGELOG.md](CHANGELOG.md).
3. Test the theme on Windows 10 if you can. Pixel verification is manual; see [docs/VERIFICATION.md](docs/VERIFICATION.md) for the method.

## Making changes

```bash
git checkout -b feat/short-description
# edit files
pwsh ./tools/validate-dotfiles.ps1
git add .
git commit -m "feat: short description"
git push -u origin feat/short-description
```

Use [Conventional Commits](https://www.conventionalcommits.org/): `feat:`, `fix:`, `docs:`, `ci:`, `chore:`, `refactor:` (for tooling only).

## Local validation

Run the same validator used by CI before opening a pull request:

```powershell
pwsh -NoProfile -File .\tools\validate-dotfiles.ps1
```

The validator checks:

- Required documentation and community files exist.
- Every dotfile `.reg` is UTF-16 LE with BOM, structurally valid, and has the expected palette/key values.
- The stock restore palette matches Windows 10 defaults.
- Relative Markdown links point to existing files.
- No machine-specific backup `.reg` files are present in `dotfiles/`.

## Pull request checklist

- [ ] The change is limited to the stated scope (Windows 10 only).
- [ ] `red-amoled.reg` registry values are unchanged (unless explicitly approved by the maintainer).
- [ ] `.reg` files remain UTF-16 LE with BOM and were not reformatted.
- [ ] Documentation and `CHANGELOG.md` are updated when behavior or file names change.
- [ ] `pwsh ./tools/validate-dotfiles.ps1` passes.
- [ ] No private backups, credentials, or personal data are included.

## Credits

Project author and maintainer: **philly.weird**. The reference preset is credited to **AveYo** in `reference/original-preset-red.reg`.
