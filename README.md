# Echoes

> *Menos lixo e um mundo melhor.*

Sistema de gestão de descarte e reciclagem de **resíduos eletrônicos em Goiânia**, da empresa
**ECHOES Ecopontos**. A pessoa
cadastra o que quer descartar, descobre qual ponto de coleta fica mais perto e acompanha o
pedido até a coleta. Do outro lado, a equipe atende os pedidos por uma fila, e o gerente
cuida dos cargos de quem usa o sistema.

O Spring Boot serve as telas HTML e a API REST. Os serviços Java consultam e gravam no MySQL via
JDBC.

> Até 30/11/2026 o projeto se chamava **EcoCode**. O nome mudou para Echoes nas telas e nos
> documentos, e "ecocode" ficou só nos identificadores do código (pacote `backend_ecocode`,
> `EcoCodeController`, cabeçalho `X-EcoCode`), como explica o [ADR-099](docs/ADRs/ADR-099.md).
> O banco passou a se chamar `Echoes` ([ADR-103](docs/ADRs/ADR-103.md)).

| | |
| --- | --- |
| **Equipe** | Gilvan Pedro, Sidney Emanuel, Guilherme Scarcela, João Paulo e Dários Suess |
| **Início do projeto** | 06/10/2026, na Missão 02 de outra disciplina |
| **Início do Projeto Integrador** | 23/11/2026 |
| **Entrega** | 05/12/2026 |
| **Apresentação** | 07/12/2026 |

## Sumário

