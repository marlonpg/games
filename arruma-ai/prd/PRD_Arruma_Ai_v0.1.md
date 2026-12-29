# ARRUMA AÍ
## Product Requirements Document (PRD)

**Versão:** 0.1  
**Status:** Draft — pré-implementação  
**Data:** 24 de dezembro de 2026  
**Plataforma inicial:** Android  
**Engine prevista:** Godot 4.x  
**Direção visual:** pixel art aconchegante, perspectiva 3/4 isométrica-inspirada  
**Idioma deste documento:** Português (Brasil)

![Referência visual fornecida para a direção de arte: quarto aconchegante em pixel art, com iluminação quente, objetos detalhados e perspectiva oblíqua.](/prd/img-reference.png)

*Esta imagem é uma referência de atmosfera, composição e acabamento visual. Ela não é uma especificação de layout final nem uma autorização para reproduzir personagens, marcas ou elementos protegidos que apareçam nela.*

---

## Controle do documento

| Campo | Definição |
|---|---|
| Produto | Arruma Aí (nome provisório) |
| Tipo de documento | Product Requirements Document |
| Versão | 0.1 |
| Status | Draft para revisão antes de qualquer implementação |
| Responsável | Proprietário do projeto / desenvolvedor solo |
| Público deste documento | Produto, game design, arte, desenvolvimento e QA |
| Decisão central | O jogador toca em um objeto e escolhe o recipiente/destino onde quer guardá-lo |

### Histórico de versões

| Versão | Data | Alteração |
|---|---|---|
| 0.1 | 24/12/2026 | Primeira definição de visão, modos, regras, experiência, escopo do MVP e critérios de aceitação. |

## Sumário

1. Resumo executivo  
2. Visão do produto e posicionamento  
3. Público-alvo e necessidades  
4. Princípios de design  
5. Premissas e decisões de produto  
6. Estrutura dos modos de jogo  
7. Gameplay principal — Organizar  
8. Gameplay secundário — Encontrar  
9. Modos futuros  
10. Estrutura de fases e progressão  
11. Especificação da primeira fase  
12. UX, interface e fluxos  
13. Direção de arte  
14. Áudio, feedback e acessibilidade  
15. Conteúdo e ferramentas de criação de fases  
16. Requisitos funcionais  
17. Requisitos não funcionais  
18. Dados, métricas e analytics  
19. Monetização e operação  
20. Escopo do MVP e roadmap  
21. Plano de validação  
22. Riscos e mitigação  
23. Questões em aberto  
24. Glossário

\newpage

# 1. Resumo executivo

**Arruma Aí** é um jogo mobile casual de puzzle e organização. O jogador explora ambientes visualmente ricos e aconchegantes — começando por um quarto — para encontrar objetos, removê-los de posições desorganizadas e guardá-los nos recipientes corretos.

A proposta combina três sensações:

- **Descoberta:** encontrar objetos em cenários cheios de detalhes, alguns parcialmente escondidos.
- **Organização:** selecionar um objeto e escolher explicitamente a caixa, cesta, prateleira ou outro destino onde ele deve ser colocado.
- **Satisfação:** ver o ambiente ficar gradualmente mais organizado, com animações, sons e mudanças visuais que confirmam o progresso.

O produto terá diferentes modos de jogo. O modo **Organizar** será o loop principal e a primeira prioridade de validação. O modo **Encontrar** utilizará os mesmos ambientes e objetos, mas terá objetivos de observação e descoberta. Um modo combinado poderá unir as duas atividades posteriormente.

A identidade visual será baseada em ambientes em pixel art detalhada, com perspectiva 3/4 isométrica-inspirada, iluminação quente, sombras suaves, vegetação, móveis e pequenos objetos que contem uma história. A imagem de referência enviada pelo proprietário do projeto define a atmosfera desejada: um espaço vivido, acolhedor e cheio de personalidade, não uma tela abstrata com peças geométricas.

O projeto começa como uma experiência single-player, offline e Android-first, desenvolvida em Godot. O primeiro objetivo não é produzir dezenas de fases: é criar uma fase curta, clara e divertida, observar jogadores reais e validar se a seleção de objetos e destinos é agradável.

### Proposta de valor em uma frase

**Um jogo acolhedor em que cada toque ajuda a revelar, organizar e transformar ambientes cheios de pequenos detalhes.**

### Resultado esperado do MVP

Ao final do MVP, um jogador deve conseguir abrir o jogo, entender a mecânica sem explicação externa, completar uma pequena sequência de fases de organização, experimentar uma atividade de encontrar objetos e sentir uma recompensa visual clara ao concluir cada ambiente.

# 2. Visão do produto e posicionamento

## 2.1 Visão

Criar um jogo casual de puzzle que transforme tarefas familiares — procurar, separar, guardar e organizar objetos — em desafios curtos, satisfatórios e visualmente encantadores.

## 2.2 Posicionamento

Arruma Aí deve ocupar o espaço entre:

- jogos de objetos escondidos, que estimulam observação e atenção visual;
- jogos de sorting, que pedem classificação e decisões rápidas;
- puzzles de organização, nos quais o jogador escolhe onde cada item pertence;
- experiências cozy, que oferecem ambientes agradáveis e progresso sem pressão excessiva.

O jogo não deve parecer um aplicativo de limpeza doméstica nem uma ferramenta de produtividade. O objetivo é entretenimento: a organização é a fantasia e a mecânica do jogo.

## 2.3 Diferenciais desejados

1. **O jogador escolhe o destino:** não basta tocar em um objeto ou encontrar três iguais. O jogador seleciona o item e depois escolhe em qual recipiente deseja guardá-lo.
2. **Ambientes com personalidade:** o quarto, a cozinha ou a sala precisam parecer espaços habitados, com composição, iluminação e pequenos detalhes.
3. **Mais de um tipo de puzzle:** procurar objetos e organizar objetos são experiências relacionadas, mas não idênticas.
4. **Transformação visível:** o cenário muda à medida que o jogador conclui objetivos.
5. **Baixa fricção:** fases curtas, controles por toque e regras apresentadas gradualmente.

## 2.4 O que o produto não pretende ser

- Não é um simulador realista de limpeza.
- Não é um jogo de match-3 tradicional.
- Não depende de cronômetro em todas as fases.
- Não exige multiplayer ou competição em tempo real.
- Não exige narrativa longa para tornar a mecânica compreensível.
- Não deve copiar personagens, cenários, composições ou identidade de franquias existentes.

# 3. Público-alvo e necessidades

## 3.1 Público primário

Pessoas que jogam casualmente no smartphone e procuram experiências visuais relaxantes, fáceis de entender e com pequenos desafios de lógica. A experiência deve ser adequada a sessões curtas, sem exigir uma longa curva de aprendizado.

## 3.2 Público secundário

Jogadores que gostam de hidden-object, jogos de organização, sorting puzzles e experiências cozy com cenários detalhados.

## 3.3 Personas de referência

