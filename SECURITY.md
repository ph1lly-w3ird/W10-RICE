# Security Policy

W10-RICE is a collection of Windows 10 registry dotfiles and documentation. It does not run background services, install binaries, or collect data. Because `.reg` files modify the Windows registry, apply only files from this repository that you have inspected.

## Supported versions

| Platform | Supported |
|---|---|
| Windows 10 | Yes — designed and verified on Windows 10 (build 19044) |
| Windows 11 | No — the accent palette mapping differs |

## Reporting a vulnerability

Please do **not** open a public issue for security-sensitive reports. Use GitHub's private vulnerability reporting:

- [Open a private security advisory](https://github.com/ph1lly-w3ird/W10-RICE/security/advisories/new)

Include the affected file, Windows 10 build, steps to reproduce, and the expected vs. actual result. You can expect an initial response as soon as the maintainer is available.

## Scope and safe use

- Always back up your registry or create a System Restore point before applying a theme.
- Merge `.reg` files with administrator elevation when you want the `HKU\.DEFAULT` and `HKLM` sections to apply; a non-elevated `reg import` may stop partway through.
- `dotfiles/restore/stock-windows10.reg` restores the stock Windows 10 values for the keys changed by these themes. It is not a full-system backup.
- This repository never ships machine-specific registry backups, credentials, or tokens. If you find any sensitive data committed by mistake, report it privately using the advisory link above.
- W10-RICE is not affiliated with or endorsed by Microsoft.