1. [Equipe](#equipe)
2. [Como o projeto começou](#como-o-projeto-começou)
3. [Linha do tempo](#linha-do-tempo)
4. [Situação atual](#situação-atual)
5. [Categorias e código do resíduo](#categorias-e-código-do-resíduo)
6. [Cifras](#cifras)
7. [Tecnologias](#tecnologias)
8. [Como executar](#como-executar)
9. [Estrutura do projeto](#estrutura-do-projeto)
10. [Arquitetura](#arquitetura)
11. [Documentação](#documentação)

## Equipe

| Integrante |
| --- |
| Gilvan Pedro |
| Sidney Emanuel |
| Guilherme Scarcela |
| João Paulo |
| Dários Suess |

## Como o projeto começou

O Echoes nasceu com o nome EcoCode em **06/10/2026**, na aula de outra professora, como resposta à Missão 02
(Auditoria Lógica dos Requisitos). A tarefa era montar um pequeno módulo para cadastrar
resíduos eletrônicos e classificá-los usando aritmética modular. A primeira versão era um
programa de terminal com tudo numa classe só e os dados numa lista em memória
([ADR-001](docs/ADRs/ADR-001.md)).

A ideia era que esse módulo pudesse virar parte de um aplicativo maior. Foi o que aconteceu:
em **23/11/2026** ele virou a base do Projeto Integrador, que acrescenta usuários com cargos,
solicitações de descarte, fila de coletas, pontos de coleta e a busca pelo ponto mais
próximo.

## Linha do tempo

| Data | O que mudou | ADRs |
| --- | --- | --- |
| 06/10/2026 | Versão 1.0: terminal, uma classe, lista em memória, código que indica a categoria | [001](docs/ADRs/ADR-001.md) a [009](docs/ADRs/ADR-009.md) |
| 22/10/2026 | Refatoração em camadas (tela, service, repository, domínio), validações, editar e excluir | [010](docs/ADRs/ADR-010.md) a [018](docs/ADRs/ADR-018.md) |
| 23 a 26/10/2026 | Cifra de César, módulo de usuários, persistência em JSON, Cifra Afim e Euclides Estendido | [019](docs/ADRs/ADR-019.md) a [037](docs/ADRs/ADR-037.md) |
| 27 e 28/10/2026 | Spring Boot no projeto, pacote `backend_ecocode`, login por e-mail, menu do gerente | [038](docs/ADRs/ADR-038.md) a [046](docs/ADRs/ADR-046.md) |
| 05/11/2026 | Sessão salva em arquivo ("lembrar login") | [047](docs/ADRs/ADR-047.md) |
| 23/11/2026 (seg) | Planejamento do Projeto Integrador (Dijkstra, AVL, solicitações, log, cargos, Java puro antes do front); grafo de bairros, correção de bugs, `Instanciador`, cadastro aberto, edição opcional, UUID | [048](docs/ADRs/ADR-048.md) a [061](docs/ADRs/ADR-061.md) |
| 24/11/2026 (ter) | Fila encadeada, `Solicitacao` e o service de solicitações, fim do modo offline, troca de cifra proposta, enum `Bairro`, `Grafo<T>` | [062](docs/ADRs/ADR-062.md) a [068](docs/ADRs/ADR-068.md) |
| 25/11/2026 (qua) | Arestas do grafo medidas no Google Maps, status do resíduo, ecopontos da Comurg (19 bairros e 40 arestas), pacotes do `Domain`, bairro obrigatório, classe `Dijkstra<T>` | [069](docs/ADRs/ADR-069.md) a [075](docs/ADRs/ADR-075.md) |
| 26/11/2026 (qui) | Pontos de coleta só do gerente, ponto mais próximo, `ArvoreAVL` nos resíduos, `PilhaEncadeada`, log de auditoria, `LocalDateTime` no JSON | [076](docs/ADRs/ADR-076.md) a [081](docs/ADRs/ADR-081.md) |
| 27/11/2026 (sex) | Dono do resíduo, usuário logado nos métodos com permissão, Cifra Afim de 62 caracteres na senha | [082](docs/ADRs/ADR-082.md) a [084](docs/ADRs/ADR-084.md) |
| 28/11/2026 (sáb) | Banco MySQL com JDBC no lugar do JSON, as seis tabelas, código do resíduo calculado pelo banco, sessão de 30 dias com token, grafo fora do banco, pacotes `Estrutura` e `Testes` dentro do `backend_ecocode`, testes por módulo no banco | [085](docs/ADRs/ADR-085.md) a [094](docs/ADRs/ADR-094.md) |
| 29/11/2026 (dom) | Front ligado ao back por uma API REST, sessão do site em cookie `HttpOnly`, transação em cada gravação, senha com hash PBKDF2 | [095](docs/ADRs/ADR-095.md) a [098](docs/ADRs/ADR-098.md) |
| 30/11/2026 (seg) | Nome Echoes, logo e página Sobre com Missão, Visão e Valores, avisos dentro da página, diagramas UML em Mermaid | [099](docs/ADRs/ADR-099.md) a [102](docs/ADRs/ADR-102.md) |
| 01/12/2026 (ter) | Script completo de Banco de Dados II como script oficial, banco `Echoes` | [103](docs/ADRs/ADR-103.md) |
| 02/12/2026 (qua) | Menu e páginas separados por cargo, bloqueio das páginas de outro cargo pela URL, painel geral como Início da equipe | [104](docs/ADRs/ADR-104.md) a [106](docs/ADRs/ADR-106.md) |

## Situação atual

O cadastro, o login, os resíduos, os pontos de coleta, os pedidos e as operações da equipe estão disponíveis na interface web. Cada resíduo selecionado gera uma solicitação independente. O ponto mais próximo é calculado pelo bairro da pessoa.

### Pronto

**Interface web** ([ADR-095](docs/ADRs/ADR-095.md) a [ADR-097](docs/ADRs/ADR-097.md), [ADR-100](docs/ADRs/ADR-100.md), [ADR-101](docs/ADRs/ADR-101.md), [ADR-104](docs/ADRs/ADR-104.md) a [ADR-106](docs/ADRs/ADR-106.md))

- 17 páginas em HTML, CSS e JavaScript puros, servidas pelo Spring em `http://localhost:8080`
- As páginas chamam a API REST do `EcoCodeController` (`/api/...`) com `fetch`; o `api.js`
  concentra a chamada e as mensagens
- Sessão do site num cookie `HttpOnly` com o token da tabela `sessoes`
- Cada gravação roda numa transação do MySQL; se der erro, o banco desfaz e a memória é recarregada
- Logo do Echoes no menu, no login, no cadastro e no favicon
- Página **Sobre o Echoes** (abre com ou sem login) com quem somos, Missão, Visão, Valores e um
  guia de descarte em seis passos
- Avisos de sucesso e erro dentro da página e janela de confirmação própria, no lugar do
  `alert` e do `confirm`
- Menu lateral de acordo com o cargo, montado pelo `web.js`: o usuário vê as páginas de descarte,
  o funcionário vê a fila de coletas e o gerente vê as seções Equipe e Gerente
- Quem abre pela URL uma página que não é do seu cargo volta para o próprio Início
- Painel geral como Início do funcionário e do gerente (`painel-geral.html`, rota `/api/painel`),
  com as solicitações por status, os resíduos por categoria, os cadastros e as últimas ações do
  log (essas, só para o gerente)
- Tema claro e escuro (RNF05) e layout que funciona no celular

**Usuários**

- Cadastro aberto: qualquer pessoa cria a própria conta, sempre com o cargo `USUARIO`
- Cadastro pelo gerente, já com o cargo escolhido
- Bairro obrigatório no cadastro, escolhido entre os 19 do grafo ([ADR-074](docs/ADRs/ADR-074.md))
- Login por e-mail e senha, com a opção "manter conectado por 30 dias"
  ([ADR-090](docs/ADRs/ADR-090.md), [ADR-091](docs/ADRs/ADR-091.md))
- Edição com campos opcionais: o que não for informado continua como está
- Promoção de cargo pelo CPF: só o gerente promove, e ninguém troca o próprio cargo
- Remoção pelo gerente, que não pode remover a si mesmo
- CPF e e-mail únicos, conferidos no service; formato validado na entidade
- Senhas novas usam PBKDF2-HMAC-SHA256 com salt aleatório. O login também reconhece os registros anteriores com a Cifra Afim.

**Resíduos**

- Cadastro com tipo, quantidade e descrição opcional, código gerado automaticamente
- Cada resíduo tem dono: só o dono edita, exclui ou pede o descarte, e só enquanto está
  disponível ([ADR-082](docs/ADRs/ADR-082.md))
- Status próprio (`DISPONIVEL`, `EM_SOLICITACAO`, `DESCARTADO`) ligado à solicitação
  ([ADR-071](docs/ADRs/ADR-071.md))
- Guardados numa `ArvoreAVL` com o código como chave; a listagem sai pela ordem do código
  ([ADR-078](docs/ADRs/ADR-078.md))
- Na tela, o gerente vê todos os resíduos e os outros cargos veem só os seus

**Solicitações de descarte**

- Status Pendente, Em rota, Concluída e Cancelada, conferidos na própria `Solicitacao`
- Fila das pendentes (`FilaEncadeada`), posição na fila, pegar a próxima e concluir (funcionário
  e gerente)
- O usuário cancela só enquanto está Pendente; o gerente cancela também quando está Em rota

**Pontos de coleta e ponto mais próximo**

- Cadastrar, editar (parcial) e excluir só pelo gerente ([ADR-076](docs/ADRs/ADR-076.md))
- Ponto mais próximo: o Dijkstra roda uma vez a partir do bairro do usuário
  ([ADR-075](docs/ADRs/ADR-075.md), [ADR-077](docs/ADRs/ADR-077.md))

**Log de auditoria** ([ADR-080](docs/ADRs/ADR-080.md))

- 10 ações no enum `AcaoLog`, `RegistroLog` imutável, `PilhaEncadeada` com o mais novo no topo
- Só o gerente consulta

**Banco de dados** ([ADR-085](docs/ADRs/ADR-085.md) a [ADR-088](docs/ADRs/ADR-088.md))

- MySQL acessado com JDBC puro. Cada entidade tem uma classe `PersistenciaBancoX` que
  implementa a mesma interface `Persistencia<T>` do JSON, então a troca foi uma linha em cada
  repository
- Seis tabelas: `usuarios`, `residuos`, `solicitacoes`, `ponto_coleta`, `logs_auditoria` e
  `sessoes`, com chaves estrangeiras, `CHECK` nos enums e `DATETIME` nas datas
- Gravação com upsert (`ON DUPLICATE KEY UPDATE`); resíduos e pontos apagam do banco o que foi
  excluído; o log só recebe `INSERT IGNORE`, nunca é alterado nem apagado
- A conexão é aberta pela `ConexaoBanco`, que lê `DB_URL`, `DB_USUARIO` e `DB_SENHA` do `.env`
- O `PersistenciaArquivo` (JSON) continua no projeto como plano B

**Sessão de 30 dias** ([ADR-090](docs/ADRs/ADR-090.md), [ADR-091](docs/ADRs/ADR-091.md))

- A sessão (token aleatório, usuário e expiração) fica na tabela `sessoes`; no computador fica
  só o token, em `arquivos/token.txt`. No site, esse arquivo vira um cookie
- "Sair" apaga a sessão do banco e o token

**Estruturas próprias** (pacote `backend_ecocode.Estrutura`)

- `No<T>`, `FilaEncadeada<T>`, `PilhaEncadeada<T>`, `Grafo<T>`, `Dijkstra<T>`, `NoAVL<K, V>` e
  `ArvoreAVL<K, V>`

**Grafo dos bairros** ([documento completo](docs/GrafoBairros.md))

- Enum `Bairro` com 19 bairros: os 15 âncora de Goiânia ([ADR-067](docs/ADRs/ADR-067.md)) e os 4
  bairros dos ecopontos da Comurg que faltavam ([ADR-072](docs/ADRs/ADR-072.md))
- `GrafoBairros` monta o grafo com 40 arestas, todas com a distância de carro do Google Maps
  ([ADR-070](docs/ADRs/ADR-070.md))

### Pendências conhecidas

- Remover usuário, excluir ponto de coleta e cadastrar usuário já com cargo existem no service,
  mas não têm rota na API nem tela no site (o cadastro com cargo funciona no terminal)
- Senhas antigas em Cifra Afim ainda não são convertidas para PBKDF2 no login
  ([ADR-098](docs/ADRs/ADR-098.md))
- Usuário removido volta depois de reiniciar: o `PersistenciaBancoUsuario` ainda não apaga do
  banco quem saiu da lista ([ADR-088](docs/ADRs/ADR-088.md))
- A `Configuracao` ainda trata as chaves da Afim com `mod 26`, e não `mod 62` (o `.env.example`
  já está certo) ([ADR-084](docs/ADRs/ADR-084.md))
- A dica do campo bairro no cadastro diz "entre os 15 atendidos", mas são 19 bairros
- Editar resíduo existe no service e no terminal, mas não tem tela no site
- A edição de usuário não grava `EDITOU_USUARIO` no log
- O `TestePontosColeta` declara o pacote errado ([ADR-093](docs/ADRs/ADR-093.md))
- As rotas do usuário na API (`/api/residuos`, `/api/pedidos`) ainda aceitam funcionário e
  gerente; só o front os afasta dessas telas ([ADR-105](docs/ADRs/ADR-105.md))

### Planejado

- Tabelas de bairros e arestas do grafo no banco, se sobrar tempo ([ADR-092](docs/ADRs/ADR-092.md))

## Categorias e código do resíduo

O código tem 6 dígitos (com zeros à esquerda) e é gerado de forma que **`código mod 5`** seja igual ao número da
categoria:

| Resto | Categoria | Exemplos de código |
| --- | --- | --- |
| 0 | Computadores e Notebooks | 000005, 000010, 000015 |
| 1 | Celulares e Tablets | 000001, 000006, 000011 |
| 2 | Cabos e Periféricos | 000002, 000007, 000012 |
| 3 | Pilhas e Baterias | 000003, 000008, 000013 |
| 4 | Outros Eletrônicos | 000004, 000009, 000014 |

Não existe mais arquivo de código. Ao iniciar, o sistema olha os resíduos que vieram do banco
e guarda o maior código de cada tipo. O próximo código é o menor número depois do último
**do mesmo tipo** cujo resto da divisão por 5 é o resto do tipo
([ADR-089](docs/ADRs/ADR-089.md)):

```text
candidato = último + 1
distância = (resto do tipo − candidato) mod 5
próximo   = candidato + distância
```

Exemplo, começando com o banco vazio: Celular → 000001, Computador → 000005, Computador →
000010, Bateria → 000003, Celular → 000006, Cabos → 000002. Cada tipo segue a sua sequência, e
como o resto da divisão por 5 é diferente, dois tipos nunca dão o mesmo código.

Desde o [ADR-061](docs/ADRs/ADR-061.md), o código é um campo único do resíduo, e não mais a
chave do resíduo: o identificador é um `UUID`. A busca pelo usuário continua sendo pelo código,
que também é a chave da `ArvoreAVL` ([ADR-078](docs/ADRs/ADR-078.md)).

## Cifras

As duas cifras são **didáticas**: mostram a aritmética modular estudada na disciplina, mas não
servem para proteger senhas de verdade. As novas senhas usam PBKDF2-HMAC-SHA256.

**Cifra Afim** (`Util/CifraAfim`), usada nas senhas legadas conforme o [ADR-084](docs/ADRs/ADR-084.md):

- Alfabeto único de 62 caracteres: A-Z (0 a 25), a-z (26 a 51) e 0-9 (52 a 61)
- Cifrar: `E(x) = (a · x + b) mod 62`
- Decifrar: `D(y) = a⁻¹ · (y − b) mod 62`, com o inverso calculado pelo Euclides Estendido
- `a` precisa ter `mdc(a, 62) = 1`, ou seja, ser ímpar e diferente de 31. Exemplo: `a = 7`,
  `b = 3`, inverso 9
- φ(62) = 30 valores de `a` × 62 valores de `b` = 1.860 chaves
- Espaços, pontuação e acentos não mudam

**Cifra de César** (`Util/CifraCesar`), mantida por causa da Missão 03, não é mais usada na senha:

- Maiúsculas: `E(x) = (x + k) mod 26`; minúsculas no sentido contrário; dígitos `mod 10`
- Tem decifração e força bruta com todas as chaves

## Tecnologias

- Java 25
- Maven
- MySQL 8, acessado com JDBC pelo driver `mysql-connector-j`
- [dotenv-java](https://github.com/cdimascio/dotenv-java) 3.0.0: leitura do `.env` (banco e chaves das cifras)
- [Gson](https://github.com/google/gson) 2.12.1: arquivos JSON, hoje só no plano B
- Spring Boot 4.0.6 para a API e os recursos estáticos

## Como executar

### Pré-requisitos

- JDK 25
- Maven 3.9+ (ou uma IDE como IntelliJ IDEA)
- MySQL 8 rodando na máquina

### 1. Criar o banco

Na raiz do projeto, rode o script completo. Ele mesmo cria o banco `Echoes`, as seis tabelas do
[ADR-087](docs/ADRs/ADR-087.md) e também as views, functions, procedures, triggers e usuários
do MySQL feitos em Banco de Dados II ([ADR-103](docs/ADRs/ADR-103.md)):

```bash
mysql -u root -p < docs/banco/Echoes.sql
```

Quem já tem o banco antigo `EcoCode`, criado com o script curto `docs/banco/EcoCode.sql`, pode
continuar com ele: basta usar `EcoCode` no `DB_URL`.

### 2. Configurar o `.env`

Copie o arquivo de exemplo e preencha:

```bash
cp .env.example .env
```

```env
DB_URL=jdbc:mysql://localhost:3306/Echoes
DB_USUARIO=root
DB_SENHA=sua_senha_aqui

CIFRA_CESAR_CHAVE=3
CIFRA_AFIM_A=7
CIFRA_AFIM_B=3
```

O `.env` não vai para o Git nem para o professor: ele tem a senha do seu MySQL. Sem ele, o
programa para avisando qual variável está faltando.

> As contas legadas que usam a Cifra Afim precisam das chaves originais para entrar.

### 3. Compilar e rodar

Para iniciar a interface web, execute na raiz do repositório:

```bash
mvn verify
java -jar target/Projeto_APP_ReciclagemDeLixoEletronico-1.0-SNAPSHOT.jar
```

Abra `http://localhost:8080/` e crie uma conta. Para ter o primeiro gerente, promova essa conta
direto no banco: `UPDATE usuarios SET cargo = 'GERENTE' WHERE email = 'seu@email';`. O servidor verifica o cargo salvo no banco em cada operação. Para demonstrar a equipe em um banco descartável, execute as quatro classes de teste abaixo antes de iniciar o servidor. Elas criam usuários de demonstração, resíduos e pontos de coleta. Use um processo de aplicação por banco, pois os serviços mantêm as coleções em memória.

Para usar o terminal:

Pela IDE, rode a classe `backend_ecocode.Main`.

Pelo terminal, a partir da raiz do projeto:

```bash
mvn compile
mvn dependency:copy-dependencies
java -cp "target/classes:target/dependency/*" backend_ecocode.Main
```

No Windows, troque `:` por `;` no classpath: `"target/classes;target/dependency/*"`.

### 4. Rodar os testes

Os testes do banco rodam nesta ordem, porque cada um usa os dados do anterior:

```bash
java -cp "target/classes:target/dependency/*" backend_ecocode.Testes.TesteUsuarios
java -cp "target/classes:target/dependency/*" backend_ecocode.Testes.TesteResiduos
java -cp "target/classes:target/dependency/*" backend_ecocode.Testes.TesteSolicitacoes
java -cp "target/classes:target/dependency/*" backend_ecocode.TestePontosColeta
```

Para o teste geral, aponte `DB_URL` para outro banco de teste vazio, com as tabelas de `docs/banco/Echoes.sql`. Essa classe cria seus próprios usuários.

```bash
java -cp "target/classes:target/dependency/*" backend_ecocode.Testes.Teste
```

Os testes gravam no banco de verdade. O resultado esperado e a lista de testes estão em
[`docs/Testes.md`](docs/Testes.md).

Rode sempre a partir da raiz do projeto: o token da sessão fica no caminho relativo
`arquivos/token.txt`. A pasta não vai para o Git e é criada no primeiro login com "manter
conectado".

## Estrutura do projeto

```text
.
├── arquivos/                      fora do Git
│   └── token.txt                  token da sessão deste computador (os .json antigos são do plano B)
├── docs/
│   ├── README.md                  guia da pasta de documentação
│   ├── design.md                  documento principal de Design de Software (problema, arquitetura, LGPD)
│   ├── HistoriasUsuario.md        personas e histórias de usuário HU01 a HU11
│   ├── ADR.md                     índice geral das ADRs, por fase e com o status de cada uma
│   ├── ADRs/                      decisões de arquitetura (ADR-001 a ADR-106)
│   ├── Diagramas/                 diagramas UML em Mermaid (.md), README explicando cada um e PNG em imagens/
│   ├── Requisitos.md              requisitos funcionais, não funcionais e regras de negócio
│   ├── Testes.md                  testes do fluxo principal, do banco e da integração web
│   ├── GrafoBairros.md            os 19 bairros, as 40 arestas e de onde vêm as distâncias
│   ├── banco/                     Echoes.sql (script completo), Echoes-exemplos.sql e EcoCode.sql (curto, banco antigo)
│   ├── prints/                    prints das telas do sistema rodando
│   ├── pesquisa/                  gráficos da pesquisa do grupo (53 respostas)
│   ├── PDF/                       Echoes-Design-de-Software.pdf (versão formal, ABNT)
│   └── Referencias/               enunciado do PI e materiais de apoio
├── src/main/java/backend_ecocode/
│   ├── Main.java                  menu do terminal
│   ├── Instanciador.java          cria e liga repositories e services
│   ├── Estrutura/                 estruturas próprias (No, FilaEncadeada, PilhaEncadeada, Grafo,
│   │                              Dijkstra, NoAVL, ArvoreAVL)
│   ├── Testes/                    Teste (geral) e os testes do banco por módulo
│   ├── ServidorApplication.java   ponto de entrada do Spring (site em localhost:8080)
│   ├── TelaTerminal/              leitura do teclado e exibição
│   ├── Service/                   regras de negócio (usuários, resíduos, solicitações, pontos, log)
│   ├── Repository/                dados em memória (Map, AVL ou pilha) + gravação no banco
│   ├── Domain/Entities/           Usuario, Residuo, Solicitacao, PontoColeta, RegistroLog, Sessao
│   ├── Domain/Enums/              CargoUsuario, TipoResiduo, StatusResiduo, StatusSolicitacao, Bairro, AcaoLog
│   ├── Domain/Interfaces/         interfaces dos repositories e services
│   ├── Persistency/               interface Persistencia<T>, Banco/ (JDBC e ConexaoBanco) e Files/ (JSON, plano B)
│   ├── Exceptions/                AcessoNegadoException
│   ├── Controller/                EcoCodeController: a API REST em /api usada pelas páginas
│   └── Util/                      cifras, geração de código, GrafoBairros, TokenLocal, configuração e validações
├── src/main/resources/frontend_ecocode/   telas do front (html, css, javascript, assets/logo), servidas pelo Spring
├── tests/fluxo_web.py             teste automatizado da API (fluxo de descarte, privacidade, fila)
├── .env.example                   modelo da configuração
└── pom.xml
```

## Arquitetura

O projeto é dividido em camadas:

```text
Navegador (HTML + JS)  →  EcoCodeController (/api)  ↘
                                                     Service  →  Repository  →  Persistência (MySQL com JDBC; JSON como plano B)
TelaTerminal (Main)  ─────────────────────────────↗     ↘            ↘
                                                     Domain (entidades, enums e interfaces)
                                                     backend_ecocode.Estrutura (fila, pilha, grafo, Dijkstra e AVL)
```

Os diagramas completos estão em [`docs/Diagramas/`](docs/Diagramas/README.md), com o
[diagrama de classes](docs/Diagramas/04-classes.md) e o
[diagrama de implantação](docs/Diagramas/05-implantacao.md).

- **EcoCodeController** é a porta de entrada do site: lê o cookie, descobre quem está logado,
  abre a transação e chama o service. Não tem regra de negócio.
- **TelaTerminal** é a outra porta de entrada, pelo terminal: lê o teclado e mostra resultados.
- **Service** aplica as regras: gerar código, checar permissão de cargo, conferir CPF e e-mail
  repetidos, cifrar senha, organizar a fila de solicitações.
- **Repository** guarda os dados em memória (um `Map`, a `ArvoreAVL` nos resíduos ou a
  `PilhaEncadeada` no log), carrega tudo do banco ao iniciar e grava no banco a cada alteração.
- **Persistência** é a interface `Persistencia<T>`, com uma classe para o banco e outra para o
  JSON. O repository não sabe qual das duas está usando.
- **Domain** define as entidades. Cada uma valida os próprios dados, e a `Solicitacao` também
  valida as próprias mudanças de status.
- **backend_ecocode.Estrutura** guarda as estruturas de dados feitas pelo grupo, sem usar as coleções prontas
  do Java.
- A classe **`Instanciador`** cria uma única instância de cada repository e de cada service e
  entrega cada dependência pelo construtor. Assim todo o sistema usa os mesmos dados em
  memória ([ADR-058](docs/ADRs/ADR-058.md)). O controlador web compartilha esse conjunto de serviços entre as requisições.
- Erros são sinalizados com exceções (`IllegalArgumentException`, `AcessoNegadoException`). No
  terminal, a tela mostra a mensagem; no site, a API devolve 400 ou 403 com a mensagem e a página
  mostra o aviso.

### Cargos

```text
Usuário  <  Funcionário  <  Gerente
```

| Cargo | O que pode fazer além do anterior |
| --- | --- |
| Usuário | Cadastrar e cuidar dos próprios resíduos, pedir descarte, ver o ponto mais próximo |
| Funcionário | Pegar a próxima solicitação da fila e concluir a coleta |
| Gerente | Cadastrar usuários com cargo, promover, remover, gerenciar pontos de coleta, ver todos os resíduos, cancelar qualquer solicitação e consultar o log |

Só o gerente troca cargos, ninguém troca o próprio, e o primeiro gerente é criado direto no
banco ([ADR-053](docs/ADRs/ADR-053.md)). Os métodos com permissão recebem o usuário logado
([ADR-083](docs/ADRs/ADR-083.md)).

## Documentação

- **Design de Software:** [`docs/design.md`](docs/design.md), com o problema (e a pesquisa de 53
  respostas), o escopo, a arquitetura, as decisões, a demonstração com prints e a LGPD. A versão
  formal está em [`docs/PDF/Echoes-Design-de-Software.pdf`](docs/PDF/Echoes-Design-de-Software.pdf).
- **Histórias de usuário:** [`docs/HistoriasUsuario.md`](docs/HistoriasUsuario.md), HU01 a HU11,
  com critérios de aceitação, telas e testes.
- **Diagramas UML:** [`docs/Diagramas/`](docs/Diagramas/README.md), em Mermaid: casos de uso,
  atividades e sequência da solicitação de descarte, classes, implantação (com o roteiro de
  demonstração) e estados.
- **Grafo dos bairros:** [`docs/GrafoBairros.md`](docs/GrafoBairros.md), com os 19 bairros,
  as 40 arestas medidas no Google Maps e uma tabela de
  distâncias esperadas para testar o Dijkstra.
- **Requisitos:** [`docs/Requisitos.md`](docs/Requisitos.md), com os requisitos funcionais
  (RF01 a RF10), os não funcionais (RNF01 a RNF05) e as regras de negócio (RN01 a RN18).
- **Testes:** [`docs/Testes.md`](docs/Testes.md), com os testes do fluxo principal, o critério de
  aceitação e o resultado de cada um, e os bugs encontrados.
- **Decisões de arquitetura:** [`docs/ADRs/`](docs/ADRs/), no formato ADR, com o índice geral em
  [`docs/ADR.md`](docs/ADR.md). Lá está o histórico inteiro, da versão 1.0 de 06/10/2026 até
  as decisões do Projeto Integrador. Quando uma decisão muda, o ADR antigo não é apagado: ele
  é marcado como "Substituída por ADR-XXX".
- **Guia da pasta:** [`docs/README.md`](docs/README.md) explica o que tem em cada arquivo de
  `docs/` e por onde começar a ler.
- Para registrar uma nova decisão, use o [modelo de ADR](docs/ADRs/ADR-template.md). O próximo
  número livre é o **ADR-107**.
