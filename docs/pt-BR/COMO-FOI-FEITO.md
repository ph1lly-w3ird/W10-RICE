# Como o W10-RICE foi feito

Este documento explica, em ordem, como o tema **Red Amoled** e as **variações de cor** foram pesquisados, construídos, testados e organizados. A ideia-guia foi uma só: **nada de suposição — tudo medido na máquina real**.

- **Autor e idealizador:** philly.weird
- **Ambiente de teste:** Windows 10 IoT Enterprise LTSC 2021 (21H2, build 19044.7725), tela 1920×1080, sessão interativa com DPI awareness por monitor
- **Ponto de partida:** [`reference/original-preset-red.reg`](../../reference/original-preset-red.reg)

## 1. Ponto de partida e problema

O ponto de partida era um preset vermelho para Windows 10. As versões iniciais (até a v4) tinham um mapa de cores errado: diziam que o slot 3 da `AccentPalette` controlava o indicador da taskbar e que o slot 0 controlava o hover do Iniciar. O resultado não batia com o esperado.

Em vez de continuar tentando por tentativa e erro, o caminho foi **isolar cada slot da `AccentPalette`** e observar o efeito real de cada um na interface.

## 2. Engenharia reversa da `AccentPalette` (v5)

A `AccentPalette` é um valor `REG_BINARY` de 32 bytes: **8 slots de 4 bytes** no formato `R,G,B,00`. O mapeamento foi descoberto alterando os slots de forma controlada, reiniciando o Explorer, capturando a tela e lendo o pixel com `GetPixel`.

Mapa real confirmado no Windows 10:

| Slot | Efeito observado |
|---|---|
| 0 | Accent escuro — textos e links de destaque (no Red: `190,0,0`; também é a base de `MenuHilight`) |
| 1 | Accent principal — origem do indicador da taskbar; o indicador é **65% branco + 35% deste slot** |
| 2 | Hover do orb do Iniciar + preenchimento do slider de volume |
| 3 | Orb do Iniciar pressionado + botão (thumb) do slider de volume |
| 4 | Fundo do Iniciar / Central de Ações |
| 5 | Taskbar (frente) |
| 6 | Taskbar (fundo) |
| 7 | Não utilizado |

Com isso, o Red Amoled v5 ficou definido assim:

| Slot | Valor RGB | Resultado |
|---|---|---|
| 0 | `190,0,0` | `BE 00 00` — accent escuro |
| 1 | `255,255,255` | Indicador branco puro |
| 2 | `255,0,0` | Hover/fill vermelhos |
| 3 | `255,0,0` | Press/thumb vermelhos |
| 4–7 | `0,0,0` | Fundo do Iniciar, taskbar e flyouts pretos |

### O indicador branco

O indicador de app ativo não tem valor próprio no Windows 10: ele é calculado a partir do slot 1. Para o indicador ficar **branco puro**, o slot 1 tem de ser branco. Isso deixa alguns acentos secundários brancos (o selo **"Novo"** do menu Iniciar, por exemplo). É um compromisso inevitável do Windows 10 e está documentado no [`README.md`](../../README.md) e no próprio cabeçalho do `.reg`.

O vermelho do hover, do pressionado e do slider **não** depende do slot 1 — vem dos slots 2 e 3. Por isso o tema continua vermelho mesmo com o slot 1 branco.

### Demais chaves ajustadas

Além da paleta, o tema ajusta:

- `Control Panel\Colors` — `Hilight`, `HotTrackingColor` e `MenuHilight` (formato `"R G B"`).
- `SOFTWARE\Microsoft\Windows\DWM` — `AccentColor` e `AccentColorInactive` pretos, `ColorPrevalence = 1`, `ColorizationColor` e `ColorizationAfterglow` = `c4000000` (barras de título pretas).
- `Themes\Personalize` — `ColorPrevalence = 1`, modo escuro (`AppsUseLightTheme = 0`, `SystemUsesLightTheme = 0`), transparência desligada (`EnableTransparency = 0`, `EnabledBlurBehind = 0`).
- `HKU\.DEFAULT` — espelho das configurações para a tela de logon/conta padrão.
- `HKLM` — fundo da tela de logon (`Winlogon\Background = "0 0 0"`) e política de personalização (`PersonalColors_Background = "#000000"`, `PersonalColors_Accent = "-"`).

O `ColorPrevalence = 1` é obrigatório para a `AccentPalette` controlar a taskbar no Windows 10.

## 3. Red Amoled v5 — aprovação ao vivo

O Red v5 foi aplicado, o Explorer foi reiniciado e a tela foi capturada. Leitura de pixel:

| Elemento | Medido |
|---|---|
| Taskbar | `0,0,0` |
| Indicador de app ativo | `255,255,255` |
| Orb do Iniciar (hover) | `255,0,0` |
| Orb do Iniciar (pressionado) | `255,0,0` |
| Slider de volume (preenchimento) | `255,0,0` |
| Slider de volume (thumb) | `255,0,0` |
| Fundo do flyout de volume | `0,0,0` |
| Barras de título | pretas |

Com o v5 aprovado, ele passou a ser a base intocada das variações.

## 4. Criação das variações de cor

A regra foi manter **exatamente a mesma estrutura** do Red v5 e mudar apenas o que define a cor de destaque, garantindo que cada variação usasse **uma única cor**, sem misturar temas.

Para cada cor de destaque `(R,G,B)`:

| Slot | Regra |
|---|---|
| 0 | 74,5% do accent (arredondado) — mesmo fator que produz `190,0,0` no Red |
| 1 | `255,255,255` — indicador branco em todas as variações |
| 2 | accent cheio — hover do Iniciar e preenchimento do slider |
| 3 | accent cheio — pressionado e thumb do slider |
| 4–7 | `0,0,0` — pretos |

