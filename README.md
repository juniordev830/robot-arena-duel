# Robot Arena Duel

**Navegação** · [Jogo em Godot](#jogo-em-godot) · [Núcleo Python e planejamento](#núcleo-python-e-planejamento) · [Código e estudo](docs/ENGENHARIA_REVERSA.md)

## Jogo em Godot

**Status:** primeiro MVP em Godot 4 — arena 3D criada em tempo de execução, dois robôs, movimentação, adversário controlado por regras simples, ataques de curta distância e placar de vida.

### Como executar

1. Instale o **Godot 4.2 ou superior** (edição padrão, GDScript).
2. Abra esta pasta no Godot (arquivo `project.godot`).
3. Pressione **F6/F5** para executar a cena/projeto, ou use `godot --path .`.

### Controles

- **WASD / setas:** movimentar robô azul.
- **Espaço:** atacar quando o adversário estiver perto.
- **B:** ativar defesa temporária; durante a defesa, o ataque fica bloqueado.
- **R:** reiniciar a partida.

O robô vermelho se aproxima e ataca automaticamente. A partida termina quando um dos dois fica sem vida.

### Estrutura

- `project.godot`: configuração do motor gráfico.
- `scenes/main.tscn`: cena inicial.
- `scripts/arena.gd`: montagem visual da arena e interface.
- `scripts/robot.gd`: movimentação, colisão e combate.
- `scripts/combat_rules.gd`: regras isoladas, fáceis de testar.
- `tests/test_combat.gd`: testes de regras.

### Mapa de arquitetura

```mermaid
flowchart TD
  subgraph visual["Jogo em Godot"]
    Cena("Cena inicial<br/>scenes/main.tscn")
    Arena("Arena e interface<br/>scripts/arena.gd")
    Robo("Controles e oponente<br/>scripts/robot.gd")
    Regras("Defesa e combate<br/>scripts/combat_rules.gd")
    Validacao("Teste de inicialização<br/>tests/test_scene.gd")
  end
  subgraph python["Protótipo independente"]
    Modelo("Simulação de regras<br/>core.py")
    Testes("Testes Python<br/>tests/test_core.py")
  end
  Validacao -->|verifica cena e HUD| Cena
  Cena -->|carrega| Arena
  Arena -->|instancia os robôs| Robo
  Robo -->|consulta| Regras
  Testes -->|exercitam| Modelo
  class Cena,Arena front
  class Robo,Regras model
  class Modelo,Testes,Validacao side
  classDef front fill:#dceafb,stroke:#456d91,color:#122337
  classDef model fill:#dfefe5,stroke:#41715a,color:#153224
  classDef side fill:#f5e9d4,stroke:#80663d,color:#332710
```

A [cena](scenes/main.tscn) carrega a [arena](scripts/arena.gd), que instancia os [robôs](scripts/robot.gd). As [regras Godot](scripts/combat_rules.gd) têm [testes próprios](tests/test_combat.gd). O [protótipo Python](core.py) é separado e não é carregado pelo jogo 3D.

### Testar

Com o Godot instalado:

```bash
godot --headless --path . --script tests/test_combat.gd
godot --headless --path . --script tests/test_scene.gd
```

O segundo comando valida a instância do script da cena, o HUD e a câmera em uma cópia limpa, sem depender do cache de tipos gerado pela abertura do editor. Falhas retornam código de saída 1. O teste headless não confirma renderização gráfica nem desempenho visual.

### Limites

É um **protótipo jogável**, não um jogo comercial: os modelos são formas geométricas geradas por código; não há multiplayer, sons, animações de personagem, menu de seleção nem arte final. As funcionalidades avançadas permanecem propostas para futuras entregas.

### Próximas etapas

- Modelos e animações de robôs personalizados.
- Feedback visual e sonoro dos ataques.
- Seleção de arena, menu inicial e dificuldade ajustável.
- Testes integrados e exportação para Windows/Linux.

MIT License.


### Mecânica de defesa (novo)

Pressione **B** para ativar uma defesa por **1,1 segundo**; durante esse intervalo o dano após a armadura é reduzido a aproximadamente 40%, nunca abaixo de 1 ponto quando um ataque válido acerta. A defesa entra em recarga por **3 segundos** contados a partir da ativação. O estado aparece no HUD como `PRONTO`, `ATIVO` ou `RECARGA`.

O módulo `scripts/combat_rules.gd` contém o cálculo de dano e a validação dos temporizadores. Os testes automatizados cobrem dano normal, defesa, valores inválidos e bloqueio de recarga. A mecânica é fictícia e não simula defesa física real.

### Impulso rápido (dash)

Pressione **Shift** enquanto movimenta o robô azul com WASD ou setas para executar um impulso curto na direção atual. O impulso dura **0,2 segundo**, usa velocidade maior e entra em recarga por **3,2 segundos** a partir da ativação.

Não é possível ativá-lo parado nem durante a defesa. O HUD mostra `PRONTO`, `IMPULSO` ou `RECARGA`. Os casos de uso e bloqueios são verificados em `tests/test_combat.gd`.

#### Janela de esquiva e consistência do combate

Durante os **0,2 segundo** de impulso ativo, o robô não sofre dano de ataques. Fora desse intervalo, a armadura e a defesa continuam funcionando normalmente. **Não é possível atacar ou ativar a defesa durante o impulso**, nem iniciar um impulso enquanto a defesa está ativa; isso impede sobreposição de habilidades.

A janela de proteção é curta e começa quando o comando Shift é aceito. A recarga de **3,2 segundos** permanece. O módulo `combat_rules.gd` agora testa também a prioridade entre esquiva, defesa e dano.

## Núcleo Python e planejamento

### Objetivo do primeiro protótipo

Construir uma arena pequena em que dois robôs possam mover-se, atacar, receber dano e concluir um duelo. Iniciar com assets geométricos simples e simulação local; multiplayer e loja de customizações ficam fora do escopo inicial.

### Regras de domínio propostas

- Cada robô possui vida de 0 a 100, velocidade e tempo de recarga do ataque.
- Um ataque válido reduz a vida do adversário sem permitir valores negativos.
- Não é possível atacar enquanto a recarga estiver ativa.
- A partida termina quando a vida de um robô chega a zero.
- Reiniciar devolve vida, posição e recargas aos valores iniciais.

### Critérios de aceitação

1. Dois robôs de teste aparecem em uma arena fechada.
2. O controle do jogador permite mover e atacar sem atravessar a parede.
3. Um duelo termina com vencedor identificável e opção de reinício.
4. O mesmo ataque não provoca dano duas vezes no mesmo evento.
5. A simulação permanece consistente com variação de FPS.

### Etapas recomendadas

- [ ] Selecionar engine e registrar versão no projeto.
- [ ] Criar entidades e testes para dano, recarga e vitória.
- [ ] Implementar cena de teste e controle por teclado/gamepad.
- [ ] Adicionar HUD de vida, reinício e captura de tela real.
- [ ] Documentar build para PC após validar uma execução.

**Sem previsão de lançamento nesta etapa.** Exemplos, modelos e efeitos sonoros devem ter licença compatível.

### Testes do núcleo Python

Arena local de dois robôs, movimento limitado, ataque por alcance, recarga e determinação do vencedor.

O arquivo `core.py` contém a implementação executável em Python 3.11+ e `tests/test_core.py` cobre regras, entradas inválidas e repetibilidade. O núcleo Python roda de forma independente da versão visual.

Para executar a demonstração:

```bash
python core.py
```

Para verificar o comportamento:

```bash
python -m unittest discover -s tests -p 'test_*.py' -v
```

O GitHub Actions executa a suíte em cada PR. A lista de tarefas do roteiro acima descreve o objetivo completo do jogo e não deve ser interpretada como pronto para publicação.

## Código e roteiro de estudo

Por que separar regras de dano da entrada e da árvore de cena facilita os testes? O [guia de engenharia reversa](docs/ENGENHARIA_REVERSA.md) reúne o mapa dos módulos e uma pergunta técnica baseada no projeto.

Mantido por [João Junior](https://github.com/juniordev830).
