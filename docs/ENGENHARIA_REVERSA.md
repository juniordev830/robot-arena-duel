# Engenharia reversa e estudo — Robot Arena Duel

## Objetivo e fluxo

Duelo 3D de robôs com regras de combate e placar. arena.gd prepara cena, controles e HUD. robot.gd aplica entrada e movimento e combat_rules.gd define dano, alcance, guarda e impulso.

**Tecnologias identificadas** · GDScript, Python, Godot.

**Revisão de referência** · `61598cdd2624`.

## Mapa do código

| Caminho | Papel de leitura | Símbolos selecionados |
| --- | --- | --- |
| [core.py](../core.py) | Implementação | `finite`, `Robot`, `Arena`, `Arena.reset`, `Arena.move`, `Arena.advance`, `Arena.attack` |
| [scripts/arena.gd](../scripts/arena.gd) | Implementação | `_ready`, `_process`, `_make_robot`, `_build_arena`, `_add_box`, `_refresh_hud`, `_setup_controls`, `_bind_key` |
| [scripts/combat_rules.gd](../scripts/combat_rules.gd) | Implementação | `effective_damage`, `remaining_health`, `in_range`, `guarded_damage`, `may_raise_guard`, `may_dash`, `incoming_damage` |
| [scripts/robot.gd](../scripts/robot.gd) | Implementação | `_ready`, `_add_shape`, `_physics_process`, `_try_attack`, `receive_damage`, `guard_status`, `dash_status` |
| [scenes/main.tscn](../scenes/main.tscn) | Cena Godot versionada | — |

## Configuração e referências

Ambiente e dependências: [project.godot](../project.godot).

## Roteiro de estudo e desenvolvimento

1. Comece pelo fluxo descrito acima e localize seus pontos de entrada no mapa. Acompanhe uma entrada válida até a transformação ou a resposta.
2. Abra um teste relacionado ao fluxo e descreva qual regra ele protege. Compare o tratamento esperado para entradas válidas, inválidas e nos limites.
3. Ao adicionar uma regra, determine qual módulo controla o dado e cubra o caso nesse nível. Em seguida, confira o efeito no comando, na API ou na interface de entrada.

**Pergunta de entrevista**

Por que separar regras de dano da entrada e da árvore de cena facilita os testes?

## Testes versionados

Arquivos para começar a leitura dos cenários de teste: [tests/test_combat.gd](../tests/test_combat.gd), [tests/test_core.py](../tests/test_core.py), [tests/test_scene.gd](../tests/test_scene.gd). O teste de cena verifica a inicialização real (script instanciável, HUD e câmera), sem exigir importação prévia pelo editor.

Os comandos e versões de runtime usados no CI ficam em [.github/workflows/ci.yml](../.github/workflows/ci.yml), [.github/workflows/godot-arena.yml](../.github/workflows/godot-arena.yml).

[Voltar ao README](../README.md).