### Persona A — Jogador de sessões curtas

- Abre o jogo em intervalos de poucos minutos.
- Quer entender a fase rapidamente.
- Prefere controles simples e feedback imediato.
- Pode jogar sem som ou com o celular em uma mão.
- Necessidade principal: entrar, jogar uma fase e sair sem perder progresso.

### Persona B — Jogador observador

- Gosta de procurar detalhes em imagens.
- Sente satisfação ao localizar objetos pequenos ou parcialmente escondidos.
- Aceita desafios um pouco mais longos quando o cenário é interessante.
- Necessidade principal: fases visualmente ricas, mas justas, sem objetos impossíveis de identificar.

### Persona C — Jogador de organização e coleção

- Gosta de classificar, separar e completar conjuntos.
- Valoriza progressão visível, novos cômodos e pequenas recompensas.
- Pode voltar para terminar um ambiente ou desbloquear o próximo.
- Necessidade principal: regras consistentes e sensação de conclusão.

## 3.4 Necessidades do usuário

- Saber o que precisa fazer sem ler longos tutoriais.
- Identificar quais objetos são interativos.
- Entender por que um item pode ou não ser colocado em determinado recipiente.
- Receber feedback claro ao acertar ou errar.
- Não perder progresso por fechar o aplicativo.
- Conseguir jogar em telas e resoluções Android diferentes.
- Ter opção de reduzir movimento, silenciar áudio e usar pistas quando necessário.

# 4. Princípios de design

| Princípio | Aplicação prática |
|---|---|
| Clareza antes de complexidade | O primeiro nível ensina uma ação por vez. |
| O cenário é parte do jogo | A arte ajuda a descobrir, mas não pode esconder injustamente a interação. |
| Uma ação, uma resposta | Cada toque precisa ter feedback perceptível. |
| Erro ensina, não humilha | No modo padrão, uma escolha incorreta não deve encerrar a fase. |
| Progresso visível | O jogador vê objetos saindo do cenário e o ambiente se organizando. |
| Conteúdo reutilizável | Objetos, recipientes e móveis devem funcionar em mais de uma fase. |
| Sem pressão por padrão | O modo padrão não usa cronômetro. Modos com tempo serão opcionais. |
| Originalidade | A referência visual orienta clima e acabamento, não reprodução de propriedade intelectual. |

# 5. Premissas e decisões de produto

As decisões abaixo formam a baseline proposta para o PRD. Pontos explicitamente marcados como “a validar” devem ser testados antes de congelar a produção de arte ou conteúdo.

| Tema | Decisão proposta | Estado |
|---|---|---|
| Nome | Arruma Aí | Provisório; validar disponibilidade de marca e lojas depois |
| Plataforma inicial | Android | Confirmado pelo proprietário |
| Engine | Godot 4.x | Confirmado como direção tecnológica |
| Linguagem | GDScript | Recomendado para a primeira versão |
| Experiência | Single-player | Baseline do MVP |
| Conectividade | Offline no MVP | Baseline do MVP |
| Direção visual | Pixel art detalhada, cozy, 3/4 isométrica-inspirada | Confirmada como direção desejada |
| Perspectiva | 2.5D com ângulo 3/4; não necessariamente isometria geométrica rígida | Recomendação de arte |
| Orientação | Retrato como hipótese inicial | A validar com um mockup de tela |
| Idiomas | Português brasileiro primeiro; inglês preparado por tabela de localização | Proposta |
| Modo principal | Organizar | Proposta priorizada |
| Modo secundário | Encontrar | Proposta para o MVP expandido |
| Escolha de destino | Tocar no objeto e depois tocar no recipiente | Requisito central solicitado |
| Match de três itens | Não faz parte do loop principal | Decisão de escopo |
| Bandeja temporária de cinco espaços | Não faz parte do loop principal | Decisão de escopo; pode ser avaliada em modo futuro |

## 5.1 Decisão importante sobre a mecânica

Uma proposta anterior utilizava uma bandeja temporária e combinação automática de três objetos iguais. Esta versão do PRD substitui essa ideia como mecânica principal.

**Baseline atual:** o jogador toca em um objeto e escolhe diretamente o recipiente de destino. O jogo valida se o recipiente é correto, executa a animação de armazenamento e atualiza o cenário.

Não haverá uma regra obrigatória de combinar três itens para fazê-los desaparecer. Categorias e recipientes poderão ter contadores de progresso, mas o jogador escolhe explicitamente onde guardar cada objeto.

## 5.2 Orientação da tela — hipótese a validar

A recomendação inicial é portrait (9:16), por favorecer sessões casuais e uma interface de destinos na parte inferior. Entretanto, a imagem de referência tem composição horizontal e contém muitos elementos laterais.

Antes de produzir os cenários definitivos, deve ser criado um mockup do mesmo quarto em portrait e landscape. O critério de escolha será: legibilidade dos objetos interativos, área útil de toque, qualidade da composição e conforto para selecionar recipientes.

# 6. Estrutura dos modos de jogo

O produto pode conter vários modos, mas todos devem compartilhar a mesma biblioteca de ambientes, objetos, personagens e animações sempre que possível.

## 6.1 Modo Organizar — principal

**Objetivo:** colocar cada objeto no recipiente ou destino correto.

- O jogador observa o ambiente desorganizado.
- Toca em um objeto acessível.
- O objeto fica selecionado e recebe um destaque visual.
- O jogador toca em um dos recipientes apresentados na interface.
- O sistema valida a compatibilidade entre objeto e destino.
- Se correto, o objeto é animado até o recipiente e removido da área de jogo.
- Se incorreto, o recipiente fornece feedback de rejeição; o objeto permanece no cenário ou continua selecionado.
- A remoção pode revelar objetos que estavam cobertos.
- A fase termina quando todos os objetivos de organização forem concluídos.

**Prioridade:** P0 — faz parte do primeiro protótipo funcional.

## 6.2 Modo Encontrar — secundário

**Objetivo:** localizar uma lista de objetos em um cenário detalhado.

- A fase apresenta uma lista curta de itens procurados.
- O jogador toca em um item encontrado.
- O item recebe um destaque e é marcado como encontrado na lista.
- O cenário continua no lugar; encontrar não significa necessariamente guardar.
- A fase termina quando todos os itens solicitados forem encontrados.
- Uma pista pode destacar uma região, mas não deve revelar automaticamente todos os objetos.

**Regra de justiça:** os objetos podem estar parcialmente escondidos por móveis, livros, roupas ou decoração, mas precisam manter uma área visual suficiente para serem reconhecidos e tocados. No MVP, um objeto totalmente bloqueado não será exigido como alvo sem antes haver uma ação explícita para remover o bloqueador.

**Prioridade:** P1 — incluir uma versão simples no MVP expandido, depois de validar o modo Organizar.

## 6.3 Modo Combinado — futuro

**Objetivo:** encontrar objetos específicos e depois guardá-los nos destinos corretos.

