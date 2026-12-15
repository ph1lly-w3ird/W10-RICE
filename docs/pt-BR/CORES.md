# Catálogo de cores

Todos os temas ficam em [`dotfiles/themes/`](../../dotfiles/themes/). O tema principal é `red-amoled.reg`; as variações ficam em `colors/`.

Cada arquivo é um **tema completo e independente**: taskbar preta, indicador branco, barras de título pretas, logon preto e flyouts pretos. Cada variação usa **apenas a própria cor de destaque**, sem misturar cores de outros temas. A única exceção proposital é o **Holográfico Intel** (dois tons, efeito íris).

## Tabela geral

| Tema | Arquivo | Destaque | RGB | Hex | Hover / preenchimento | Pressionado / thumb |
|---|---|---|---|---|---|---|
| **Red Amoled** | `red-amoled.reg` | Vermelho | `255,0,0` | `#FF0000` | `255,0,0` | `255,0,0` |
| Roxo | `colors/roxo.reg` | Roxo | `168,85,247` | `#A855F7` | `168,85,247` | `168,85,247` |
| Verde | `colors/verde.reg` | Verde | `0,230,118` | `#00E676` | `0,230,118` | `0,230,118` |
| Laranja | `colors/laranja.reg` | Laranja | `255,122,0` | `#FF7A00` | `255,122,0` | `255,122,0` |
| Amarelo | `colors/amarelo.reg` | Amarelo | `255,214,10` | `#FFD60A` | `255,214,10` | `255,214,10` |
| Rosa | `colors/rosa.reg` | Rosa | `255,79,163` | `#FF4FA3` | `255,79,163` | `255,79,163` |
| Marrom | `colors/marrom.reg` | Marrom | `184,115,51` | `#B87333` | `184,115,51` | `184,115,51` |
| Ciano | `colors/ciano.reg` | Ciano | `0,229,255` | `#00E5FF` | `0,229,255` | `0,229,255` |
| Monocromático | `colors/monocromatico.reg` | Branco | `255,255,255` | `#FFFFFF` | `255,255,255` | `255,255,255` |
| Holográfico Intel | `colors/holografico-intel.reg` | Ciano-azul + violeta | `0,184,255` / `110,86,255` | `#00B8FF` / `#6E56FF` | `0,184,255` | `110,86,255` |

## Slots e cores clássicas

Resumo do que cada tema grava (slots 4–7 são sempre `0,0,0`; slot 1 é sempre branco):

| Tema | Slot 0 | Slot 1 | Slot 2 | Slot 3 | `Hilight` | `HotTrackingColor` | `MenuHilight` |
|---|---|---|---|---|---|---|---|
| Red Amoled | `190,0,0` | `255,255,255` | `255,0,0` | `255,0,0` | `255 0 0` | `206 0 0` | `190 0 0` |
| Roxo | `125,63,184` | `255,255,255` | `168,85,247` | `168,85,247` | `168 85 247` | `136 69 200` | `125 63 184` |
| Verde | `0,171,88` | `255,255,255` | `0,230,118` | `0,230,118` | `0 230 118` | `0 186 95` | `0 171 88` |
| Laranja | `190,91,0` | `255,255,255` | `255,122,0` | `255,122,0` | `255 122 0` | `206 99 0` | `190 91 0` |
| Amarelo | `190,159,7` | `255,255,255` | `255,214,10` | `255,214,10` | `255 214 10` | `206 173 8` | `190 159 7` |
| Rosa | `190,59,121` | `255,255,255` | `255,79,163` | `255,79,163` | `255 79 163` | `206 64 132` | `190 59 121` |
| Marrom | `137,86,38` | `255,255,255` | `184,115,51` | `184,115,51` | `184 115 51` | `149 93 41` | `137 86 38` |
| Ciano | `0,171,190` | `255,255,255` | `0,229,255` | `0,229,255` | `0 229 255` | `0 185 206` | `0 171 190` |
| Monocromático | `190,190,190` | `255,255,255` | `255,255,255` | `255,255,255` | `255 255 255` | `206 206 206` | `190 190 190` |
| Holográfico Intel | `0,137,190` | `255,255,255` | `0,184,255` | `110,86,255` | `0 184 255` | `0 149 206` | `0 137 190` |

O mapa completo de slots e chaves está em [`REFERENCIA-TECNICA.md`](REFERENCIA-TECNICA.md).

## Regras de cor

- **Slot 0:** 74,5% do accent (arredondado) — accent escuro, textos/links e base do `MenuHilight`.
- **Slot 1:** branco em todos os temas — necessário para o indicador de app ativo ficar branco puro no Windows 10.
- **Slots 2 e 3:** accent cheio — hover/fill e pressionado/thumb.
- **Control Panel\Colors:** `Hilight` = accent cheio; `HotTrackingColor` = 80,8% do accent; `MenuHilight` = slot 0.

### Holográfico Intel

Inspirado nos adesivos da Intel e no azul de circuitos:

- **Slot 2 — `0,184,255` (`#00B8FF`):** ciano-azul de circuito; hover do Iniciar e preenchimento do slider.
- **Slot 3 — `110,86,255` (`#6E56FF`):** violeta; Iniciar pressionado e thumb do slider.
- **Slot 0 — `0,137,190` (`#0089BE`):** azul de circuito escuro; textos/links.

Ao interagir, a cor passa de ciano para violeta, reproduzindo o degradê holográfico do adesivo.

## Como usar

1. Escolha **um** arquivo (o último mesclado é o que vale).
2. Botão direito → **Mesclar** → aceite o UAC.
3. Faça logoff/logon (ou reinicie o Explorer).

> **Não misture arquivos.** As variações não são complementos: cada uma grava a paleta inteira e substitui o tema anterior.