Cores clássicas (`Control Panel\Colors`):

- `Hilight` = accent cheio (`"R G B"`)
- `HotTrackingColor` = 80,8% do accent
- `MenuHilight` = mesmo valor do slot 0

### Cores escolhidas

Roxo `168,85,247` · Verde `0,230,118` · Laranja `255,122,0` · Amarelo `255,214,10` · Rosa `255,79,163` · Marrom `184,115,51` · Ciano `0,229,255` · Monocromático `255,255,255`

### Exceção proposital: Holográfico Intel

O Holográfico Intel foi inspirado nos adesivos da Intel e no azul de circuito. Como o Windows 10 só aceita uma cor por estado, o efeito íris foi criado em **duas paradas**:

- Slot 2 = ciano-azul `0,184,255` (`#00B8FF`) → hover do Iniciar e preenchimento do slider.
- Slot 3 = violeta `110,86,255` (`#6E56FF`) → pressionado e thumb do slider.
- Slot 0 = azul de circuito escuro `0,137,190` (`#0089BE`).

Ao interagir (hover → pressionar, ou arrastar o slider), a cor muda de ciano para violeta, reproduzindo o degradê do adesivo. É o único tema propositalmente multi-tom.

Cada variação foi gravada como **arquivo `.reg` completo e independente** (UTF-16 LE com BOM, comentários em PT-BR), com as mesmas seções `HKCU`, `HKU\.DEFAULT` e `HKLM` do Red v5.

## 5. Teste ao vivo das variações

Todas as 9 variações foram aplicadas uma a uma com um harness PowerShell ([`tools/verify-themes.ps1`](../../tools/verify-themes.ps1)):

1. **Aplicar:** extrair apenas as seções `HKCU` do `.reg` da variação para um arquivo temporário e importá-lo com `reg import`; depois reiniciar o Explorer (`Stop-Process -Name explorer -Force`) e aguardar a sessão estabilizar.
2. **Capturar:** com a tela 1920×1080 e DPI awareness, capturar via `Graphics.CopyFromScreen`.
3. **Interagir:** mover o cursor para o botão Iniciar (hover), pressionar o botão do mouse (pressionado), abrir o flyout de volume pela bandeja e arrastar/ler o slider.
4. **Ler os pixels:** amostrar pontos fixos — taskbar, faixa do indicador, orb do Iniciar (pixel mais brilhante da região), tile de hover/press, preenchimento do slider, thumb e fundo do flyout.
5. **Comparar:** exigir igualdade exata com os valores esperados de cada tema.

### Por que o harness extrai só o `HKCU`

A sessão de teste não tinha privilégio de administrador. Ao importar o `.reg` completo, o `reg import` grava as seções `HKCU` iniciais e **aborta** ao chegar nas chaves protegidas (`HKU\.DEFAULT` e `HKLM`), podendo deixar as seções `HKCU` posteriores sem aplicar. Por isso o harness monta um `.reg` temporário só com as seções `HKEY_CURRENT_USER`, garantindo que paleta, cores clássicas, DWM e personalização sejam aplicados por inteiro.

> Durante o desenvolvimento, um primeiro extrator descartava os cabeçalhos das seções não-`HKCU` mas deixava passar as linhas de valor delas para a seção anterior — o que corrompia a importação (a paleta voltava para a padrão azul). O extrator foi corrigido para descartar a seção inteira, incluindo valores e continuações, até o próximo cabeçalho. Só depois disso os testes passaram.

### Critérios de aprovação

Para cada tema, todos estes pontos tinham de bater exatamente:

- Taskbar = `0,0,0`
- Indicador de app ativo = `255,255,255`
- Orb do Iniciar no hover = cor esperada
- Orb do Iniciar pressionado = cor esperada
- Preenchimento do slider = cor esperada
- Thumb do slider = cor esperada
- Fundo do flyout = `0,0,0`
- Tiles do Iniciar (hover `25,25,25` e press `13,13,13`) preservados

### Resultado

**9/9 variações passaram** em todos os critérios; o Red v5 também foi reconfirmado. As 36 capturas das variações estão em [`docs/verification/colors/`](../verification/colors/) e as 4 capturas recortadas do Red em [`docs/verification/red/`](../verification/red/). Os valores medidos estão em [`VERIFICACAO.md`](VERIFICACAO.md).

Depois dos testes, o **Red Amoled v5 foi reaplicado** na máquina e a paleta foi conferida no registro (`BE000000FFFFFF00FF000000FF000000...`).

## 6. Organização como repositório de dotfiles

Com o pacote validado, os arquivos foram reorganizados para um repositório GitHub chamado **`W10-RICE`**:

- Pasta renomeada de `Tema-Red-Amoled-Win10` para `W10-RICE`.
- Arquivos `.reg` tratados como **dotfiles**, com nomes em `kebab-case` e separados por função em `dotfiles/themes/`, `dotfiles/themes/colors/` e `dotfiles/restore/`.
- Provas em PNG publicadas em `docs/verification/red/` e `docs/verification/colors/`; capturas de tela inteira e backups específicos da máquina foram excluídos do repositório público.
- Documentação em inglês como principal, documentação técnica complementar em `docs/pt-BR/` e arquivos de comunidade (`CONTRIBUTING.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `.github/`).
- **Nenhum byte dos `.reg` foi modificado** na reorganização; os SHA-256 antes e depois estão em [`MIGRACAO.md`](MIGRACAO.md).
- GitHub CLI (`gh` 2.107.0) e Git (`git` 2.56.1, PortableGit) instalados localmente e adicionados ao `PATH` do usuário para versionamento e publicação.

---

Feito com cuidado por **philly.weird** (e o OpenCode como copiloto).