Exemplo de fluxo:

1. Encontrar a câmera, o livro azul e o casaco.
2. Separar os itens do restante da bagunça.
3. Guardar cada objeto no destino apropriado.

Esse modo deverá ser introduzido apenas quando os dois modos individuais estiverem claros e divertidos.

**Prioridade:** P2 — pós-MVP.

## 6.4 Modo Zen — futuro

Versão relaxada do modo Organizar ou Encontrar, sem cronômetro, sem limite de erros e com pistas acessíveis. Pode incluir música ambiente e animações mais lentas.

**Prioridade:** P2 — candidato a variação de dificuldade, não um sistema independente no início.

## 6.5 Modo Desafio — futuro

Versões opcionais com uma ou mais restrições:

- quantidade máxima de movimentos;
- limite de erros;
- cronômetro;
- objetivo diário compartilhado;
- tabuleiro igual para todos os jogadores naquele dia.

Não incluir ranking online, clãs ou multiplayer em tempo real no primeiro lançamento.

**Prioridade:** P2/P3 — depende de retenção comprovada.

# 7. Gameplay principal — Organizar

## 7.1 Loop de uma fase

1. O jogador entra em um cômodo desorganizado.
2. A fase apresenta um objetivo simples, por exemplo: “Guarde os livros, brinquedos e roupas”.
3. O jogador seleciona um objeto visível e acessível.
4. O jogo mostra que o objeto foi selecionado.
5. O jogador escolhe um destino entre os recipientes disponíveis.
6. O jogo valida a escolha.
7. O objeto é armazenado; o cenário e os contadores são atualizados.
8. Um objeto que estava bloqueado pode ficar acessível.
9. O loop continua até completar todos os objetivos.
10. O jogo apresenta uma tela de conclusão e recompensa.

## 7.2 Seleção do objeto

- Apenas objetos marcados como interativos pela fase podem ser selecionados.
- Objetos em camadas inferiores ficam indisponíveis enquanto existir um bloqueador ativo.
- Ao tocar em um objeto acessível, o objeto recebe outline, brilho suave ou elevação visual.
- A seleção deve ser inequívoca mesmo em um cenário detalhado.
- Tocar novamente no objeto selecionado deve cancelar a seleção.
- Tocar em uma área vazia deve cancelar a seleção, salvo quando a interface estiver em uma etapa guiada do tutorial.
- Se dois alvos estiverem muito próximos, a área de toque precisa ser ajustada para reduzir seleção incorreta.

## 7.3 Escolha do recipiente

O jogador escolhe explicitamente onde guardar o objeto.

- A interface apresenta destinos disponíveis com ícone, nome curto e, quando útil, contador.
- A escolha pode ser feita por toque no recipiente.
- O MVP utilizará seleção por dois toques: primeiro no objeto, depois no destino.
- Arrastar o objeto diretamente até o recipiente é uma interação futura, não obrigatória para a primeira implementação.
- Os destinos devem permanecer visíveis e não podem cobrir os alvos principais do cenário.
- Um recipiente compatível deve indicar disponibilidade de forma sutil quando um objeto estiver selecionado.

## 7.4 Validação de destino

**Destino correto:**

- O recipiente responde com um feedback positivo.
- O objeto se move em animação curta até o recipiente.
- O objeto deixa de ser selecionável no cenário.
- O contador do destino é atualizado.
- A lista de objetivos é atualizada.
- Bloqueadores dependentes são removidos ou atualizados.

**Destino incorreto:**

- O recipiente apresenta uma animação curta de rejeição (por exemplo, pequeno movimento lateral).
- Um som suave opcional confirma a tentativa inválida.
- O objeto não é movido.
- No modo padrão, não há perda automática de vida ou encerramento da fase.
- A mensagem deve ser neutra, por exemplo: “Esse item pertence a outro lugar”.

## 7.5 Recipientes e categorias

Cada objeto terá uma categoria principal e um ou mais destinos permitidos. No primeiro nível, cada objeto terá exatamente um destino correto para eliminar ambiguidades.

| Categoria inicial | Destino | Exemplo de objetos |
|---|---|---|
| Livros e papel | Estante / caixa de livros | Livro, caderno, revista |
| Brinquedos | Baú de brinquedos | Pelúcia, carrinho, ioiô |
| Roupas e tecidos | Cesto de roupa | Camiseta, meia, casaco |

Os destinos devem ser representados por recipientes visualmente distintos. Não depender apenas de cor: usar ícone, silhueta e texto.

## 7.6 Capacidade dos recipientes

Para o primeiro nível, cada destino terá três espaços de progresso, equivalentes aos três objetos daquela categoria. O contador informa quantos itens já foram guardados.

No modo padrão, a capacidade não deverá gerar uma situação sem saída quando o jogador está seguindo as regras. A principal dificuldade inicial vem da identificação dos itens, da acessibilidade e da sequência de remoção.

Fases avançadas poderão explorar capacidade física, destinos alternativos, recipientes bloqueados ou objetos com mais de uma regra de classificação. Esses sistemas não devem ser introduzidos no primeiro nível.

## 7.7 Objetos sobrepostos e bloqueadores

- Um objeto pode bloquear visual ou funcionalmente outro objeto.
- Cada objeto bloqueado deve declarar quais objetos o bloqueiam.
- Quando o bloqueador é guardado, o objeto inferior passa ao estado acessível se não houver outros bloqueadores ativos.
- O objeto revelado deve receber um breve feedback visual, sem roubar o foco da ação principal.
- Elementos decorativos sem gameplay não devem bloquear objetos interativos, a menos que sejam explicitamente definidos como bloqueadores.

## 7.8 Regras de vitória, erro e reinício

**Vitória:** todos os objetos obrigatórios foram guardados nos destinos corretos.

**Erro:** um objeto foi enviado a um destino incompatível. No modo Organizar padrão, isso não encerra a fase.

**Reinício:** o jogador pode reiniciar a fase pelo menu de pausa ou pela tela de derrota, caso um modo futuro tenha condição de derrota.

**Derrota:** o modo Organizar padrão não possui derrota por tempo. Modos Desafio poderão incluir condições de falha explicitamente apresentadas antes de começar.

## 7.9 Pistas e ajuda

- A pista básica destaca um dos objetos acessíveis que ainda precisa ser organizado.
- A pista avançada, futura, pode destacar o recipiente correto.
- Pistas não devem ser acionadas acidentalmente durante a seleção de objetos.
- No MVP, a pista pode ser ilimitada durante testes internos. Limitações ou monetização só serão consideradas após validar a experiência.

# 8. Gameplay secundário — Encontrar

## 8.1 Objetivo

O jogador recebe uma lista de objetos e precisa localizá-los no cenário.

## 8.2 Regras

