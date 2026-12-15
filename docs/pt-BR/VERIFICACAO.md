# Verificação ao vivo

Tudo aqui foi medido na máquina real — sem dedução. Cada tema foi aplicado, o Explorer foi reiniciado, a tela foi capturada e o pixel foi lido.

## Ambiente

- **Sistema:** Windows 10 IoT Enterprise LTSC 2021 — 21H2, build 19044.7725
- **Resolução:** 1920×1080 (DPI awareness por monitor via `SetProcessDpiAwareness(2)`)
- **Captura:** `System.Drawing.Graphics.CopyFromScreen` (bitmap 1920×1080)
- **Harness:** [`../tools/verify-themes.ps1`](../../tools/verify-themes.ps1)

## Método

Para cada tema:

1. Aplicar as seções `HKCU` do `.reg` da variação (o harness extrai apenas `HKEY_CURRENT_USER` e importa via `reg import`).
2. Reiniciar o Explorer e aguardar a estabilização da barra de tarefas.
3. Posicionar o cursor longe da barra e capturar o estado **idle**.
4. Mover o cursor para o botão Iniciar e aguardar ~1 s para capturar o **hover**.
5. Pressionar o botão do mouse e capturar o **pressionado** enquanto ele está pressionado.
6. Abrir o flyout de volume pelo ícone na bandeja e capturar o **slider**.
7. Amostrar os pixels e comparar com o esperado.

### Pontos de amostragem

| O que | Como foi lido |
|---|---|
| Taskbar | pixel fixo em `(1200, 1060)` |
| Indicador de app ativo | pixel mais brilhante da faixa `x=58..140`, `y=1074..1079` |
| Orb do Iniciar (hover / press) | pixel mais brilhante da região do logo `x=14..31`, `y=1050..1066` |
| Tile do Iniciar (hover / press) | fundo em `(7, 1046)` — esperado `25,25,25` no hover e `13,13,13` no press |
| Preenchimento do slider | `(1650, 1007)` |
| Thumb do slider | coluna com mais pixels na cor de press esperada, na região `x=1540..1870`, `y=996..1024` |
| Fundo do flyout | `(1750, 975)` |

### Critérios de aprovação

- Taskbar = `0,0,0`
- Indicador = `255,255,255`
- Hover e preenchimento do slider = cor da regra do tema
- Pressionado e thumb do slider = cor da regra do tema
- Fundo do flyout = `0,0,0`
- Tiles do Iniciar preservados (`25,25,25` / `13,13,13`)

Qualquer divergência em qualquer critério reprovaria o tema.

## Resultados medidos

### Tema principal — Red Amoled v5

| Medição | Valor lido | Esperado | Status |
|---|---|---|---|
| Taskbar | `0,0,0` | `0,0,0` | OK |
| Indicador de app ativo | `255,255,255` | `255,255,255` | OK |
| Orb do Iniciar — hover | `255,0,0` | `255,0,0` | OK |
| Orb do Iniciar — pressionado | `255,0,0` | `255,0,0` | OK |
| Slider — preenchimento | `255,0,0` | `255,0,0` | OK |
| Slider — thumb | `255,0,0` | `255,0,0` | OK |
| Fundo do flyout | `0,0,0` | `0,0,0` | OK |
| Tile hover / press | `25,25,25` / `13,13,13` | `25,25,25` / `13,13,13` | OK |
| Barras de título | pretas | pretas | OK |

### Variações de cor

| Tema | Taskbar | Indicador | Hover | Press | Fill | Thumb | Fundo flyout | Tiles (hover/press) | Status |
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

**Resultado final: 10/10 aprovados.**

Depois da bateria de testes, o Red Amoled v5 foi reaplicado e conferido no registro:

```text
AccentPalette = BE000000FFFFFF00FF000000FF00000000000000000000000000000000000000
```

## Provas em PNG

As provas publicadas estão em [`docs/verification/`](../verification/): apenas capturas recortadas dos elementos do tema. Capturas de tela inteira usadas durante os testes mostravam conteúdo não relacionado da área de trabalho e foram mantidas fora do repositório público.

### Red Amoled — `verification/red/`

| Arquivo | Conteúdo |
|---|---|
| `1a-zoom-taskbar.png` | Zoom da taskbar (canto esquerdo): barra preta e indicador branco |
| `2a-zoom-iniciar-hover.png` | Zoom do orb do Iniciar em hover |
| `3a-zoom-iniciar-pressionado.png` | Zoom do orb do Iniciar pressionado |
| `4a-zoom-slider.png` | Zoom do slider de volume |

### Variações — `verification/colors/`

Para cada variação `<Nome>` (Roxo, Verde, Laranja, Amarelo, Rosa, Marrom, Ciano, Monocromatico, Holografico-Intel):

| Arquivo | Conteúdo |
|---|---|
| `<Nome>-1-taskbar.png` | Taskbar + indicador (idle) |
| `<Nome>-2-hover.png` | Orb do Iniciar em hover |
| `<Nome>-3-press.png` | Orb do Iniciar pressionado |
| `<Nome>-4-slider.png` | Flyout de volume + slider |

Total publicado: **4 capturas recortadas do Red + 36 das variações = 40 PNGs**.

## Reproduzindo o teste

O harness [`../tools/verify-themes.ps1`](../../tools/verify-themes.ps1) reproduz o teste em outra máquina Windows 10:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\verify-themes.ps1 Roxo Verde
```

- Aceita um ou mais slugs: `Roxo`, `Verde`, `Laranja`, `Amarelo`, `Rosa`, `Marrom`, `Ciano`, `Monocromatico`, `Holografico-Intel`.
- **Atenção:** o script aplica os temas de verdade (seções `HKCU`) e reinicia o Explorer; ele sobrescreve as capturas em `docs/verification/colors/`.
- As coordenadas são fixas para **1920×1080**. Em outra resolução ou com a bandeja reorganizada, ajuste os pontos de amostragem.
- Ao final, reaplique o tema desejado (por exemplo, `dotfiles/themes/red-amoled.reg`) para deixar a máquina no estado escolhido.
- Não requer administrador porque aplica apenas `HKCU`; as seções de logon/sistema não são testadas por esse harness.
