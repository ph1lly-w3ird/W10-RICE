# Referência técnica

Detalhes do que cada `.reg` altera no Windows 10, como a `AccentPalette` funciona e quais valores exatos cada tema usa.

> Medições feitas em **Windows 10 IoT Enterprise LTSC 2021 (21H2, build 19044.7725)**. O comportamento pode variar em outras versões do Windows 10; não é válido para Windows 11.

## Chaves alteradas

Os arquivos de tema (`dotfiles/themes/*.reg`) têm a mesma estrutura:

| Chave | Valor | Observação |
|---|---|---|
| `HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Accent` | `AccentColorMenu = dword:ff000000` | Cor dos menus/flyouts (ARGB preto) |
| | `StartColorMenu = dword:ff000000` | Base de modais UWP (ARGB preto) |
| | `AccentPalette = hex:...` | 8 slots × `R,G,B,00` — ver tabela abaixo |
| `HKCU\Control Panel\Colors` | `HotTrackingColor = "R G B"` | 80,8% do accent (arredondado) |
| | `Hilight = "R G B"` | Accent cheio |
| | `MenuHilight = "R G B"` | Igual ao slot 0 (74,5% do accent) |
| `HKCU\SOFTWARE\Microsoft\Windows\DWM` | `AccentColor = dword:ff000000` | Barras de título ativas pretas |
| | `AccentColorInactive = dword:ff000000` | Barras de título inativas pretas |
| | `ColorPrevalence = dword:00000001` | Obrigatório para a paleta controlar a taskbar |
| | `ColorizationColor = dword:c4000000` | Cor de colorização (alpha `c4`, preto) |
| | `ColorizationAfterglow = dword:c4000000` | Cor do afterglow (alpha `c4`, preto) |
| `HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize` | `ColorPrevalence = dword:00000001` | Mantém a cor de destaque visível |
| | `AppsUseLightTheme = dword:00000000` | Apps em modo escuro |
| | `SystemUsesLightTheme = dword:00000000` | Shell em modo escuro |
| | `EnabledBlurBehind = dword:00000000` | Sem blur |
| | `EnableTransparency = dword:00000000` | Sem transparência (AMOLED) |
| `HKU\.DEFAULT\...` | espelho de `Accent`, `Colors`, `DWM` e `Personalize` | Tela de logon / conta padrão |
| `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon` | `Background = "0 0 0"` | Fundo da tela de logon |
| `HKLM\Software\Policies\Microsoft\Windows\Personalization` | `PersonalColors_Background = "#000000"` | Fundo da tela segura (Ctrl+Alt+Del) |
| | `PersonalColors_Accent = "-"` | Remove accent personalizado da tela segura |

**Observações sobre privilégio:** as seções `HKCU` aplicam sem administrador. As seções `HKU\.DEFAULT` e `HKLM` exigem elevação — mesclar pelo Explorer com UAC aceito garante a gravação completa. Sem elevação, o `reg import` pode abortar nas chaves protegidas e deixar o tema parcial.

**Formato dos valores:**

- `dword`: valor de 32 bits em notação ARGB (`AARRGGBB`) para cores do shell; ex.: `ff000000` = preto opaco, `c4000000` = preto com alpha `0xC4`.
- `AccentPalette`: binário de 32 bytes, 8 slots de 4 bytes no formato `R,G,B,00` (o quarto byte é sempre `00`, como no padrão do Windows).
- `Control Panel\Colors`: strings `"R G B"` em decimal, separadas por espaço.

## Mapa real da `AccentPalette`

| Slot | Bytes | Função no Windows 10 |
|---|---|---|
| 0 | `R,G,B,00` | Accent escuro — textos/links de destaque; base de `MenuHilight` |
| 1 | `R,G,B,00` | Accent principal — **origem do indicador** da taskbar: `65% branco + 35% slot 1` |
| 2 | `R,G,B,00` | **Hover do orb do Iniciar** + **preenchimento do slider de volume** |
| 3 | `R,G,B,00` | **Orb do Iniciar pressionado** + **botão (thumb) do slider de volume** |
| 4 | `R,G,B,00` | Fundo do Iniciar / Central de Ações |
| 5 | `R,G,B,00` | Taskbar (frente) |
| 6 | `R,G,B,00` | Taskbar (fundo) |
| 7 | `R,G,B,00` | Não utilizado |

### Compromisso do indicador branco

O Windows 10 não tem um valor separado para o indicador de app ativo: ele sempre deriva do slot 1. Para o indicador ficar em `255,255,255`, o slot 1 precisa ser branco em **todas** as variações — o que deixa brancos alguns acentos secundários (selo "Novo" do Iniciar, ícones de Configurações etc.). Hover, pressionado e slider vêm dos slots 2 e 3 e não são afetados.