- O objetivo da fase apresenta de 3 a 5 itens no início do MVP.
- Os alvos podem estar parcialmente escondidos, mas devem ser identificáveis.
- Tocar em um alvo correto marca o item como encontrado.
- Tocar em um objeto incorreto não deve gerar punição no modo padrão.
- O jogador recebe feedback visual e sonoro discreto ao encontrar um item.
- A lista atualiza o estado do item encontrado.
- A fase termina quando todos os itens da lista forem encontrados.

## 8.3 Diferença em relação ao modo Organizar

| Aspecto | Organizar | Encontrar |
|---|---|---|
| Ação principal | Selecionar objeto e destino | Localizar e tocar no alvo |
| Objetivo | Esvaziar a bagunça nos lugares corretos | Completar uma lista de itens |
| Recipientes | Sim | Não |
| Objeto sai do cenário | Sim | Não necessariamente; recebe marcação de encontrado |
| Bloqueio por camadas | Parte importante do puzzle | Limitado no MVP |
| Feedback principal | Objeto guardado e ambiente mais limpo | Alvo confirmado e lista atualizada |

## 8.4 Dificuldade

A dificuldade pode aumentar por:

- maior densidade visual;
- objetos com silhuetas semelhantes;
- objetos parcialmente cobertos;
- alvos em regiões menos óbvias;
- maior número de itens na lista.

Não aumentar a dificuldade apenas reduzindo artificialmente o tamanho dos objetos ou usando cores quase idênticas.

# 9. Modos futuros

## 9.1 Combinado

Unir encontrar e organizar em uma mesma fase. Exemplo: primeiro localizar três objetos solicitados; depois escolher seus destinos. Requer que o jogador já entenda os dois modos isoladamente.

## 9.2 Desafios diários

Um nível com layout fixo por dia, igual para todos os participantes. O jogador pode comparar resultado ou pontuação de forma assíncrona. O MVP não terá leaderboard ou integração social.

## 9.3 Desafio com restrições

- Limite de erros.
- Limite de movimentos.
- Cronômetro opcional.
- Objetos com categorias mais ambíguas.
- Recipientes com capacidade específica.

## 9.4 Personalização de ambientes

O jogador poderá desbloquear elementos decorativos, paletas ou pequenas variações de móveis. A personalização não deve alterar a legibilidade dos objetos interativos nem criar vantagem competitiva.

# 10. Estrutura de fases e progressão

## 10.1 Estrutura macro

O jogo será organizado por ambientes. Cada ambiente contém um conjunto de fases e apresenta gradualmente novas categorias, objetos e regras.

Ambientes candidatos:

1. Quarto — tutorial de organização e descoberta.
2. Escritório / estúdio — livros, papel, eletrônicos e acessórios.
3. Cozinha — utensílios, alimentos e louças.
4. Sala de estar — controles, revistas, almofadas e decoração.
5. Banheiro — produtos de higiene, toalhas e acessórios.
6. Garagem / depósito — ferramentas, caixas e objetos maiores.

A ordem é provisória. O quarto deve ser o primeiro ambiente porque corresponde à referência visual fornecida e permite introduzir livros, brinquedos e roupas.

## 10.2 Estrutura recomendada de um ambiente

- 1 fase tutorial.
- 3 a 5 fases de consolidação.
- 2 a 4 fases com uma nova regra ou combinação.
- 1 fase de revisão, sem introduzir regra nova.

O número de fases por ambiente será definido após testes de produção e retenção. Não criar dezenas de fases antes de validar o ritmo.

## 10.3 Progressão de dificuldade

A dificuldade deve crescer por camadas, introduzindo uma variável de cada vez:

1. Um objeto selecionável por vez e destinos muito claros.
2. Mais objetos visíveis e mais de uma categoria na mesma região.
3. Objetos parcialmente cobertos.
4. Objetos com aparência semelhante, mas destinos diferentes.
5. Objetos que revelam mais de um item.
6. Mais recipientes e categorias.
7. Regras opcionais de capacidade ou restrição.

## 10.4 Recompensa de conclusão

A conclusão deve oferecer pelo menos:

- animação de sucesso;
- resumo de objetivos concluídos;
- indicação de progresso no ambiente;
- botão para próxima fase;
- opção para repetir.

Moedas, estrelas e decoração podem ser acrescentadas depois. Evitar várias moedas e sistemas econômicos no MVP.

# 11. Especificação da primeira fase

## 11.1 Identificação

| Campo | Definição |
|---|---|
| ID | BED-001 |
| Nome | Primeiro dia de organização |
| Ambiente | Quarto |
| Modo | Organizar |
| Duração-alvo | 1 a 3 minutos para primeiro contato; validar em playtest |
| Objetos obrigatórios | 9 |
| Categorias | Livros, brinquedos e roupas |
| Destinos | Estante, baú de brinquedos e cesto de roupa |
| Cronômetro | Não |
| Limite de erros | Não |
| Objetivo pedagógico | Ensinar selecionar objeto, selecionar destino e revelar objeto abaixo |

## 11.2 Composição do cenário

O cenário é um quarto detalhado, inspirado na imagem de referência: cama, estante, escrivaninha, cadeira, janela, luminária, plantas, tapete e pequenos objetos decorativos.

A maior parte da arte é decorativa e não interativa. Nove objetos são alvos de gameplay. Essa distinção é importante: um cenário pode parecer cheio sem obrigar o jogador a tocar em cada detalhe.

O quarto deve ter três agrupamentos de objetos interativos. Cada agrupamento tem três camadas, com um item acessível no início e dois itens revelados progressivamente.

## 11.3 Distribuição dos objetos

### Pilha A — região esquerda do quarto

1. **BOOK-01 — Livro vermelho** (Livros): visível no início; destino correto: Estante.
2. **CLOTH-01 — Camiseta azul** (Roupas): bloqueado por BOOK-01; destino correto: Cesto de roupa.
3. **TOY-01 — Carrinho pequeno** (Brinquedos): bloqueado por CLOTH-01; destino correto: Baú de brinquedos.

### Pilha B — região central do quarto

1. **TOY-02 — Pelúcia** (Brinquedos): visível no início; destino correto: Baú de brinquedos.
2. **BOOK-02 — Livro verde** (Livros): bloqueado por TOY-02; destino correto: Estante.
3. **CLOTH-02 — Meia listrada** (Roupas): bloqueado por BOOK-02; destino correto: Cesto de roupa.

### Pilha C — região direita do quarto

1. **CLOTH-03 — Casaco** (Roupas): visível no início; destino correto: Cesto de roupa.
2. **TOY-03 — Ioiô** (Brinquedos): bloqueado por CLOTH-03; destino correto: Baú de brinquedos.
3. **BOOK-03 — Caderno** (Livros): bloqueado por TOY-03; destino correto: Estante.

**Estado inicial:** BOOK-01, TOY-02 e CLOTH-03 estão disponíveis. Os outros seis itens ficam visualmente sugeridos, mas não selecionáveis até que seus bloqueadores sejam guardados.

## 11.4 Recipientes da fase

