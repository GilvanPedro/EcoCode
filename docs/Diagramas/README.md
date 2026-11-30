# Diagramas do Echoes

Esta pasta reúne os diagramas UML pedidos em Design de Software. Todos estão em
[Mermaid](https://mermaid.js.org/), escritos dentro de arquivos `.md`. O GitHub, o VS Code (com a
extensão *Markdown Preview Mermaid Support*) e o IntelliJ (com o plugin *Mermaid*) já mostram o
desenho direto ao abrir o arquivo. Para ver ou exportar como imagem, é só colar o bloco
` ```mermaid ` no [Mermaid Live Editor](https://mermaid.live).

A pasta `imagens/` tem cada diagrama já exportado em PNG, para colar no Word ou no PDF da
documentação técnica sem precisar de nenhum programa. O nome de cada imagem segue o do arquivo
`.md` (quando um arquivo tem mais de um diagrama, ganha `-1`, `-2`, `-3` na ordem em que aparecem).

Os nomes de classes, métodos, rotas e status que aparecem nos diagramas são os do código atual.
A ideia é que qualquer pessoa do grupo consiga apontar um retângulo do diagrama e abrir o arquivo
correspondente no projeto.

## O que tem aqui

| Arquivo | Diagrama | Responde a pergunta |
| --- | --- | --- |
| [01-casos-de-uso.md](01-casos-de-uso.md) | Casos de uso | Quem usa o sistema e o que cada um pode fazer? |
| [02-atividades-solicitacao-descarte.md](02-atividades-solicitacao-descarte.md) | Atividades | Quais passos acontecem num pedido de descarte, do começo ao fim? |
| [03-sequencia-solicitacao-descarte.md](03-sequencia-solicitacao-descarte.md) | Sequência | Quais classes conversam entre si nesse pedido, e em que ordem? |
| [04-classes.md](04-classes.md) | Classes | Como o código está organizado? |
| [05-implantacao.md](05-implantacao.md) | Implantação | Onde cada parte roda, e como colocar para funcionar? |
| [06-estados.md](06-estados.md) | Estados (extra) | Por quais status passam a solicitação e o resíduo? |

O enunciado do PI pede casos de uso, atividades, sequência, classes e implantação, e exige que os de
atividades e sequência mostrem o fluxo de solicitação de descarte. O de estados não é obrigatório,
mas entrou porque explica as regras RN04, RN12, RN13 e RN15 melhor que qualquer texto.

## Cada diagrama em poucas palavras

### 1. Casos de uso

É o mapa de "quem faz o quê". Tem quatro atores: **Visitante** (ainda sem login), **Usuário**,
**Funcionário** e **Gerente**. Cada cargo herda o que o de baixo faz, então o gerente também pode
pedir descarte, por exemplo. São 22 casos de uso, cada um ligado ao seu RF e às suas RNs numa tabela
logo abaixo do desenho.

Use na apresentação para mostrar o escopo do sistema em um slide só.

### 2. Atividades: solicitação de descarte

É o fluxograma do pedido, dividido em três raias: o que o **usuário** faz, o que o **sistema** faz e
o que a **equipe de coleta** faz. Mostra os pontos de decisão (sessão válida? resíduo disponível?
ainda está pendente?) e os dois finais possíveis: pedido concluído ou cancelado.

Use quando precisar explicar o fluxo para quem não é da área.

### 3. Sequência: solicitação de descarte

Mesma história do diagrama de atividades, só que olhando por dentro do código. Está em três partes:

1. Abrir a tela (o front busca os resíduos e o ponto mais próximo ao mesmo tempo).
2. Enviar o pedido, com os dois casos de rejeição (resíduo de outra pessoa, RN14, e resíduo que já
   está em solicitação, RN13) e o caso de sucesso, mostrando a transação no banco.
3. Acompanhar a posição na fila e o funcionário pegando e concluindo a coleta.

Use para responder "como o seu código garante essa regra?". Dá para seguir as setas abrindo os
arquivos `EcoCodeController`, `GerenciarSolicitacoesService` e `Solicitacao`.

### 4. Classes

São três diagramas, porque um só com tudo ficaria ilegível:

- **Domínio**: `Usuario`, `Residuo`, `Solicitacao`, `PontoColeta`, `RegistroLog`, `Sessao` e os
  enums. Mostra que as ligações são feitas por id, igual às chaves estrangeiras do banco.
- **Camadas**: Controller, Services, Repositories e Persistência. Mostra que cada camada só fala com
  a de baixo e que o banco fica escondido atrás da interface `Persistencia<T>`.
- **Estruturas de dados e utilitários**: onde ficam a fila (pedidos), a pilha (log), a AVL (índice
  dos resíduos) e o grafo com o Dijkstra (ponto mais próximo). É a ponte com a matéria de Estrutura
  de Dados.

### 5. Implantação

Mostra as três "máquinas": o **navegador** do usuário, o **servidor de aplicação** (Java 25 com
Spring Boot na porta 8080) e o **servidor MySQL** (porta 3306), com o que passa entre elas (HTTP com
JSON e cookie de sessão, JDBC com transação). Logo abaixo estão as instruções para configurar,
executar e demonstrar o projeto, que o enunciado também pede junto com esse diagrama.

### 6. Estados (extra)

Dois desenhos pequenos: o ciclo de vida da **solicitação** (Pendente, Em rota, Concluída, Cancelada)
e o do **resíduo** (Disponível, Em solicitação, Descartado). Deixa claro quem pode cancelar em cada
momento e por que um resíduo não entra em dois pedidos ao mesmo tempo.

## Como os diagramas se ligam aos outros documentos

| Diagrama | Onde mais aparece |
| --- | --- |
| Casos de uso | `Requisitos.md` (RF01 a RF10, RN01 a RN18) e histórias de usuário |
| Atividades e sequência | `Testes.md` (cenários de sucesso e de rejeição do fluxo de solicitação) |
| Classes | ADRs de arquitetura (camadas, `Instanciador`, AVL, fila, pilha, grafo, persistência no banco) |
| Implantação | `README.md` do projeto (como executar) e `design.md` |
| Estados | RN04, RN12, RN13 e RN15 |

## Pontos de atenção encontrados ao desenhar

Ao comparar os diagramas com o código, apareceram três funções que existem no back-end mas ainda não
têm tela no site:

- **Cadastrar usuário já com cargo** (`cadastroGerente`): só funciona pela tela de terminal.
- **Remover usuário** (`GerenciarUsuariosService.remover`): não tem rota na API.
- **Excluir ponto de coleta** (`GerenciarPontoColetaService.excluir`): não tem rota
  `DELETE /api/pontos/{id}`.

Os casos de uso continuam no diagrama porque fazem parte dos requisitos (RF01 e RF03) e estão
implementados no service. Se der tempo, vale criar as rotas; se não, basta citar isso na
apresentação.
