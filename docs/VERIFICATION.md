# Live Verification

Everything documented here was measured on the real machine — no guesswork. Each theme was applied, Explorer was restarted, the screen was captured and pixels were read.

## Environment

- **System:** Windows 10 IoT Enterprise LTSC 2021 — 21H2, build 19044.7725
- **Resolution:** 1920×1080 (per-monitor DPI awareness via `SetProcessDpiAwareness(2)`)
- **Capture:** `System.Drawing.Graphics.CopyFromScreen` (1920×1080 bitmap)
- **Harness:** [`../tools/verify-themes.ps1`](../tools/verify-themes.ps1)

## Method

For each theme:

1. Apply the `HKCU` sections of the variant `.reg` (the harness extracts only `HKEY_CURRENT_USER` and imports via `reg import`).
2. Restart Explorer and wait for the taskbar to settle.
3. Move the cursor away from the taskbar and capture the **idle** state.
4. Move the cursor to the Start button and wait about 1 s to capture **hover**.
5. Press the mouse button and capture while held (**pressed**).
6. Open the volume flyout from the tray icon and capture the **slider**.
7. Sample pixels and compare with expected values.

### Sampling points

| Element | How it was read |
|---|---|
| Taskbar | fixed pixel at `(1200, 1060)` |
| Active-app indicator | brightest pixel in band `x=58..140`, `y=1074..1079` |
| Start orb (hover / press) | brightest pixel in logo region `x=14..31`, `y=1050..1066` |
| Start tile (hover / press) | background at `(7, 1046)` — expected `25,25,25` on hover and `13,13,13` on press |
| Slider fill | `(1650, 1007)` |
| Slider thumb | column with the most pixels matching the expected press color in `x=1540..1870`, `y=996..1024` |
| Flyout background | `(1750, 975)` |

### Acceptance criteria

- Taskbar = `0,0,0`
- Indicator = `255,255,255`
- Hover and slider fill = theme's rule color
- Pressed and slider thumb = theme's rule color
- Flyout background = `0,0,0`
- Start tiles preserved (`25,25,25` / `13,13,13`)

Any mismatch in any criterion would fail the theme.

## Measured results

### Main theme — Red Amoled v5

| Measurement | Read value | Expected | Status |
|---|---|---|---|
| Taskbar | `0,0,0` | `0,0,0` | OK |
| Active-app indicator | `255,255,255` | `255,255,255` | OK |
| Start orb — hover | `255,0,0` | `255,0,0` | OK |
| Start orb — pressed | `255,0,0` | `255,0,0` | OK |
| Slider — fill | `255,0,0` | `255,0,0` | OK |
| Slider — thumb | `255,0,0` | `255,0,0` | OK |
| Flyout background | `0,0,0` | `0,0,0` | OK |
| Tile hover / press | `25,25,25` / `13,13,13` | `25,25,25` / `13,13,13` | OK |
| Title bars | black | black | OK |

### Color variants

| Theme | Taskbar | Indicator | Hover | Press | Fill | Thumb | Flyout bg | Tiles (hover/press) | Status |
|---|---|---|---|---|---|---|---|---|---|
| Roxo | `0,0,0` | `255,255,255` | `168,85,247` | `168,85,247` | `168,85,247` | `168,85,247` | `0,0,0` | `25,25,25` / `13,13,13` | **OK** |
| Verde | `0,0,0` | `255,255,255` | `0,230,118` | `0,230,118` | `0,230,118` | `0,230,118` | `0,0,0` | `25,25,25` / `13,13,13` | **OK** |
| Laranja | `0,0,0` | `255,255,255` | `255,122,0` | `255,122,0` | `255,122,0` | `255,122,0` | `0,0,0` | `25,25,25` / `13,13,13` | **OK** |
| Amarelo | `0,0,0` | `255,255,255` | `255,214,10` | `255,214,10` | `255,214,10` | `255,214,10` | `0,0,0` | `25,25,25` / `13,13,13` | **OK** |
| Rosa | `0,0,0` | `255,255,255` | `255,79,163` | `255,79,163` | `255,79,163` | `255,79,163` | `0,0,0` | `25,25,25` / `13,13,13` | **OK** |
| Marrom | `0,0,0` | `255,255,255` | `184,115,51` | `184,115,51` | `184,115,51` | `184,115,51` | `0,0,0` | `25,25,25` / `13,13,13` | **OK** |
| Ciano | `0,0,0` | `255,255,255` | `0,229,255` | `0,229,255` | `0,229,255` | `0,229,255` | `0,0,0` | `25,25,25` / `13,13,13` | **OK** |
| Monocromático | `0,0,0` | `255,255,255` | `255,255,255` | `255,255,255` | `255,255,255` | `255,255,255` | `0,0,0` | `25,25,25` / `13,13,13` | **OK** |
| Holográfico Intel | `0,0,0` | `255,255,255` | `0,184,255` | `110,86,255` | `0,184,255` | `110,86,255` | `0,0,0` | `25,25,25` / `13,13,13` | **OK** |

**Final result: 10/10 themes passed.**

After the test run, Red Amoled v5 was reapplied and checked in the registry:

```text
AccentPalette = BE000000FFFFFF00FF000000FF00000000000000000000000000000000000000
```

## Published proof captures

Only cropped captures that show the theme elements are published. Full-screen captures used during testing showed unrelated desktop content and were kept local.

### Red Amoled — `verification/red/`

| File | Contents |
|---|---|
| `1a-zoom-taskbar.png` | Zoom of the taskbar (left corner): pure black bar, white active-app indicator |
| `2a-zoom-iniciar-hover.png` | Zoom of the Start orb on hover |
| `3a-zoom-iniciar-pressionado.png` | Zoom of the Start orb while pressed |
| `4a-zoom-slider.png` | Zoom of the volume slider |

### Color variants — `verification/colors/`

For each variant `<Name>` (`Roxo`, `Verde`, `Laranja`, `Amarelo`, `Rosa`, `Marrom`, `Ciano`, `Monocromatico`, `Holografico-Intel`):

| File | Contents |
|---|---|
| `<Name>-1-taskbar.png` | Taskbar + indicator (idle) |
| `<Name>-2-hover.png` | Start orb on hover |
| `<Name>-3-press.png` | Start orb pressed |
| `<Name>-4-slider.png` | Volume flyout + slider |

Total published: **4 Red crops + 36 color-variant crops = 40 PNGs**.

## Reproducing the live test

[`../tools/verify-themes.ps1`](../tools/verify-themes.ps1) reproduces the live test on another Windows 10 machine:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\verify-themes.ps1 Roxo Verde
```

- Accepts one or more slugs: `Roxo`, `Verde`, `Laranja`, `Amarelo`, `Rosa`, `Marrom`, `Ciano`, `Monocromatico`, `Holografico-Intel`.
- **Warning:** the script really applies themes (`HKCU` sections) and restarts Explorer; it overwrites captures in `docs/verification/colors/`.
- Coordinates are fixed for **1920×1080**. On another resolution or with a reorganized tray, adjust the sampling points.
- At the end, reapply the theme you want (for example, `dotfiles/themes/red-amoled.reg`) to leave the machine in your preferred state.
- It does not require administrator rights because it applies `HKCU` only; sign-in/system sections are not tested by this harness.

## Static validation in CI

[`../tools/validate-dotfiles.ps1`](../tools/validate-dotfiles.ps1) runs on every push and pull request via [`.github/workflows/validate.yml`](../.github/workflows/validate.yml). It checks encodings, registry structure, expected palettes/keys, restore values, the protected Red v5 base hash, documentation links and repository hygiene without modifying the registry.