| ID | Elemento visual | Aceita | Contador inicial |
|---|---|---|---|
| BIN-BOOKS | Estante / caixa de livros | BOOK | 0/3 |
| BIN-TOYS | Baú de brinquedos | TOY | 0/3 |
| BIN-CLOTHES | Cesto de roupa | CLOTH | 0/3 |

Os três destinos devem ficar na parte inferior da tela ou em uma área fixa que não cubra os objetos do cenário. Os recipientes devem ter nome curto e ícone; cor pode ajudar, mas nunca deve ser o único indicador.

## 11.5 Fluxo tutorial

1. A fase abre com a frase: “Vamos arrumar o quarto!”.
2. Um destaque suave indica BOOK-01.
3. O jogador toca no livro.
4. A interface mantém o livro selecionado e destaca a estante como destino compatível.
5. O jogador toca na estante.
6. O livro anima até a estante; o contador muda para 1/3.
7. CLOTH-01 é revelado e recebe um brilho breve.
8. O jogador repete o processo com um destino diferente.
9. O tutorial deixa de interferir e o jogador conclui o restante livremente.
10. Ao guardar os nove itens, a fase mostra o quarto mais organizado e apresenta a tela de sucesso.

O tutorial deve poder ser ignorado em uma repetição da fase e não deve bloquear o jogador em uma sequência longa de caixas de diálogo.

## 11.6 Critérios de conclusão da fase

- Os nove itens foram guardados.
- Cada item foi aceito pelo destino correto.
- Não existem itens obrigatórios ainda bloqueados.
- Os três contadores mostram 3/3.
- O estado de conclusão é salvo localmente.

## 11.7 O que esta fase deve validar

- O jogador entende a sequência objeto → destino?
- Os recipientes são fáceis de distinguir?
- A seleção de objetos é confortável em uma tela pequena?
- A revelação de objetos cria curiosidade?
- O cenário é detalhado sem esconder excessivamente os itens?
- A animação de guardar é satisfatória e rápida?

# 12. UX, interface e fluxos

## 12.1 Princípios de interface

- A cena do ambiente é o elemento visual dominante.
- A interface deve explicar o objetivo, não competir com a arte.
- Os recipientes ficam em uma faixa inferior fixa ou área equivalente.
- Objetos selecionados recebem destaque claro.
- Contadores precisam ser legíveis sem exigir leitura prolongada.
- A interface não deve esconder os alvos.
- Botões importantes devem ter área de toque confortável.

## 12.2 Telas necessárias

### Tela inicial

- Logo/título provisório.
- Botão Continuar.
- Botão Jogar.
- Acesso a configurações.
- Fundo com detalhe de um ambiente.

### Seleção de modo

- Organizar.
- Encontrar.
- Modos futuros aparecem bloqueados ou não aparecem; não devem sugerir conteúdo inexistente.

### Seleção de ambiente/fase

- Ambientes desbloqueados.
- Progresso por ambiente.
- Indicação de fase atual.
- Acesso direto à última fase disponível.

### Tela de gameplay

- Cabeçalho: objetivo curto e progresso.
- Área principal: ambiente.
- Área inferior: recipientes/destinos, no modo Organizar.
- Lista de objetivos, no modo Encontrar.
- Botão de pausa.
- Botão de pista, quando habilitado.

### Pausa

- Continuar.
- Reiniciar fase.
- Configurações de áudio.
- Sair para seleção.

### Conclusão

- Feedback de sucesso.
- Objetivos concluídos.
- Progresso do ambiente.
- Próxima fase.
- Repetir.

## 12.3 Estados de interação

| Estado | Descrição | Entrada | Saída |
|---|---|---|---|
| Idle | Nenhum objeto selecionado | Início ou cancelamento | Toque em objeto acessível |
| ObjectSelected | Um objeto está selecionado | Toque válido em objeto | Escolha de destino, novo objeto ou cancelamento |
| Validating | Sistema verifica o destino | Toque em recipiente | Feedback correto ou incorreto |
| Storing | Animação de armazenamento | Destino correto | Item removido e cenário atualizado |
| Revealing | Atualização de bloqueadores | Item removido | Idle |
| Paused | Gameplay congelado | Botão de pausa ou interrupção do app | Continuar ou sair |
| LevelComplete | Todos os objetivos concluídos | Último item armazenado/encontrado | Próxima fase ou replay |

## 12.4 Fluxo de primeira sessão

1. Abrir o aplicativo.
2. Mostrar tela inicial sem solicitar cadastro.
3. Iniciar fase BED-001.
4. Apresentar uma única instrução curta.
5. Guiar a primeira seleção.
6. Guiar a escolha do recipiente.
7. Permitir que o jogador faça as próximas ações sozinho.
8. Concluir a fase e mostrar o progresso.
9. Oferecer a próxima fase.

## 12.5 Comportamento ao interromper o aplicativo

- O jogo deve salvar o progresso da fase e do ambiente em pontos seguros.
- Ao voltar, o jogador deve retomar a fase ou receber uma opção clara de continuar/reiniciar.
- Uma animação em andamento pode ser concluída ou revertida para um estado consistente.
- O progresso não pode ser salvo em um estado parcialmente inválido.

# 13. Direção de arte

## 13.1 Referência visual

A imagem enviada pelo proprietário do projeto representa a direção estética desejada. Características que devem orientar a arte:

- pixel art detalhada, com textura visível;
- ambiente acolhedor e vivido;
- iluminação interna quente, combinada com luz natural fria ou azulada;
- muitos objetos decorativos, livros, plantas, móveis e detalhes ambientais;
- profundidade criada por sobreposição, sombra e perspectiva oblíqua;
- composição que convida o jogador a observar o cenário;
- sensação de aconchego, nostalgia e descoberta.

A referência não representa uma grade isométrica rígida. A recomendação é uma perspectiva 3/4 isométrica-inspirada, adequada para quartos e interiores, com liberdade para posicionar móveis e objetos de forma natural.

## 13.2 Originalidade e propriedade intelectual

A referência visual contém elementos que remetem a personagens e obras conhecidas. O produto final deve utilizar personagens, pôsteres, silhuetas, nomes, ícones e cenários originais.

É permitido usar a imagem como referência de clima, densidade, técnica de pixel art e relação entre luz quente e luz natural. Não reproduzir personagens reconhecíveis, designs protegidos, logotipos, composição específica ou elementos que possam sugerir associação com uma franquia existente.

## 13.3 Linguagem visual

- Pixel art com resolução interna consistente.
- Paleta quente e terrosa para madeira, tecidos e luzes.
- Verdes naturais para plantas e detalhes externos.
- Azuis e cinzas suaves para sombras e luz da janela.
- Contraste suficiente entre objetos interativos e fundo.
- Pequenas animações de ambiente: luz, folhas, cortina, partículas de poeira, vapor ou brilho.

## 13.4 Cenários

Cada cômodo deve possuir:

- composição principal reconhecível;
- áreas de interesse visual;
- objetos decorativos não interativos;
- objetos interativos separados em camadas;
- zonas de profundidade;
- áreas de interface reservadas;
- pontos de entrada e saída visual para transições.

