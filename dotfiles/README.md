# Dotfiles

Registry dotfiles for **W10-RICE**: complete, independent `.reg` files that configure the look of Windows 10.

## Layout

```text
dotfiles/
├─ themes/
│  ├─ red-amoled.reg              # main theme (v5, approved base)
│  └─ colors/                     # 9 complete color variants
│     ├─ roxo.reg
│     ├─ verde.reg
│     ├─ laranja.reg
│     ├─ amarelo.reg
│     ├─ rosa.reg
│     ├─ marrom.reg
│     ├─ ciano.reg
│     ├─ monocromatico.reg
│     └─ holografico-intel.reg
└─ restore/
   └─ stock-windows10.reg         # restores Windows 10 stock values
```

## Conventions

- **Names:** lowercase `kebab-case`, no accents or spaces.
- **Encoding:** every `.reg` in this folder is **UTF-16 LE with BOM** (`FF FE`), the native Windows Registry Editor format. `.gitattributes` marks `*.reg` as `-text` so line endings and encoding stay intact.
- **Comments:** written in Brazilian Portuguese inside each file. The files are preserved byte-for-byte from the approved and tested versions.
- **Complete files:** each theme writes the entire palette and related keys. It is not a patch or an add-on for another theme — the last merged file wins.
- **One accent per variant:** besides the red base, each color variant uses a single accent color. **Holográfico Intel** is the documented exception: it intentionally pairs circuit cyan-blue on hover/fill with violet on press/thumb to reproduce an iridescent sticker effect.

> The internal comments of the `.reg` files still mention the legacy package names (`backup\...`, `Restaurar-Padrao-Windows10.reg`) because their bytes were never changed. See the old → new path map in [`../docs/MIGRATION.md`](../docs/MIGRATION.md).

## Apply a theme

1. Pick **one** file:
   - main theme: `themes/red-amoled.reg`
   - color variant: `themes/colors/<color>.reg`
2. Right-click → **Merge**.
3. Confirm the Registry Editor prompt and accept the **UAC** elevation.
4. Sign out and sign back in (or restart Explorer) for the full effect.

From an **elevated** PowerShell or Command Prompt, you can also run:

```powershell
reg import .\dotfiles\themes\red-amoled.reg
```

> **Apply one theme at a time.** Each file is complete; the last one merged is active.
>
> **Use elevation.** `HKCU` sections apply without administrator rights, but the `HKU\.DEFAULT` (sign-in screen) and `HKLM` (secure screen) sections require elevation. A non-elevated `reg import` can stop partway and leave a partially applied theme.

## Restore

- **Stock Windows 10 values:** `restore/stock-windows10.reg` — merge with elevation, then sign out/in.

This public repository does **not** ship machine-specific backups. Create a System Restore point or export your own registry keys before applying any theme. See [Security Policy](../SECURITY.md) for safe-use guidance.

## Notes

- **Windows 10 only.** The `AccentPalette` mapping documented here was measured on Windows 10 (build 19044) and does not apply to Windows 11.
- **White active-app indicator:** slot 1 of the palette is white in every theme so the taskbar indicator stays pure white. This also makes a few secondary accents white (for example, the "New" badge in Start). Hover, pressed and volume-slider colors come from slots 2 and 3 and are not affected. Details: [`../docs/TECHNICAL-REFERENCE.md`](../docs/TECHNICAL-REFERENCE.md).
- **Verification:** measured results and proof captures are in [`../docs/VERIFICATION.md`](../docs/VERIFICATION.md).
