# Design de Software do Echoes

> Documentação técnica do projeto: do problema e de quem sofre com ele até o sistema rodando,
> com as decisões que levaram até aqui.

| | |
|---|---|
| **Projeto** | Echoes, Projeto Integrador (Grupo 05) |
| **Empresa** | ECHOES Ecopontos |
| **Equipe** | Gilvan Pedro, Sidney Emanuel, Guilherme Scarcela, João Paulo e Dários Suess |
| **Última atualização** | 02/12/2026 |
| **Entrega** | 05/12/2026 |

## Sumário

**Parte I: problema, requisitos e modelagem**

1. [O problema](#1-o-problema)
2. [Quem usa o Echoes](#2-quem-usa-o-echoes)
3. [Escopo](#3-escopo)
4. [Requisitos e histórias de usuário](#4-requisitos-e-histórias-de-usuário)
5. [Modelagem UML](#5-modelagem-uml)

**Parte II: design, validação e implantação**

6. [Arquitetura](#6-arquitetura)
7. [Principais decisões de design](#7-principais-decisões-de-design)
8. [Demonstração do fluxo funcional](#8-demonstração-do-fluxo-funcional)
9. [Testes do fluxo principal](#9-testes-do-fluxo-principal)
10. [Implantação](#10-implantação)
11. [Proteção de dados e LGPD](#11-proteção-de-dados-e-lgpd)
12. [Limitações e próximos passos](#12-limitações-e-próximos-passos)
13. [Referências](#13-referências)

---

# Parte I: problema, requisitos e modelagem

## 1. O problema

Todo mundo tem uma gaveta com um celular velho, um carregador que não serve mais ou um saco de
pilhas usadas. Esse material não pode ir para o lixo comum: pilhas e baterias têm metais pesados,
e placas de circuito soltam substâncias tóxicas no solo e na água. Em Goiânia, a Comurg mantém
ecopontos que recebem eletroeletrônicos, mas quase ninguém sabe disso.

Para medir o tamanho do problema, o grupo fez uma pesquisa pelo Google Forms com **53 pessoas**.
Os gráficos originais estão em [`pesquisa/`](pesquisa/).

| Pergunta | Resposta que mais apareceu |
| --- | --- |
| Você sabe onde fica um ponto de coleta que recebe eletrônicos na sua região? | **67,9% não sabem**. Só 20,8% sabem e já usaram |
| Se precisasse descartar um eletrônico hoje, saberia onde levá-lo? | **60,4% não sabem onde levar**, e outros 7,5% têm um lugar em mente mas não sabem se ele aceita o item |
| O que você fez com o último eletrônico que deixou de usar? | **32,1% guardaram em casa** e **18,9% jogaram no lixo comum**. Só 11,3% levaram a um ecoponto |

O retrato é claro: o problema não é falta de vontade, é falta de informação e de praticidade. A
pessoa até quer descartar certo, mas não sabe onde, não sabe se o lugar aceita e acaba deixando
na gaveta ou no lixo.

A pesquisa também mostrou **como** as pessoas gostariam de resolver:

| Pergunta | O que as pessoas preferem | O que isso virou no Echoes |
| --- | --- | --- |
| Como preferiria descartar seus eletrônicos? | 39,6% levar a um ponto sem agendar; **32,1% pedir retirada em casa** | Ponto de coleta mais próximo (HU05) **e** pedido de retirada atendido pela fila (HU06 e HU08) |
| Como preferiria identificar o item? | **49,1% escolher numa lista com exemplos**; 20,8% digitar o nome | Cadastro do resíduo por categoria, numa lista (HU03) |
| O que gostaria de consultar antes de ir ao ponto? | **73,6% endereço**, 62,3% tipos aceitos, 56,6% horários, 45,3% como preparar o item | Endereço do ponto mais próximo (HU05) e guia "como preparar" na página Sobre (HU11) |
| Em que situação criaria uma conta? | **56,6% preferem usar sem conta**; 24,5% criariam para pedir retirada | A página Sobre abre sem conta; consultar pontos sem conta ficou como melhoria (seção 12) |

Nas respostas abertas ("o que mais ajudaria você?", 22 respostas), as frases que mais se
repetiram foram "ter um local", "um ponto de coleta próximo", "mais divulgação" e "informação
mais precisa". Uma pessoa descreveu quase exatamente o Echoes: *"um aplicativo com indicação do
lugar mais próximo da sua residência ou do seu trabalho"*.

## 2. Quem usa o Echoes

O sistema tem três cargos, mais quem ainda não entrou:

| Quem | O que precisa | Persona nas histórias |
| --- | --- | --- |
| **Visitante** | Entender o que é o Echoes e como descartar certo antes de criar conta | Antônio, antes de ter conta |
| **Usuário** | Cadastrar o que quer descartar, descobrir o ponto mais perto, pedir a retirada e acompanhar | Mariana (estudante), Antônio (aposentado) e Rafael (trabalha o dia todo) |
| **Funcionário** | Atender os pedidos na ordem em que chegaram | Lucas |
| **Gerente** | Cuidar dos ecopontos, da equipe e saber quem fez cada ação | Helena |

Os cargos são em escada: o funcionário também é usuário, e o gerente também é funcionário. Só o
gerente muda cargos, e ninguém muda o próprio ([ADR-053](ADRs/ADR-053.md)). O primeiro gerente
é criado direto no banco.

As personas completas estão em [`HistoriasUsuario.md`](HistoriasUsuario.md#as-pessoas).

## 3. Escopo

**Dentro do escopo**

- Conta com login, sessão de 30 dias e três cargos.
- Cadastro do resíduo por categoria, com código gerado pelo sistema.
- Os 5 ecopontos da Comurg que recebem eletrônicos e o cálculo do ponto mais próximo pelo bairro,
  usando um grafo de 19 bairros de Goiânia com distâncias reais de carro.
- Pedido de descarte, fila de coletas por ordem de chegada e acompanhamento pelo usuário.
- Log das ações importantes, que ninguém altera.
- Página Sobre com Missão, Visão, Valores e um guia de como preparar o eletrônico.

**Fora do escopo (por decisão do grupo)**

- Mapa, GPS ou rota do caminhão. O "mais próximo" é por bairro, não por endereço exato.
- Agendamento de dia e horário. A pesquisa mostrou que só 7,5% querem marcar horário.
- Pagamento pelo material, foto do item e aplicativo de celular nativo. O site funciona no
  navegador do celular.
- Endereço completo e telefone de quem pede a retirada. Hoje o pedido leva o bairro; numa
  operação real seria preciso o endereço (ver seções 11 e 12).
- Modo offline ([ADR-065](ADRs/ADR-065.md)).

## 4. Requisitos e histórias de usuário

Os requisitos estão em [`Requisitos.md`](Requisitos.md): 10 funcionais (RF01 a RF10), 5 não
funcionais (RNF01 a RNF05) e 18 regras de negócio (RN01 a RN18).

As histórias de usuário estão em [`HistoriasUsuario.md`](HistoriasUsuario.md): são 11 (HU01 a
HU11, a mesma numeração do Quadro 6 do PDF), cada uma com critérios de aceitação no formato
Dado / Quando / Então, as regras de negócio que ela cumpre, a tela e os testes. O fluxo principal pedido no PI fica nas histórias:

| Etapa do fluxo principal | História | Requisito |
| --- | --- | --- |
| Cadastro e classificação do resíduo | HU03 | RF02 |
| Consulta do ponto de coleta | HU05 | RF03, RF04 |
| Registro da solicitação | HU06 | RF05 |
| Acompanhamento da situação | HU07 (e HU08, do lado da equipe) | RF06, RF07 |

## 5. Modelagem UML

Os diagramas estão em [`Diagramas/`](Diagramas/README.md), escritos em Mermaid
([ADR-102](ADRs/ADR-102.md)), com os PNG em [`Diagramas/imagens/`](Diagramas/imagens/).

| Diagrama | O que mostra |
| --- | --- |
| [Casos de uso](Diagramas/01-casos-de-uso.md) | 4 atores e 22 casos de uso, cada um ligado ao RF e às RN |
| [Atividades](Diagramas/02-atividades-solicitacao-descarte.md) | O fluxo da solicitação de descarte, em raias (usuário, sistema e equipe) |
| [Sequência](Diagramas/03-sequencia-solicitacao-descarte.md) | As classes conversando na solicitação, com as rejeições (RN13 e RN14) e a transação |
| [Classes](Diagramas/04-classes.md) | Domínio, camadas e estruturas de dados |
| [Implantação](Diagramas/05-implantacao.md) | Navegador, servidor Spring e MySQL, com o passo a passo para rodar |
| [Estados](Diagramas/06-estados.md) (extra) | O ciclo de vida da solicitação e do resíduo |

Os diagramas de atividades e de sequência representam o fluxo de solicitação de descarte, como
o enunciado pede.

---

# Parte II: design, validação e implantação

## 6. Arquitetura

O Echoes é um sistema web em camadas. O navegador mostra páginas HTML que conversam com o
servidor por uma API REST; o servidor aplica as regras e guarda tudo num banco MySQL.

```text
Navegador (HTML + CSS + JS)
        │  HTTP + JSON, cookie de sessão
        ▼
EcoCodeController  (/api)          ← porta de entrada do site
        │
        ▼
Services            ← regras de negócio e permissões
        │
        ▼
Repositories        ← dados em memória (AVL, fila, pilha, Map) + gravação
        │
        ▼
Persistência        ← interface Persistencia<T> com JDBC
        │  JDBC, com transação
        ▼
MySQL (banco Echoes, 6 tabelas)
```

Existe uma segunda porta de entrada, o menu de terminal (`Main`), que usa os mesmos services e o
mesmo banco. Ela nasceu antes do site e continua como plano B para a demonstração.

### Responsabilidades de cada parte

| Componente | Onde fica | Responsabilidade |
| --- | --- | --- |
| Páginas | `resources/frontend_ecocode/html`, `css`, `javascript` | Mostrar as telas e chamar a API. O `api.js` concentra a chamada, os avisos e as confirmações. Não guarda dado nenhum |
| `EcoCodeController` | `Controller/` | Receber a requisição, descobrir quem está logado pelo cookie, abrir a transação, chamar o service e transformar erro em código HTTP (400, 401, 403). Não tem regra de negócio |
| `Instanciador` | raiz do pacote | Criar uma única instância de cada service e repository e ligar um ao outro pelo construtor |
| Services | `Service/` | As regras: quem pode fazer o quê, CPF e e-mail únicos, código do resíduo, fila de pedidos, ponto mais próximo, registro no log |
| Entidades | `Domain/Entities` | Validar os próprios dados. A `Solicitacao` também valida as próprias mudanças de status |
| Repositories | `Repository/` | Guardar os dados em memória para as buscas e mandar gravar no banco a cada mudança |
| Estruturas de dados | `Estrutura/` | `ArvoreAVL` (resíduos por código), `FilaEncadeada` (pedidos pendentes), `PilhaEncadeada` (log), `Grafo` e `Dijkstra` (ponto mais próximo). Feitas pelo grupo, sem coleções prontas |
| Persistência | `Persistency/Banco` | Uma classe por tabela, todas com a mesma interface `Persistencia<T>`. A `ConexaoBanco` lê o acesso do `.env` e controla a transação |
| Banco | MySQL 8 | Guardar tudo de forma permanente, com chaves estrangeiras e `CHECK` nos valores de status e cargo |

### O caminho de uma requisição

Um exemplo, o pedido de descarte (detalhado no [diagrama de sequência](Diagramas/03-sequencia-solicitacao-descarte.md)):

1. A página manda `POST /api/pedidos` com o id do resíduo.
2. O controller lê o cookie, busca a sessão na tabela `sessoes` e descobre que é a Mariana.
3. O controller abre uma transação e chama `GerenciarSolicitacoesService.solicitar(mariana, id)`.
4. O service confere se o resíduo é dela e se está Disponível. Se não, lança uma exceção, a
   transação é desfeita e a página mostra o aviso de erro.
5. Se está tudo certo, a solicitação nasce Pendente, o resíduo vira Em solicitação, os dois são
   gravados e o pedido entra no fim da fila.
6. A transação é confirmada e a página mostra "Solicitação registrada".

## 7. Principais decisões de design

São 106 decisões registradas em ADRs ([índice](ADR.md)). As que mais definem o sistema:

| Decisão | Por quê | ADR |
| --- | --- | --- |
| Separar em camadas (tela, service, repository, domínio) | Cada parte tem um trabalho só; dá para trocar a tela (terminal ou site) sem mexer na regra | [010](ADRs/ADR-010.md) |
| Montar tudo no `Instanciador`, com injeção pelo construtor | Todo o sistema usa os mesmos dados em memória, sem cópias perdidas de repository | [058](ADRs/ADR-058.md) |
| Passar o usuário logado para os métodos com permissão | O service decide sozinho se a pessoa pode, em vez de confiar na tela | [083](ADRs/ADR-083.md) |
| Validar a troca de status dentro da `Solicitacao` | Nenhuma outra classe consegue pular de Pendente para Concluída | [063](ADRs/ADR-063.md) |
| Fila encadeada para os pedidos pendentes | Quem pediu primeiro é atendido primeiro (FIFO) | [062](ADRs/ADR-062.md), [064](ADRs/ADR-064.md) |
| Dijkstra sobre um grafo de 19 bairros, com distâncias de carro do Google Maps | O ponto mais próximo considera o caminho real pelas ruas, não a linha reta | [075](ADRs/ADR-075.md), [077](ADRs/ADR-077.md), [070](ADRs/ADR-070.md) |
| `ArvoreAVL` como índice dos resíduos | Busca pelo código em O(log n), mesmo com muitos resíduos | [078](ADRs/ADR-078.md) |
| Log imutável numa pilha | O mais recente fica no topo e ninguém altera um registro | [080](ADRs/ADR-080.md), [088](ADRs/ADR-088.md) |
| MySQL com JDBC, atrás da interface `Persistencia<T>` | Trocar JSON por banco foi uma linha em cada repository | [085](ADRs/ADR-085.md) |
| API REST com páginas estáticas, sem Thymeleaf | As telas já estavam prontas em HTML e JS; front e back ficam separados | [095](ADRs/ADR-095.md) |
| Sessão em cookie `HttpOnly` | O JavaScript da página nunca enxerga o token | [096](ADRs/ADR-096.md) |
| Transação em cada gravação, com recarga da memória se falhar | Nada fica pela metade, nem no banco nem na memória | [097](ADRs/ADR-097.md) |
| Senha com PBKDF2 | Hash com sal não tem volta, nem para quem acessa o banco | [098](ADRs/ADR-098.md) |
| Menu e Início de acordo com o cargo, com a página de outro cargo bloqueada pela URL | Cada pessoa só vê o que pode usar; a equipe entra num painel do sistema inteiro | [104](ADRs/ADR-104.md) a [106](ADRs/ADR-106.md) |

### Por que o Echoes pede o e-mail

O e-mail é o **login** ([ADR-043](ADRs/ADR-043.md)). Entrar pelo e-mail, e não pelo CPF, evita
que um documento seja digitado e trafegue a cada acesso, e é o dado que a pessoa já usa para
entrar em quase todo serviço.
Por isso ele precisa ser único (RN02, [ADR-044](ADRs/ADR-044.md)): dois usuários com o mesmo
e-mail tornariam o login ambíguo. O e-mail não é mostrado para outros usuários nem para a equipe
de coleta; só o próprio dono e o gerente, na busca por CPF, o veem.

### Como o sistema restringe o histórico de descarte

Cada pessoa só enxerga os próprios pedidos, e isso é garantido no servidor, não na tela:

- `GET /api/pedidos` sempre usa o id de quem está logado, tirado da sessão. Não existe parâmetro
  para pedir os pedidos de outra pessoa.
- A versão com todos os pedidos (`?equipe=true`) só responde para o gerente. Para qualquer outro
  cargo, devolve 403.
- A fila de coletas mostra à equipe só o que ela precisa para ir buscar: nome, bairro e o
  resíduo. E-mail, CPF e data de nascimento não aparecem.
- Cancelar confere se o pedido é de quem está cancelando (RN04). O pedido de outra pessoa
  devolve 403.

Isso foi testado na prática: no teste "Privacidade do histórico" da validação web, a segunda
conta viu o histórico vazio e recebeu 403 ao tentar cancelar o pedido da primeira
([`Testes.md`](Testes.md#validação-da-integração-web)).

## 8. Demonstração do fluxo funcional

Os prints abaixo foram tirados do sistema rodando de verdade (Spring Boot + MySQL 8), com
pessoas inventadas: Mariana (usuária, Setor Bueno), Antônio e Rafael (usuários), Lucas
(funcionário) e Helena (gerente). Todos os prints estão em [`prints/`](prints/).

### 8.1 Criar conta e entrar

A conta nova sempre nasce com o cargo Usuário. O bairro é obrigatório porque é dele que sai o
cálculo do ponto mais próximo.

![Cadastro](prints/02-cadastro.png)

Se o CPF já pertence a alguém, o cadastro é recusado e o aviso aparece no canto da tela (RN01):

![CPF repetido recusado](prints/15-rejeicao-cpf-repetido.png)

### 8.2 Cadastrar e classificar o resíduo

A Mariana escolhe a categoria numa lista. O código é gerado pelo sistema, e o quadro ao lado
explica como o resto da divisão por 5 indica a categoria (RN03).

![Cadastrar resíduo](prints/05-cadastrar-residuo.png)

Em Meus resíduos ela vê só os dela, com a situação de cada um (RN14):

![Meus resíduos](prints/06-meus-residuos.png)

### 8.3 Consultar o ponto de coleta

Para quem mora no Setor Bueno, o Dijkstra indica o Ecoponto Faiçalville como o mais próximo:

![Ponto mais próximo](prints/07-ponto-mais-proximo.png)

### 8.4 Registrar a solicitação

Na tela de solicitar descarte só aparecem os resíduos Disponíveis. As pilhas, que já estão num
pedido, não aparecem para ser pedidas de novo (RN13). O ponto mais próximo aparece junto.

![Solicitar descarte](prints/09-solicitar-descarte.png)

### 8.5 Acompanhar a situação

Em Minhas solicitações a Mariana vê os pedidos dela e filtra por situação. No detalhe, vê a
linha do tempo e a posição na fila:

![Minhas solicitações](prints/10-minhas-solicitacoes.png)

![Detalhe do pedido](prints/10b-detalhe-pedido.png)

### 8.6 O lado da equipe

O Lucas, funcionário, vê o próximo da fila, o que está em rota e o que está aguardando:

![Fila de coletas](prints/11-fila-coletas.png)

A Helena, gerente, vê o log de auditoria com quem fez cada ação, do mais recente para o mais
antigo:

![Log de auditoria](prints/12-log-auditoria.png)

Os outros prints (login, página Sobre, início, pontos de coleta, alterar cargo e todas as
solicitações) estão na pasta [`prints/`](prints/).

## 9. Testes do fluxo principal

Os testes estão em [`Testes.md`](Testes.md). Cada um diz o cenário, se é de sucesso ou de
rejeição, o critério de aceitação e o resultado. Um resumo do fluxo principal:

| Etapa | Sucesso | Rejeição por regra de negócio |
| --- | --- | --- |
| Cadastro do resíduo | T01: o notebook recebe código e começa Disponível | T06: João tenta editar o resíduo da Maria e recebe acesso negado (RN14) |
| Ponto de coleta | T12: Maria (Setor Bueno) recebe o Ecoponto Faiçalville | T09: usuário e funcionário tentam cadastrar ponto e são barrados (RN17) |
| Solicitação | T16: o pedido nasce Pendente e o resíduo sai da lista de disponíveis | T17: pedir o mesmo resíduo de novo é recusado (RN13) |
| Acompanhamento | T21: Maria cancela o próprio pedido pendente e o resíduo volta | T22: João tenta cancelar o pedido da Maria e é barrado (RN04) |

Além da classe de testes do back-end, o fluxo foi testado pelo navegador e pela API, com o
sistema rodando (seção "Validação da integração web" do `Testes.md`, e o script
`tests/fluxo_web.py`).

## 10. Implantação

O [diagrama de implantação](Diagramas/05-implantacao.md) mostra as três peças: o navegador, o
servidor de aplicação (Java 25 com Spring Boot na porta 8080) e o MySQL 8 (porta 3306). Na
demonstração as três rodam no mesmo notebook.

Resumo para rodar (o passo a passo completo está no diagrama de implantação e no
[README](../README.md#como-executar)):

1. Rodar `docs/banco/Echoes.sql`, que cria o banco `Echoes` com as tabelas, views, functions,
   procedures, triggers e usuários do MySQL ([ADR-103](ADRs/ADR-103.md)).
2. Copiar `.env.example` para `.env` e preencher o acesso ao banco.
3. `mvn verify` e `java -jar target/Projeto_APP_ReciclagemDeLixoEletronico-1.0-SNAPSHOT.jar`.
4. Abrir `http://localhost:8080/login.html`.
5. Criar o primeiro gerente direto no banco (`UPDATE usuarios SET cargo = 'GERENTE' ...`) e, a
   partir dele, cadastrar os pontos e promover os funcionários pela interface.

O roteiro de demonstração, passo a passo, está no
[diagrama de implantação](Diagramas/05-implantacao.md#roteiro-de-demonstração-fluxo-principal).

## 11. Proteção de dados e LGPD

### A LGPD se aplica ao Echoes?

Sim. A Lei Geral de Proteção de Dados (Lei nº 13.709/2018) vale para qualquer tratamento de dados
pessoais de pessoas naturais feito no Brasil (art. 1º e art. 3º). O Echoes coleta nome, CPF,
e-mail, data de nascimento e bairro de quem cria conta, e todos esses são dados pessoais, porque
identificam ou ajudam a identificar uma pessoa (art. 5º, I).

O Echoes **não** trata dados pessoais sensíveis (art. 5º, II): não há nada sobre saúde, religião,
origem racial, opinião política ou biometria. O bairro é um dado pessoal comum.

Na demonstração do PI, todos os dados são de pessoas inventadas, e um projeto só acadêmico ficaria
fora da lei pelo art. 4º, II. Mesmo assim, o sistema foi pensado como se fosse ao ar de verdade,
e é assim que esta seção o avalia.

### Quais dados, para quê, onde ficam e quem acessa

| Dado | Para que serve | Onde fica | Quem vê |
| --- | --- | --- | --- |
| Nome completo | Identificar a pessoa na tela e para a equipe de coleta | `usuarios.nome_completo` | A própria pessoa; a equipe, na fila (só de quem pediu retirada); o gerente |
| CPF | Garantir uma conta por pessoa (RN01) e permitir ao gerente achar alguém para mudar o cargo (RF10) | `usuarios.cpf`, só dígitos, `UNIQUE` | A própria pessoa e o gerente. Aparece no alvo do log quando o cargo de alguém é alterado |
| E-mail | Login e identificação única da conta (RN02) | `usuarios.email`, `UNIQUE` | A própria pessoa e o gerente |
| Data de nascimento | Pedida no cadastro, mas hoje nenhuma função usa (ver pontos de atenção) | `usuarios.data_nascimento` | Ninguém pela interface: não aparece em nenhuma tela nem na API |
| Bairro | Calcular o ponto de coleta mais próximo (RN16) e orientar a equipe na retirada | `usuarios.bairro` | A própria pessoa; a equipe, na fila; o gerente |
| Senha | Autenticação | `usuarios.senha_criptografada`, como hash PBKDF2 | Ninguém. Nem o sistema consegue ler a senha de volta |
| Resíduos e pedidos | Prestar o serviço de descarte e o histórico do próprio usuário | `residuos`, `solicitacoes` | O dono; a equipe vê os pedidos da fila; o gerente vê todos |
| Sessão | Manter a pessoa conectada por até 30 dias | `sessoes` (token, usuário, validade) e um cookie no navegador | Ninguém pela interface |
| Log de auditoria | Saber quem fez cada ação importante (RF08) | `logs_auditoria` | Só o gerente |

### Base legal

| Tratamento | Base legal na LGPD |
| --- | --- |
| Dados da conta, resíduos e pedidos | Execução de contrato ou de procedimentos preliminares a pedido do titular (art. 7º, V): sem eles não há como prestar o serviço que a pessoa pediu |
| Log de auditoria | Legítimo interesse do controlador (art. 7º, IX): segurança e responsabilização de quem opera o sistema |

### Medidas de proteção que já estão no sistema

| Medida | Como funciona | ADR |
| --- | --- | --- |
| Senha com hash | PBKDF2-HMAC-SHA256, sal aleatório de 16 bytes e 600.000 iterações | [098](ADRs/ADR-098.md) |
| Sessão protegida | Token aleatório num cookie `HttpOnly` e `SameSite=Lax`, que o JavaScript não lê; validade de 30 dias guardada no banco | [090](ADRs/ADR-090.md), [096](ADRs/ADR-096.md) |
| Permissão no servidor | Cada rota descobre quem está logado pela sessão e o service confere o cargo antes de agir. A tela esconder um botão não é a proteção | [083](ADRs/ADR-083.md), [095](ADRs/ADR-095.md) |
| Histórico restrito | Cada pessoa só vê e cancela os próprios pedidos (seção 7) | [082](ADRs/ADR-082.md) |
| Mínimo para a equipe | A fila mostra nome, bairro e resíduo; CPF, e-mail e nascimento não saem do servidor | [095](ADRs/ADR-095.md) |
| Log imutável | O log só recebe `INSERT`; ninguém edita nem apaga (RN07) | [080](ADRs/ADR-080.md), [088](ADRs/ADR-088.md) |
| Senhas do banco fora do código | O acesso ao MySQL fica no `.env`, que não vai para o Git | [086](ADRs/ADR-086.md) |
| Usuários do banco com permissões separadas | Contas de aplicação, relatório e backup, cada uma com o mínimo de permissão (documento de Banco de Dados II) | |
| Integridade | Transação em cada gravação; chaves estrangeiras e `CHECK` no banco | [097](ADRs/ADR-097.md), [087](ADRs/ADR-087.md) |

### Direitos do titular (art. 18)

| Direito | Como o Echoes atende hoje |
| --- | --- |
| Confirmação e acesso | A pessoa vê os próprios dados em Meu perfil, e os resíduos e pedidos nas telas dela |
| Correção | Meu perfil permite mudar nome, e-mail, senha e bairro |
| Eliminação | O gerente pode remover a conta pelo service (RN18), mas ainda não há botão no site nem pedido de exclusão pelo próprio usuário |

### Pontos de atenção (o que falta para ficar 100%)

O grupo prefere deixar registrado o que ainda não está ideal:

- **Aviso de privacidade:** a tela de cadastro não explica para que cada dado é usado. Falta um
  texto curto com link para uma política de privacidade (art. 9º).
- **Data de nascimento:** é guardada, mas nenhuma função usa. Pelo princípio da necessidade
  (art. 6º, III), ou ela ganha um uso claro, ou deve sair do cadastro.
- **CPF no log:** quando o cargo de alguém muda, o CPF fica no alvo do log, que não pode ser
  apagado. Trocar pelo id da conta resolveria.
- **Exclusão da conta:** falta a rota para o próprio usuário pedir a exclusão. Como o log tem
  chave estrangeira para o usuário, o caminho proposto é a remoção lógica (anonimizar nome, CPF e
  e-mail e manter o id).
- **HTTPS:** na demonstração o sistema roda em `localhost`, sem HTTPS. Em produção, o cookie já
  passa a ser `Secure` sozinho quando a conexão é HTTPS.
- **Tempo de guarda:** ainda não há regra de quanto tempo os dados ficam guardados depois que a
  conta deixa de ser usada.

## 12. Limitações e próximos passos

Algumas coisas ficaram de fora por prazo, e a pesquisa ajuda a decidir a ordem:

| Melhoria | Por que vale a pena |
| --- | --- |
| Consultar os pontos de coleta sem criar conta | **56,6%** das pessoas preferem usar sem conta. Hoje só a página Sobre abre sem login |
| Mostrar horário de funcionamento e tipos aceitos em cada ponto | **62,3%** querem saber os tipos aceitos e **56,6%** os horários antes de ir |
| Endereço completo e telefone no pedido de retirada | Hoje a equipe só sabe o bairro. Precisa vir junto com o aviso de privacidade |
| Vários resíduos num pedido só | O site já deixa escolher vários, mas cria um pedido para cada |
| Rotas que faltam no site | Editar resíduo, excluir ponto de coleta, remover usuário e cadastrar usuário com cargo existem no service, sem tela |
| Converter senhas antigas | As senhas antigas em Cifra Afim ainda entram, mas não viram PBKDF2 sozinhas. O certo é converter no próximo login com a senha certa |
| Renomear os identificadores para Echoes | Pacotes, controller, cabeçalho e cookie ainda se chamam "ecocode" ([ADR-099](ADRs/ADR-099.md)) |
| Texto do cadastro | A dica do campo bairro diz "15 atendidos", mas hoje são 19 bairros |

## 13. Referências

- Enunciado do Projeto Integrador 2026/2, Engenharia de Software, 4º período (`Referencias/PI2026-2 ENG4-T1.pdf`).
- BRASIL. Lei nº 13.709, de 14 de agosto de 2018. Lei Geral de Proteção de Dados Pessoais (LGPD).
- Pesquisa "Ecopontos de eletrônicos", Google Forms, grupo 05, novembro de 2026, 53 respostas (`pesquisa/`).
- Comurg, relação dos ecopontos de Goiânia que recebem eletroeletrônicos (ver [`GrafoBairros.md`](GrafoBairros.md)).
- Documentos do projeto: [`Requisitos.md`](Requisitos.md), [`HistoriasUsuario.md`](HistoriasUsuario.md),
  [`Diagramas/`](Diagramas/README.md), [`ADR.md`](ADR.md), [`Testes.md`](Testes.md).