O cenário não deve ser uma única imagem achatada quando objetos interativos precisam ser removidos. O ambiente deve ser composto por fundo e camadas de objetos, para que seja possível retirar, revelar ou animar elementos sem redesenhar a cena inteira.

## 13.5 Objetos interativos

Cada objeto interativo precisa de:

- silhueta identificável em tamanho reduzido;
- área de toque maior que a própria parte visível quando necessário;
- estado normal;
- estado selecionado;
- estado bloqueado ou parcialmente oculto, se aplicável;
- animação de remoção/armazenamento;
- dados de categoria e destino;
- camada visual e regras de bloqueio.

Objetos decorativos podem ser muito detalhados. Objetos interativos precisam priorizar legibilidade sobre detalhe excessivo.

## 13.6 Interface sobre pixel art

- Usar painéis com contraste suficiente e bordas consistentes.
- Evitar fonte pixelada pequena em textos longos.
- Utilizar ícones e rótulos curtos nos recipientes.
- Evitar aplicar blur que prejudique a estética pixel art.
- Garantir escala adequada em diferentes densidades de tela.
- Não usar apenas cor para diferenciar categorias.

## 13.7 Animações

Animações prioritárias:

- seleção: elevação ou escala curta, outline e sombra;
- escolha correta: objeto se move até o recipiente;
- escolha incorreta: recipiente faz um movimento breve de rejeição;
- revelação: objeto inferior recebe brilho suave;
- conclusão: o ambiente mostra uma mudança visual perceptível;
- transição: troca de fase com movimento curto e sem atraso excessivo.

A duração deve ser curta o suficiente para não tornar a repetição cansativa. O jogador deve conseguir acelerar ou reduzir efeitos em configurações futuras.

# 14. Áudio, feedback e acessibilidade

## 14.1 Áudio

- Música ambiente calma, sem competir com o gameplay.
- Sons curtos para selecionar, guardar, rejeitar e encontrar.
- Som de conclusão positivo, mas não excessivamente chamativo.
- Controles separados para música e efeitos.
- O jogo deve continuar totalmente compreensível sem áudio.

## 14.2 Haptics

- Vibração curta opcional ao guardar objeto.
- Feedback de erro muito discreto ou desativável.
- Nenhuma vibração contínua.

## 14.3 Acessibilidade

- Texto legível em telas pequenas.
- Área de toque recomendada de pelo menos 48 dp para controles de interface.
- Diferenciação de categoria por ícone, forma e rótulo, não somente cor.
- Configuração para desligar música, efeitos e vibração.
- Redução de movimento para animações mais suaves ou simplificadas.
- Contraste adequado nos elementos de seleção.
- Não depender exclusivamente de pistas visuais muito sutis.
- Evitar tempo obrigatório nos modos padrão.

# 15. Conteúdo e ferramentas de criação de fases

## 15.1 Modelo conceitual de fase

Cada fase deve ser definível por dados, e não por lógica codificada individualmente. A estrutura de dados deverá descrever:

- ID e nome da fase;
- ambiente e modo;
- cenário e camadas visuais;
- objetos interativos;
- posição e escala de cada objeto;
- categoria;
- destino correto ou destinos permitidos;
- relações de bloqueio;
- estado inicial;
- objetivos e condições de vitória;
- tutorial ou instruções;
- parâmetros opcionais de desafio.

## 15.2 Modelo de objeto

Campos conceituais recomendados:

| Campo | Descrição |
|---|---|
| object_id | Identificador único |
| display_name | Nome localizado do objeto |
| category_id | Categoria lógica |
| sprite_id | Recurso visual |
| position | Posição no cenário |
| scale / rotation | Transformação visual |
| z_index / layer | Ordem de desenho |
| tap_area | Área de interação |
| blockers | Objetos que impedem seleção |
| valid_destination_ids | Destinos aceitos |
| state | Oculto, bloqueado, acessível, selecionado, armazenado ou encontrado |

## 15.3 Modelo de recipiente

Campos conceituais:

- destination_id;
- nome localizado;
- ícone e sprite;
- categorias aceitas;
- capacidade ou slots, se a fase usar essa regra;
- contador de progresso;
- estado visual normal, compatível, selecionado ou rejeitando.

## 15.4 Reutilização de assets

Um mesmo livro, brinquedo ou peça de roupa poderá aparecer em mais de uma fase. A criação de uma nova fase deve exigir principalmente posicionar objetos, configurar bloqueios e definir objetivos, não criar toda a lógica novamente.

## 15.5 Validação de fase

Cada fase precisa passar por validações automáticas ou checklist:

- existe pelo menos uma ação inicial possível;
- todo objeto obrigatório pode ser alcançado;
- todo objeto obrigatório possui destino válido;
- não há bloqueio circular sem solução;
- a condição de vitória é alcançável;
- não há objeto obrigatório fora da área visível ou tocável;
- recipientes e contadores correspondem aos objetivos.

# 16. Requisitos funcionais

Prioridades: **P0** = indispensável para o primeiro protótipo; **P1** = necessário para MVP expandido; **P2** = pós-MVP.

### Inicialização e navegação

- **FR-001 (P0):** o aplicativo deve abrir diretamente na tela inicial ou na opção de continuar uma sessão anterior.
- **FR-002 (P0):** o jogador deve conseguir iniciar a primeira fase sem criar conta.
- **FR-003 (P1):** o jogador deve conseguir selecionar entre os modos Organizar e Encontrar quando ambos estiverem disponíveis.
- **FR-004 (P1):** o jogador deve conseguir visualizar ambientes e fases desbloqueadas.

### Seleção e organização

- **FR-010 (P0):** o jogador deve conseguir selecionar objetos interativos acessíveis por toque.
- **FR-011 (P0):** objetos bloqueados não devem aceitar seleção.
- **FR-012 (P0):** um objeto selecionado deve apresentar feedback visual inequívoco.
- **FR-013 (P0):** o jogador deve conseguir escolher um recipiente tocando nele depois de selecionar um objeto.
- **FR-014 (P0):** o sistema deve validar a compatibilidade entre objeto e recipiente.
- **FR-015 (P0):** se o destino for correto, o sistema deve animar o objeto até o recipiente e removê-lo do cenário.
- **FR-016 (P0):** se o destino for incorreto, o sistema deve rejeitar a ação sem encerrar a fase no modo padrão.
- **FR-017 (P0):** o sistema deve atualizar contadores e objetivos após uma organização válida.
- **FR-018 (P0):** remover um objeto deve atualizar o estado dos objetos que ele bloqueava.
- **FR-019 (P0):** o jogador deve conseguir cancelar a seleção atual.
- **FR-020 (P0):** a fase deve ser concluída quando todos os objetos obrigatórios forem guardados.
- **FR-021 (P1):** o jogador deve conseguir reiniciar a fase.
- **FR-022 (P1):** o jogador deve conseguir usar uma pista para destacar um objeto acessível.