### Regra de geração das variações

Para um accent `(R,G,B)`:

```text
slot 0 = round(0.745 × (R,G,B))   # accent escuro (75%)
slot 1 = 255,255,255              # branco (indicador branco)
slot 2 = (R,G,B)                  # accent cheio
slot 3 = (R,G,B)                  # accent cheio
slot 4..7 = 0,0,0                 # preto
```

`Control Panel\Colors`:

```text
Hilight          = accent cheio                  ("R G B")
HotTrackingColor = round(0.808 × accent)         ("R G B")
MenuHilight      = slot 0                        ("R G B")
```

O fator `0.745` foi escolhido por reproduzir o slot 0 do Red (`190,0,0`) e o `0.808` por reproduzir o `HotTrackingColor` do Red (`206,0,0`).

## Valores por tema

Slots 4–7 são sempre `0,0,0` em todos os temas.

### Red Amoled (tema principal)

| Slot | RGB | Hex |
|---|---|---|
| 0 | `190,0,0` | `#BE0000` |
| 1 | `255,255,255` | `#FFFFFF` |
| 2 | `255,0,0` | `#FF0000` |
| 3 | `255,0,0` | `#FF0000` |

`Hilight = "255 0 0"` · `HotTrackingColor = "206 0 0"` · `MenuHilight = "190 0 0"`

### Variações

| Tema | Slot 0 | Slot 1 | Slot 2 (hover/fill) | Slot 3 (press/thumb) | `Hilight` | `HotTrackingColor` | `MenuHilight` |
|---|---|---|---|---|---|---|---|
| Roxo | `125,63,184` | `255,255,255` | `168,85,247` | `168,85,247` | `168 85 247` | `136 69 200` | `125 63 184` |
| Verde | `0,171,88` | `255,255,255` | `0,230,118` | `0,230,118` | `0 230 118` | `0 186 95` | `0 171 88` |
| Laranja | `190,91,0` | `255,255,255` | `255,122,0` | `255,122,0` | `255 122 0` | `206 99 0` | `190 91 0` |
| Amarelo | `190,159,7` | `255,255,255` | `255,214,10` | `255,214,10` | `255 214 10` | `206 173 8` | `190 159 7` |
| Rosa | `190,59,121` | `255,255,255` | `255,79,163` | `255,79,163` | `255 79 163` | `206 64 132` | `190 59 121` |
| Marrom | `137,86,38` | `255,255,255` | `184,115,51` | `184,115,51` | `184 115 51` | `149 93 41` | `137 86 38` |
| Ciano | `0,171,190` | `255,255,255` | `0,229,255` | `0,229,255` | `0 229 255` | `0 185 206` | `0 171 190` |
| Monocromático | `190,190,190` | `255,255,255` | `255,255,255` | `255,255,255` | `255 255 255` | `206 206 206` | `190 190 190` |
| Holográfico Intel | `0,137,190` | `255,255,255` | `0,184,255` | `110,86,255` | `0 184 255` | `0 149 206` | `0 137 190` |

## Restauração

`dotfiles/restore/stock-windows10.reg` volta as mesmas chaves para o padrão do Windows 10:

- `Explorer\Accent`: `AccentColorMenu = ffd77800`, `StartColorMenu = ff9e5a00`, `AccentPalette = a6d8ff00 76b9ed00 429ce300 0078d700 005a9e00 00427500 00264200 f7630c00`
- `Control Panel\Colors`: `HotTrackingColor = "0 102 204"`, `Hilight = "0 120 215"`, `MenuHilight = "0 120 215"`
- `DWM`: `AccentColor = ffd77800`, `ColorizationColor = c40078d7`, `ColorizationAfterglow = c40078d7`, `EnableWindowColorization = 0` (`HKCU`) / `00000044` (`.DEFAULT`), remove `AccentColorInactive`
- `Themes\Personalize`: `ColorPrevalence = 0`, `AppsUseLightTheme = 1`, `SystemUsesLightTheme = 1`, `EnabledBlurBehind = 0`, `EnableTransparency = 1`
- `Winlogon\Background = "0 0 0"`; políticas `PersonalColors_Background` e `PersonalColors_Accent` removidas

O repositório público não inclui backups específicos da máquina. Para voltar aos valores de fábrica do Windows 10, use `dotfiles/restore/stock-windows10.reg`; para segurança, crie um ponto de restauração ou exporte suas próprias chaves antes de aplicar qualquer tema (veja [`SECURITY.md`](../../SECURITY.md)).
