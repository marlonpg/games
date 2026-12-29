# Arruma Aí

Jogo mobile casual de organização em pixel art isométrica (Godot 4.8, Android-first). Produto: [prd/PRD_Arruma_Ai_v0.1.md](prd/PRD_Arruma_Ai_v0.1.md).

## Rodar
Abra a pasta no Godot 4.8 e pressione F5, ou `godot --path .`

## Estrutura
| Pasta | Conteúdo |
|---|---|
| `scripts/core` | Regras puras (sessões, validador de fases, save) — sem dependência visual |
| `scripts/ui` | Telas, cenário vivo, objetos e recipientes |
| `data/catalog.json` | Objetos, categorias e destinos |
| `data/levels/*.json` | Uma fase por arquivo (`BED-*` Organizar, `FIND-*` Encontrar) |
| `data/strings.json` | Textos pt-BR / en |
| `art/src/*.lua` | Código-fonte da arte (executado no Aseprite) |
| `art/aseprite` | Arquivos `.aseprite` gerados |

## Fases
`tools/gen_levels.py` gera as 40 fases de Organizar e 20 de Encontrar (as 12 primeiras de Organizar são desenhadas à mão na lista `HAND`). Ele usa os sprites reais para garantir pilhas legíveis e só aceita fases com solução. **Rodar de novo recria `data/levels`**, então edite o gerador, não os JSON.

Campos de regra: `time_of_day` (morning, afternoon, evening, night), `locks` (destino trancado → id da chave), `flashlight` (Encontrar no escuro).

## Pontuação
- Organizar: +100 por acerto, +20 por acerto seguido (até +100); erro custa 50 e zera a sequência. Estrelas: 0 erros = 3, até 2 = 2, senão 1.
- Encontrar: +100 por objeto; toque errado é livre, pista custa 50. Estrelas: 0 pistas = 3, 1 = 2, senão 1.
- O tempo é só um recorde pessoal: começa no primeiro toque, para na pausa e não afeta estrelas. Pode ser ocultado nos ajustes.

## Arte (Aseprite + MCP)
`.mcp.json` registra o servidor Aseprite. Para regenerar tudo: `aseprite -b --script art/src/build_all.lua`.
**Atenção:** isso sobrescreve `art/aseprite` e `assets/art`. Se editar um `.aseprite` à mão, exporte o PNG você mesmo e não rode o script daquele grupo.

## Testes
`tests/run_all.sh <godot_console.exe> <pasta temporária>` — regras + todas as fases jogadas por toque simulado.

## Android
`godot --headless --path . --export-debug Android build/arruma-ai-debug.apk`

Fonte: Jersey 15 (OFL, licença em `assets/fonts`). Áudio sintetizado por `tools/gen_audio.py`.