### Encontrar objetos

- **FR-030 (P1):** o sistema deve apresentar uma lista de objetos a encontrar.
- **FR-031 (P1):** tocar em um objeto-alvo deve marcá-lo como encontrado.
- **FR-032 (P1):** o sistema deve atualizar a lista visual de objetivos.
- **FR-033 (P1):** a fase deve ser concluída quando todos os alvos forem encontrados.
- **FR-034 (P1):** o jogador deve poder solicitar uma pista de região.

### Persistência e configurações

- **FR-040 (P0):** o sistema deve salvar o progresso local da fase em estado consistente.
- **FR-041 (P0):** o jogo deve permitir retomar o progresso após fechamento inesperado ou troca de aplicativo.
- **FR-042 (P1):** o jogador deve controlar música e efeitos sonoros separadamente.
- **FR-043 (P1):** o jogador deve conseguir reiniciar ou sair de uma fase por meio de uma tela de pausa.
- **FR-044 (P2):** o jogador deve poder escolher configurações de redução de movimento e haptics.

### Progressão e operação

- **FR-050 (P1):** o jogo deve liberar a próxima fase após a conclusão da fase atual.
- **FR-051 (P1):** o jogo deve registrar progresso por ambiente.
- **FR-052 (P2):** o jogo poderá oferecer recompensas cosméticas e personalização.
- **FR-053 (P2):** o jogo poderá oferecer desafios diários assíncronos.

# 17. Requisitos não funcionais

## 17.1 Performance

- O objetivo de experiência é manter animações fluidas em dispositivos Android de entrada e intermediários compatíveis.
- Alvo de desempenho: 60 FPS quando viável; quedas breves não podem impedir seleção ou leitura dos objetos.
- A cena não deve criar um número excessivo de nós ou efeitos simultâneos sem necessidade.
- Transições devem ser curtas e não bloquear a entrada por tempo excessivo.

## 17.2 Compatibilidade

- Android é a plataforma inicial.
- O layout deve responder a diferentes proporções de tela e áreas seguras.
- O projeto deve testar pelo menos um dispositivo de entrada e um intermediário antes de uma versão pública.
- Versão mínima do Android e matriz exata de dispositivos serão definidas na etapa de build, considerando o Godot e os requisitos de publicação vigentes.

## 17.3 Confiabilidade

- Progresso não pode ser corrompido por interrupção durante animação.
- O app deve tratar pausa, retomada e perda de foco.
- A fase deve sempre ter uma rota de conclusão validada.
- A lógica de validação não deve depender apenas da posição visual do sprite.

## 17.4 Privacidade e segurança

- O MVP não exige cadastro, e-mail, localização ou contatos.
- O progresso pode ser armazenado localmente.
- Não coletar dados pessoais desnecessários.
- Analytics remoto, se adotado, deve ser documentado e seguir regras de consentimento e privacidade aplicáveis.
- Integração de anúncios e compras não faz parte do primeiro protótipo.

## 17.5 Manutenibilidade

- Lógica de jogo, dados de fase, interface e recursos visuais devem ser separados.
- Novas fases devem ser adicionadas sem duplicar lógica central.
- IDs de objeto, categoria, destino e fase devem ser estáveis.
- A configuração de fases precisa ser legível e validável.

# 18. Dados, métricas e analytics

No protótipo local, métricas podem ser registradas em log. Um serviço remoto só deve ser considerado quando houver necessidade real de playtest ampliado ou publicação.

## 18.1 Eventos sugeridos

| Evento | Quando ocorre | Propriedades úteis |
|---|---|---|
| session_started | Início de sessão | app_version, platform |
| level_started | Início de fase | level_id, mode_id |
| tutorial_step_completed | Etapa do tutorial concluída | step_id |
| object_selected | Objeto selecionado | object_id, category_id |
| destination_selected | Recipiente escolhido | destination_id |
| object_stored | Objeto guardado | object_id, destination_id, correct |
| destination_rejected | Destino incorreto | object_id, attempted_destination_id |
| object_revealed | Objeto ficou acessível | object_id |
| hint_used | Pista utilizada | hint_type |
| level_completed | Fase concluída | level_id, duration, mistakes |
| level_restarted | Fase reiniciada | level_id, reason |
| level_exited | Jogador saiu da fase | level_id, progress |

## 18.2 Métricas de produto

- Taxa de conclusão do tutorial.
- Taxa de conclusão da primeira fase.
- Tempo mediano por fase.
- Quantidade de tentativas de destino incorreto.
- Quantidade de cancelamentos de seleção.
- Uso de pistas.
- Taxa de reinício.
- Retenção D1 e D7 em teste com usuários suficientes.
- Número de fases por sessão.

## 18.3 Como interpretar os dados

- Muitos erros no mesmo item podem indicar classificação pouco clara.
- Cancelamentos frequentes podem indicar seleção acidental ou destino pouco visível.
- Saída logo após o tutorial pode indicar que a promessa do jogo não está clara.
- Tempo muito baixo pode significar que o desafio é trivial; tempo muito alto pode indicar fricção visual.
- Retenção baixa não deve ser atribuída automaticamente à falta de recompensas: primeiro verificar se o loop principal é divertido.

# 19. Monetização e operação

## 19.1 Princípio

A monetização deve preservar a experiência acolhedora. Não criar frustração artificial para vender pistas ou movimentos.

## 19.2 Opções pós-validação

- Anúncio recompensado para uma pista opcional.
- Compra única para remover anúncios intersticiais, caso estes sejam introduzidos.
- Itens cosméticos para personalizar ambientes.
- Pacotes de ambientes ou conteúdos extras.

## 19.3 Fora do MVP

- Anúncios intersticiais frequentes.
- Compra de energia ou vidas.
- Várias moedas virtuais.
- Loja complexa.
- Gacha, caixas aleatórias pagas ou mecânicas de pressão.
- Assinatura.

## 19.4 Operação de conteúdo

O jogo deverá conseguir receber novas fases sem exigir alteração da lógica principal. Atualizações de conteúdo podem adicionar novos ambientes, objetos, recipientes e regras configuráveis.

# 20. Escopo do MVP e roadmap

## 20.1 Protótipo de gameplay — primeiro marco

**Objetivo:** comprovar que selecionar um objeto e escolher seu destino é claro e satisfatório.

Inclui:

- uma cena de quarto simplificada;
- nove objetos interativos;
- três categorias;
- três recipientes;
- seleção por toque;
- escolha de destino por toque;
- validação correta/incorreta;
- revelação de objetos bloqueados;
- conclusão da fase;
- formas visuais provisórias, sem arte final.

Não inclui:

- tela de loja;
- anúncios;
- backend;
- cadastro;
- multiplayer;
- dezenas de fases;
- animações elaboradas;
- modo combinado.

## 20.2 MVP jogável

Após validação do protótipo:

