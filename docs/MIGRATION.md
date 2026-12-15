# Migration — legacy package → W10-RICE

On 2026-12-15 the legacy `Tema-Red-Amoled-Win10` package was reorganized into the **W10-RICE** repository. No bytes of the `.reg` files were changed: they were only moved and renamed (or kept in place). SHA-256 hashes were compared before and after the move and are identical.

## Folder and documentation changes

| Before | After |
|---|---|
| `Desktop\Tema-Red-Amoled-Win10\` | `Desktop\W10-RICE\` |
| `LEIA-ME.md` | `README.md` + English docs in `docs/` + Portuguese technical docs in `docs/pt-BR/` |
| `verificacao\*.png` (8 full/crop files) | 4 safe crops in `docs/verification/red/`; full-screen captures excluded from the public repo |
| `verificacao\cores\*.png` (36 files) | `docs/verification/colors/*.png` (36 files) |
| `backup\Backup-Estado-Atual_*.reg` (machine-specific) | Excluded from the public repository (kept locally outside the repo) |
| — | New: `CONTRIBUTING.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `.github/`, `.editorconfig`, `tools/validate-dotfiles.ps1`, English docs |

## Public `.reg` files — names and SHA-256

| Legacy file | Current file | SHA-256 (identical before/after) |
|---|---|---|
| `Aplicar-Tema-Red-Amoled-Win10.reg` | `dotfiles/themes/red-amoled.reg` | `83f51db8440c982cd4f653d082148ceb9d9dde3ad2d86d9f444a067d47d6b16d` |
| `Cores\Tema-Red-Amoled-Win10-Roxo.reg` | `dotfiles/themes/colors/roxo.reg` | `2220d24b995bdaf3025af38c38bf8442e7de48da8687a015c925c4f3a7ad794a` |
| `Cores\Tema-Red-Amoled-Win10-Verde.reg` | `dotfiles/themes/colors/verde.reg` | `e121162e96feb3b51b0bc31cb3d62bcf1838e380ed91e762cd2578c032cffa48` |
| `Cores\Tema-Red-Amoled-Win10-Laranja.reg` | `dotfiles/themes/colors/laranja.reg` | `d4148ca409399e31a73d533179b4454f47066a85b3eb2e0a5d1eeb5d4cac25b2` |
| `Cores\Tema-Red-Amoled-Win10-Amarelo.reg` | `dotfiles/themes/colors/amarelo.reg` | `84bfbed3c4a1f429b28f4b4cf722e7894099edbdc651fd7189372d0dc9cdbbdf` |
| `Cores\Tema-Red-Amoled-Win10-Rosa.reg` | `dotfiles/themes/colors/rosa.reg` | `6134b0d83826294d8b6c039373130e546f317e771983c928fec8f2802c84d59b` |
| `Cores\Tema-Red-Amoled-Win10-Marrom.reg` | `dotfiles/themes/colors/marrom.reg` | `1779b4ec9990ae5d1a01f8c2bd38ef2152a6b1b017a7fa6b6f604c783af17d6f` |
| `Cores\Tema-Red-Amoled-Win10-Ciano.reg` | `dotfiles/themes/colors/ciano.reg` | `b994b52f2650b0dfad2af3f49dd16d465e48b53b58cc2767fbdefec680753e59` |
| `Cores\Tema-Red-Amoled-Win10-Monocromatico.reg` | `dotfiles/themes/colors/monocromatico.reg` | `a9ab542c1f0c60a2e9274599fd8273e24977cc39c2d07cf3863db59e2e1d86ad` |
| `Cores\Tema-Red-Amoled-Win10-Holografico-Intel.reg` | `dotfiles/themes/colors/holografico-intel.reg` | `17d58ce3b45979651baef03aac14f5f16f45cfec3998e86517b5fb1a7f0cc863` |
| `Restaurar-Padrao-Windows10.reg` | `dotfiles/restore/stock-windows10.reg` | `8ce466cbee939dd962985989502dc542c2169db0da17ab6897716e67f60a7992` |
| `ORIGINAL-preset-Red.reg` | `reference/original-preset-red.reg` | `7e00460ce453ab0dda5a9c8613a4225e628f0f409f50406b5aa4ed4859dc67af` |

Every dotfile `.reg` under `dotfiles/` remains **UTF-16 LE with BOM** (`FF FE`). `reference/original-preset-red.reg` keeps its original reference encoding.

## Internal comments

Comments inside the `.reg` files still mention legacy names (`backup\Backup-Estado-Atual_*.reg`, `Restaurar-Padrao-Windows10.reg`) because the file bytes were preserved exactly. Use the table above to map old names to current paths.

## Excluded machine-specific assets

- The pre-theme registry backup contained this computer's name and username, so it was removed from the published tree and preserved locally outside the repository.
- Four full-screen Red captures showed unrelated desktop/session content. The four cropped Red proof captures and all 36 cropped color-variant captures are published.

## Checking hashes

From the repository root in PowerShell:

```powershell
Get-ChildItem dotfiles, reference -Recurse -Filter *.reg |
  Sort-Object FullName |
  ForEach-Object {
    "{0}  {1}" -f (Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLower(),
                     $_.FullName.Substring((Get-Location).Path.Length + 1).Replace('\','/')
  }
```