- 10 a 15 fases do modo Organizar;
- 1 ambiente completo (quarto);
- tutorial curto;
- tela inicial e fluxo de pausa/conclusão;
- salvamento local;
- arte consistente para os objetos e recipientes;
- áudio básico;
- interface adaptada ao Android;
- teste em dispositivos reais.

## 20.3 MVP expandido

- 5 a 10 fases do modo Encontrar;
- reutilização do quarto com objetivos diferentes;
- sistema simples de pistas;
- progresso por modo;
- localização pt-BR e estrutura pronta para inglês.

## 20.4 Pós-MVP

- novos ambientes;
- modo Combinado;
- modo Zen;
- modo Desafio;
- decoração e personalização;
- desafios diários;
- monetização opcional;
- avaliação de lançamento para iOS.

## 20.5 Critérios para avançar de etapa

Não avançar para produção ampla de conteúdo até que:

1. jogadores entendam a seleção de objeto e destino sem ajuda externa;
2. os principais alvos sejam tocáveis sem frustração;
3. a primeira fase seja concluída por uma proporção satisfatória dos testadores;
4. haja sinais de que jogadores querem tentar outra fase;
5. o cenário mantenha legibilidade mesmo com arte detalhada.

# 21. Plano de validação

## 21.1 Teste interno de regras

- Verificar todas as combinações corretas e incorretas.
- Verificar cancelamento e nova seleção.
- Verificar desbloqueio de itens inferiores.
- Verificar salvamento durante e depois de animações.
- Verificar conclusão e reinício.

## 21.2 Teste de usabilidade

Recrutar de 5 a 10 pessoas que não participaram do desenvolvimento para a primeira rodada qualitativa.

Observar sem explicar:

- se entendem que primeiro devem tocar no objeto;
- se percebem que precisam escolher um recipiente;
- se entendem por que um destino rejeitou um objeto;
- se encontram os objetos revelados;
- se sabem o que fazer depois de concluir uma categoria.

Registrar pontos de hesitação, toques errados e perguntas feitas espontaneamente.

## 21.3 Teste de direção visual

Produzir um mockup do quarto em portrait e landscape, usando o mesmo conjunto de objetos. Comparar:

- tamanho real dos alvos;
- quantidade de cenário visível;
- sobreposição entre UI e arte;
- clareza de profundidade;
- facilidade de localizar objetos;
- personalidade visual.

## 21.4 Teste de retenção inicial

Depois que houver uma versão com conteúdo suficiente, convidar um grupo pequeno a jogar por vários dias. Medir retorno e progressão, mas interpretar os resultados com cautela por causa do tamanho da amostra.

# 22. Riscos e mitigação

| Risco | Consequência | Mitigação |
|---|---|---|
| Cenário muito detalhado | Jogador não distingue itens interativos | Contraste, outline, área de toque maior e testes de legibilidade |
| Alvos pequenos | Toques errados | Hitboxes generosas e layout testado em aparelhos reais |
| Regras de destino ambíguas | Frustração | Um destino correto por objeto no início; ícones e rótulos |
| Loop simples demais | Baixa retenção | Progressão gradual de bloqueios, variedade de objetos e modos |
| Loop complexo demais | Tutorial longo e abandono | Introduzir uma regra por vez |
| Excesso de conteúdo manual | Projeto inviável para solo dev | Dados de fase reutilizáveis e biblioteca de assets modular |
| Escopo crescente | Atraso e protótipo nunca termina | Prioridades P0/P1/P2 e revisão de escopo a cada marco |
| Referência visual com IP de terceiros | Risco legal e de identidade | Criar assets e personagens originais |
| Orientação inadequada | Cenário perde qualidade no celular | Validar portrait e landscape antes da arte final |
| Performance em dispositivos modestos | Queda de FPS e input atrasado | Limitar efeitos, otimizar sprites e testar em hardware real |

# 23. Questões em aberto

Estas questões precisam ser respondidas durante o protótipo. Não são bloqueios para o PRD, mas decisões que não devem ser presumidas como definitivas.

1. **Orientação:** portrait ou landscape oferece a melhor relação entre cenário detalhado e facilidade de toque?
2. **Seleção:** toque no objeto seguido de toque no recipiente é mais claro do que arrastar e soltar? A hipótese inicial é dois toques.
3. **Recipientes:** devem aparecer como botões ilustrados na parte inferior ou como objetos físicos dentro do próprio quarto?
4. **Erro:** no modo padrão, rejeitar um destino incorreto sem penalidade é suficiente ou precisamos de um número limitado de erros em algumas fases?
5. **Bloqueios:** todos os itens ocultos devem estar sob outros objetos interativos ou alguns podem estar apenas parcialmente escondidos na arte?
6. **Progressão visual:** o quarto muda em tempo real durante a fase ou somente após a conclusão?
7. **Modo Encontrar:** deve existir já no primeiro MVP expandido ou somente depois de validar Organizar?
8. **Identidade de marca:** “Arruma Aí” será mantido após uma pesquisa de disponibilidade de nome e domínio?
9. **Idioma de lançamento:** pt-BR primeiro ou pt-BR e inglês desde a primeira versão pública?
10. **Monetização:** só definir depois de comprovar que jogadores retornam voluntariamente.

# 24. Glossário

| Termo | Significado neste documento |
|---|---|
| Ambiente / Room | Cenário temático, como quarto ou cozinha |
| Fase / Level | Desafio individual com objetivos e condição de conclusão |
| Objeto interativo | Item que pode ser selecionado pelo jogador |
| Objeto decorativo | Item visual sem interação de gameplay |
| Bloqueador | Objeto ou condição que impede selecionar outro objeto |
| Recipiente / Destino | Local onde o objeto deve ser guardado |
| Organizar | Modo em que o jogador seleciona objetos e seus destinos |
| Encontrar | Modo em que o jogador localiza objetos de uma lista |
| 3/4 isométrica-inspirada | Perspectiva oblíqua com sensação de profundidade, sem exigir grade isométrica rígida |
| MVP | Menor versão do produto capaz de validar a experiência principal |
| D1 / D7 | Retenção de jogadores no dia seguinte / após sete dias |

---

## Resumo da decisão de produto

O Arruma Aí será um jogo mobile casual de organização e descoberta em ambientes detalhados de pixel art. O modo principal permitirá ao jogador **selecionar um objeto e escolher explicitamente o recipiente onde deseja guardá-lo**. Remover objetos poderá revelar novos itens e transformar visualmente o ambiente. O modo Encontrar oferecerá uma experiência complementar baseada em localizar objetos em cenários cheios de detalhes.

A primeira entrega deve validar uma fase de quarto com nove objetos, três categorias e três destinos. A arte final, os modos adicionais, a monetização e a expansão para outros ambientes só devem avançar depois de observar jogadores reais usando o protótipo.

**Status final deste documento: pronto para revisão de produto e game design. Nenhuma implementação adicional está autorizada por este PRD até que as decisões em aberto sejam revisadas.**
