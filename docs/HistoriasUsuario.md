# Histórias de usuário do Echoes

> Quem usa o Echoes, o que cada pessoa quer fazer e como saber que o sistema atendeu.

| | |
|---|---|
| **Projeto** | Echoes, Projeto Integrador (Grupo 05) |
| **Equipe** | Gilvan Pedro, Sidney Emanuel, Guilherme Scarcela, João Paulo e Dários Suess |
| **Última atualização** | 02/12/2026 |

Esta é a versão detalhada do Quadro 6 do documento de Design de Software
(`Documentação/Design de Software/Echoes-Design-de-Software.pdf`). A numeração é a mesma do
PDF: **HU01 a HU11**.

## Sumário

1. [Como ler este documento](#como-ler-este-documento)
2. [As pessoas](#as-pessoas)
3. [Mapa das histórias](#mapa-das-histórias)
4. [Histórias do usuário](#histórias-do-usuário)
5. [Histórias da equipe de coleta](#histórias-da-equipe-de-coleta)
6. [Histórias do gerente](#histórias-do-gerente)
7. [História do visitante](#história-do-visitante)
8. [Sugestão para a parte individual da apresentação](#sugestão-para-a-parte-individual-da-apresentação)

---

## Como ler este documento

Cada história segue o modelo **"Como [quem], quero [o quê], para [por quê]"**. Logo abaixo vêm
os critérios de aceitação no formato **Dado / Quando / Então**, que dizem exatamente o que
precisa acontecer para a história estar pronta. Todo critério tem pelo menos um caso de sucesso
e um de rejeição.

No fim de cada história aparece onde ela está no projeto: a regra de negócio, o caso de uso do
[diagrama](Diagramas/01-casos-de-uso.md), a tela (print em [`prints/`](prints/)) e os testes do
[`Testes.md`](Testes.md). Assim dá para seguir o caminho inteiro: da história até o código e o
teste.

As pessoas abaixo são inventadas, mas o que elas querem saiu da pesquisa que o grupo fez com 53
pessoas pelo Google Forms (os gráficos estão em [`pesquisa/`](pesquisa/)). Quando um número da
pesquisa sustenta a história, ele aparece no campo **Por que importa**.

---

## As pessoas

### Mariana Costa, 25 anos, estudante

Mora no **Setor Bueno**. Tem uma gaveta cheia de pilhas usadas, carregadores e um celular com a
tela quebrada. Usa o celular para tudo e não tem paciência para formulário comprido. Já jogou
pilha no lixo comum porque não sabia onde levar.

> "Se tivesse um lugar que me dissesse onde fica o ponto mais perto, eu levava."

### Antônio Pereira, 68 anos, aposentado

Mora no **Cidade Jardim**. Tem dois celulares antigos da família e não dirige mais. Não quer
carregar nada até o outro lado da cidade e precisa de telas simples, com letra grande e poucas
opções. O neto ajudou a criar a conta.

> "Se alguém viesse buscar aqui em casa, resolvia."

### Rafael Souza, 33 anos, analista administrativo

Mora no **Jardim América** e trabalha o dia inteiro. Tem um notebook que não liga e um
micro-ondas pequeno. Quer resolver rápido, de preferência sem ligar para ninguém, e quer ter
certeza de que o pedido foi registrado.

> "Eu só quero cadastrar, pedir e esquecer. Se der problema, me avisa."

### Lucas Almeida, 26 anos, funcionário de coleta

Trabalha na equipe de coleta do Echoes. Começa o dia abrindo a fila e atende os pedidos na ordem
em que chegaram. Precisa ver, de uma vez, o que está em rota e o que vem depois.

> "Quem pediu primeiro é atendido primeiro. Simples assim."

### Helena Martins, 41 anos, gerente

Cuida da operação: cadastra os ecopontos, define quem é funcionário e acompanha tudo o que a
equipe faz. Precisa saber quem fez cada ação importante, porque responde por ela.

> "Se alguma coisa sair errado, eu preciso saber quem fez e quando."

---

## Mapa das histórias

| História | Quem | Resumo | Requisito | Caso de uso |
| --- | --- | --- | --- | --- |
| [HU01](#hu01-criar-conta) | Mariana | Criar conta | RF01 | UC01 |
| [HU02](#hu02-acessar-o-sistema) | Mariana | Acessar o sistema e continuar conectada | RF01 | UC02 |
| [HU03](#hu03-cadastrar-e-classificar-resíduo) | Rafael | Cadastrar e classificar o resíduo | RF02 | UC05 |
| [HU04](#hu04-gerenciar-meus-resíduos) | Mariana | Consultar e excluir os próprios resíduos | RF02 | UC06, UC07 |
| [HU05](#hu05-consultar-ponto-de-coleta) | Mariana | Descobrir o ponto de coleta mais perto | RF03, RF04 | UC08, UC09 |
| [HU06](#hu06-solicitar-descarte) | Antônio | Pedir a retirada do eletrônico | RF05 | UC10 |
| [HU07](#hu07-acompanhar-e-cancelar-pedido) | Antônio e Rafael | Acompanhar o pedido e cancelar enquanto está pendente | RF06 | UC11, UC12 |
| [HU08](#hu08-atender-a-fila-de-descarte) | Lucas | Atender a fila na ordem de chegada | RF07, RF08 | UC13, UC14, UC15 |
| [HU09](#hu09-administrar-equipe-e-pontos-de-coleta) | Helena | Definir cargos, manter os pontos de coleta e ver todos os pedidos | RF03, RF10 | UC16, UC17, UC20, UC21 |
| [HU10](#hu10-consultar-auditoria) | Helena | Saber quem fez cada ação importante | RF08, RF09 | UC22 |
| [HU11](#hu11-saber-como-preparar-o-eletrônico) | Antônio (visitante) | Entender o Echoes e preparar o aparelho | RNF01 | UC03 |

O fluxo principal que o PI pede (cadastro e classificação do resíduo, consulta do ponto,
registro da solicitação e acompanhamento) é coberto pelas histórias **HU03, HU05, HU06, HU07 e
HU08**.

---

## Histórias do usuário

### HU01. Criar conta

**Como** Mariana, **quero** criar uma conta com os meus dados e o meu bairro, **para** cadastrar
os meus eletrônicos e pedir o descarte.

**Por que importa:** o bairro é o ponto de partida do cálculo do ponto mais próximo. Sem ele, o
sistema não tem como dizer para onde a pessoa deve ir.

**Critérios de aceitação**

1. **Dado** que a Mariana preencheu nome, CPF válido, data de nascimento, e-mail, bairro e uma
   senha de pelo menos 8 caracteres, **quando** ela clica em Criar conta, **então** a conta é
   criada com o cargo Usuário e ela já pode entrar.
2. **Dado** que o CPF informado já pertence a outra pessoa, **quando** ela tenta criar a conta,
   **então** o sistema recusa e mostra "Já existe um usuário com esse CPF."
3. **Dado** que o e-mail já está em outra conta ou não tem formato de e-mail, **quando** ela tenta
   criar a conta, **então** o sistema recusa com a mensagem do motivo.
4. **Dado** que ela não escolheu um bairro, **quando** tenta criar a conta, **então** o cadastro é
   impedido.
5. **Dado** que a conta foi criada, **quando** alguém olha o banco, **então** a senha não aparece
   em texto puro.

**Regras:** RN01, RN02, RN11, RN16, RNF02.
**No projeto:** UC01 · tela [`02-cadastro`](prints/02-cadastro.png) e a rejeição em
[`15-rejeicao-cpf-repetido`](prints/15-rejeicao-cpf-repetido.png) · testes T33, T34, T11, BD02,
BD06.

---

### HU02. Acessar o sistema

**Como** Mariana, **quero** entrar com e-mail e senha e continuar conectada no meu celular,
**para** não digitar a senha toda vez que abrir o Echoes.

**Critérios de aceitação**

1. **Dado** que a Mariana tem conta, **quando** ela entra com o e-mail e a senha certos e marca
   "manter conectado", **então** ela continua logada por até 30 dias, mesmo fechando o navegador.
2. **Dado** que a senha está errada ou o e-mail não existe, **quando** ela tenta entrar, **então**
   o sistema mostra "E-mail ou senha inválidos", sem dizer qual dos dois errou.
3. **Dado** que passaram 30 dias desde o login, **quando** ela abre uma página, **então** o
   sistema pede para entrar de novo.
4. **Dado** que ela clicou em Sair, **quando** tenta abrir uma página que exige login, **então** é
   mandada para o login.

**Regras:** RN06, RNF02. O token fica num cookie `HttpOnly`, que o JavaScript da página não lê
([ADR-096](ADRs/ADR-096.md)).
**No projeto:** UC02 · tela [`01-login`](prints/01-login.png) · testes T35, BD04, BD05 e
"Encerrar sessão" da validação web.

---

### HU03. Cadastrar e classificar resíduo

**Como** Rafael, **quero** cadastrar o meu notebook escolhendo a categoria numa lista, **para**
não ter que saber de cabeça em que tipo de lixo ele se encaixa.

**Por que importa:** na pesquisa, **49,1%** das pessoas preferem identificar o item escolhendo
numa lista com exemplos, contra 20,8% que preferem digitar o nome.

**Critérios de aceitação**

1. **Dado** que o Rafael está logado, **quando** ele escolhe a categoria "Computadores e
   Notebooks", informa a quantidade e uma descrição opcional e salva, **então** o resíduo é
   cadastrado como Disponível, ligado a ele, com um código gerado pelo sistema.
2. **Dado** que o resíduo é um computador, **quando** o código é gerado, **então** o resto da
   divisão do código por 5 é 0 (a regra de cada categoria está na própria tela).
3. **Dado** que ele tenta informar o código à mão, **quando** olha o campo, **então** o campo está
   bloqueado com "Gerado ao salvar".
4. **Dado** que a quantidade é zero ou negativa, ou a categoria não foi escolhida, **quando** ele
   tenta salvar, **então** o sistema recusa com mensagem.

**Regras:** RN03, RN14.
**No projeto:** UC05 · tela [`05-cadastrar-residuo`](prints/05-cadastrar-residuo.png) · testes
T01 a T05, BD07, BD11.

---

### HU04. Gerenciar meus resíduos

**Como** Mariana, **quero** consultar a lista dos meus resíduos e excluir algum, **para** manter
só o que eu realmente vou descartar.

**Critérios de aceitação**

1. **Dado** que a Mariana tem resíduos cadastrados, **quando** abre Meus resíduos, **então** vê só
   os dela, com código, categoria, descrição, quantidade e situação.
2. **Dado** que um resíduo está Disponível, **quando** ela exclui e confirma, **então** ele some da
   lista.
3. **Dado** que um resíduo está Em solicitação ou Descartado, **quando** ela tenta excluir,
   **então** o sistema recusa.
4. **Dado** que outra pessoa tenta mexer num resíduo da Mariana, **quando** a ação chega no
   servidor, **então** o sistema responde "Você só pode alterar os seus resíduos".

A edição de quantidade e descrição existe nas regras do sistema (`GerenciarResiduosService.editar`
e no menu do terminal), mas ainda não tem tela no site.

**Regras:** RN14, RN15.
**No projeto:** UC06, UC07 · tela [`06-meus-residuos`](prints/06-meus-residuos.png) · testes
T06, T07, T19, BD08 a BD10.

---

### HU05. Consultar ponto de coleta

**Como** Mariana, **quero** ver qual ponto de coleta fica mais perto do meu bairro, com o
endereço, **para** levar meus eletrônicos sem ficar procurando na internet.

**Por que importa:** **67,9%** das pessoas da pesquisa não sabem onde fica um ponto de coleta de
eletrônicos na região, e **73,6%** querem consultar o endereço antes de sair de casa. Uma das
sugestões abertas pediu exatamente "um aplicativo com indicação do lugar mais próximo".

**Critérios de aceitação**

1. **Dado** que a Mariana mora no Setor Bueno e existem os 5 ecopontos cadastrados, **quando** ela
   abre Ponto mais próximo, **então** o sistema mostra o Ecoponto Faiçalville, com o endereço,
   em destaque, e a lista dos outros pontos abaixo.
2. **Dado** que o caminho mais curto passa por outros bairros, **quando** o sistema calcula,
   **então** ele usa a soma das distâncias de carro do grafo de 19 bairros (Dijkstra), e não a
   distância em linha reta.
3. **Dado** que não há nenhum ponto cadastrado, **quando** ela abre a tela, **então** o sistema
   avisa que não há pontos, sem erro.

**Regras:** RN11, RN16.
**No projeto:** UC08, UC09 · telas [`07-ponto-mais-proximo`](prints/07-ponto-mais-proximo.png) e
[`08-pontos-coleta`](prints/08-pontos-coleta.png) · testes T12 a T15, BD26 ·
[`GrafoBairros.md`](GrafoBairros.md).

---

### HU06. Solicitar descarte

**Como** Antônio, **quero** pedir que a equipe venha buscar os celulares antigos, **para** não
precisar atravessar a cidade carregando os aparelhos.

**Por que importa:** **32,1%** das pessoas preferem solicitar a retirada em casa. Na pesquisa,
**32,1%** guardaram em casa o último eletrônico que deixaram de usar e **18,9%** jogaram no lixo
comum: o pedido de retirada tira o eletrônico da gaveta sem passar pelo lixo.

**Critérios de aceitação**

1. **Dado** que o Antônio tem resíduos Disponíveis, **quando** ele marca um ou mais e envia,
   **então** cada resíduo vira uma solicitação Pendente, no fim da fila, e o resíduo passa para
   Em solicitação.
2. **Dado** que um resíduo já está numa solicitação Pendente ou Em rota, **quando** ele abre a
   tela, **então** esse resíduo não aparece para ser escolhido, e se o pedido chegar mesmo assim,
   o servidor recusa.
3. **Dado** que alguém tenta pedir o descarte de um resíduo que não é seu, **quando** o pedido
   chega no servidor, **então** é recusado com "Você só pode pedir descarte dos seus resíduos".
4. **Dado** que o banco falha no meio da gravação, **quando** o pedido é desfeito, **então** o
   resíduo continua Disponível (nada fica pela metade).

**Regras:** RN13, RN14. Pedido e resíduo são gravados na mesma transação
([ADR-097](ADRs/ADR-097.md)).
**No projeto:** UC10 · tela [`09-solicitar-descarte`](prints/09-solicitar-descarte.png) · testes
T16 a T18, BD13, BD20 e "Pedido duplicado" e "Falha de gravação" da validação web · diagramas de
[atividades](Diagramas/02-atividades-solicitacao-descarte.md) e
[sequência](Diagramas/03-sequencia-solicitacao-descarte.md).

---

### HU07. Acompanhar e cancelar pedido

**Como** solicitante (Antônio ou Rafael), **quero** ver em que situação está o meu pedido e
quantas pessoas estão na frente, e cancelar enquanto ninguém saiu para buscar, **para** saber
quando a equipe deve aparecer e poder desistir se eu mesmo levar o aparelho ao ecoponto.

**Critérios de aceitação**

1. **Dado** que o Antônio fez um pedido, **quando** abre Minhas solicitações, **então** vê só os
   pedidos dele, com a situação (Pendente, Em rota, Concluída ou Cancelada) e filtros por
   situação.
2. **Dado** que o pedido está Pendente, **quando** ele abre o detalhe, **então** vê a linha do
   tempo e a posição na fila, contando só os pedidos pendentes que chegaram antes.
3. **Dado** que a equipe pegou o pedido, **quando** ele abre a tela de novo, **então** o pedido
   aparece como Em rota, e depois como Concluída.
4. **Dado** que o pedido do Rafael está Pendente, **quando** ele cancela e confirma, **então** o
   pedido vira Cancelada e o resíduo volta a Disponível.
5. **Dado** que o pedido já está Em rota ou Concluída, **quando** o Rafael tenta cancelar,
   **então** o sistema recusa.
6. **Dado** que o pedido é de outra pessoa, **quando** alguém tenta ver ou cancelar, **então** o
   pedido não aparece no histórico e o cancelamento é recusado (HTTP 403).

O gerente também pode cancelar um pedido Em rota (RN12), pela tela Todas as solicitações. Isso
está na [HU09](#hu09-administrar-equipe-e-pontos-de-coleta).

**Regras:** RN04, RN12, RN13.
**No projeto:** UC11, UC12 · telas [`10-minhas-solicitacoes`](prints/10-minhas-solicitacoes.png)
e [`10b-detalhe-pedido`](prints/10b-detalhe-pedido.png) · testes T20 a T22, T24, T30, BD14,
BD15, BD19 e "Privacidade do histórico" e "Cancelamento pelo dono" da validação web ·
[diagrama de estados](Diagramas/06-estados.md).

---

## Histórias da equipe de coleta

### HU08. Atender a fila de descarte

**Como** Lucas, funcionário, **quero** pegar sempre o pedido mais antigo da fila e marcar quando
terminei a coleta, **para** atender todo mundo de forma justa e manter o usuário informado.

**Critérios de aceitação**

1. **Dado** que há pedidos Pendentes, **quando** o Lucas abre a Fila de coletas, **então** vê em
   destaque o próximo da fila, os pedidos Em rota e os que estão aguardando, nessa ordem.
2. **Dado** que ele clica em Iniciar rota, **quando** o sistema atende, **então** o pedido mais
   antigo vira Em rota e a ação fica registrada no log com o nome dele.
3. **Dado** que ele recolheu o eletrônico, **quando** clica em Concluir coleta, **então** o pedido
   vira Concluída, o resíduo vira Descartado e a ação vai para o log.
4. **Dado** que um pedido não está Em rota, **quando** alguém tenta concluir, **então** o sistema
   recusa.
5. **Dado** que o servidor foi reiniciado, **quando** o Lucas abre a fila, **então** a ordem dos
   pedidos continua a mesma.
6. **Dado** que um usuário comum tenta pegar ou concluir um pedido, **quando** a ação chega no
   servidor, **então** é recusada (HTTP 403).

**Regras:** RN05, RN13. A fila é uma `FilaEncadeada` (quem entra primeiro sai primeiro).
**No projeto:** UC13 a UC15 · tela [`11-fila-coletas`](prints/11-fila-coletas.png) · testes T25 a
T28, T32, BD16 a BD18 e "Fila da equipe" da validação web.

---

## Histórias do gerente

### HU09. Administrar equipe e pontos de coleta

**Como** Helena, gerente, **quero** definir os cargos da equipe, manter os pontos de coleta e
acompanhar todos os pedidos, **para** manter a operação organizada e o ponto indicado às pessoas
sempre correto.

**Critérios de aceitação**

*Cargos*

1. **Dado** que a Helena busca um CPF que existe, **quando** escolhe o novo cargo e confirma,
   **então** o cargo muda e a pessoa passa a ver as telas daquele cargo.
2. **Dado** que a Helena busca o próprio CPF, **quando** tenta mudar o cargo, **então** o sistema
   recusa: ninguém muda o próprio cargo.
3. **Dado** que quem tenta mudar um cargo não é gerente, **quando** a ação chega no servidor,
   **então** é recusada.

*Pontos de coleta*

4. **Dado** que a Helena está logada como gerente, **quando** cadastra um ponto com nome, endereço
   e bairro, **então** ele aparece para todos e entra no cálculo do ponto mais próximo.
5. **Dado** que ela edita um ponto e deixa um campo em branco, **quando** salva, **então** o campo
   em branco mantém o valor de antes.
6. **Dado** que um funcionário ou usuário tenta cadastrar ou editar um ponto, **quando** a ação
   chega no servidor, **então** é recusada.

*Todos os pedidos*

7. **Dado** que a Helena abre Todas as solicitações, **quando** a página carrega, **então** vê os
   pedidos de todo mundo, com solicitante, resíduo, data e situação, e pode filtrar.
8. **Dado** que um pedido está Pendente ou Em rota, **quando** ela cancela, **então** ele vira
   Cancelada e o resíduo volta a Disponível. Se já está Concluída ou Cancelada, o sistema recusa.

Toda mudança de cargo, de ponto e todo cancelamento vão para o log com o nome dela (ver HU10).
Remover usuário e excluir ponto existem nas regras do sistema (service e terminal), mas ainda
não têm tela no site.

**Regras:** RN08, RN09, RN10, RN12, RN17.
**No projeto:** UC16, UC17, UC20, UC21 · telas [`13-alterar-cargo`](prints/13-alterar-cargo.png),
[`08-pontos-coleta`](prints/08-pontos-coleta.png) e
[`14-todas-solicitacoes`](prints/14-todas-solicitacoes.png) · testes T08 a T10, T23, T29, T31,
T37 a T39, BD21 a BD25.

---

### HU10. Consultar auditoria

**Como** Helena, **quero** consultar um registro das ações importantes, do mais recente para o
mais antigo, **para** saber quem fez o quê e quando, se algo der errado.

**Critérios de aceitação**

1. **Dado** que a equipe pegou e concluiu pedidos e a Helena cadastrou pontos, **quando** ela abre
   o Log de auditoria, **então** vê cada ação com data e hora, quem fez, a ação e o alvo, com o
   mais recente no topo.
2. **Dado** que um cargo foi alterado, **quando** a Helena abre o log, **então** vê quem alterou,
   quando, a pessoa, o cargo antigo e o novo.
3. **Dado** que um registro foi gravado, **quando** qualquer pessoa tenta alterar ou apagar,
   **então** não há como: o sistema só insere no log.
4. **Dado** que um funcionário ou usuário tenta abrir o log, **quando** a página carrega, **então**
   o acesso é negado.

**Regras:** RN07, RN10. O log é uma `PilhaEncadeada` (o mais novo fica no topo).
**No projeto:** UC22 · tela [`12-log-auditoria`](prints/12-log-auditoria.png) · testes T40 a T42.

---

## História do visitante

### HU11. Saber como preparar o eletrônico

**Como** Antônio, antes de ter conta, **quero** entender o que é o Echoes e ler, em linguagem
simples, o que fazer com o aparelho antes de entregar, **para** não entregar o celular com as
fotos da família nem estragar a bateria no caminho.

**Por que importa:** **45,3%** das pessoas querem saber como preparar o item antes de ir ao
ponto de coleta, e **56,6%** preferem usar sem criar conta.

**Critérios de aceitação**

1. **Dado** que o Antônio ainda não tem conta, **quando** ele abre a página Sobre o Echoes,
   **então** consegue ler a página inteira sem login.
2. **Dado** que ele está na página, **quando** rola até o guia, **então** vê a missão, a visão,
   os valores e os seis passos (ver se ainda dá para usar, apagar os dados, tirar pilhas e
   baterias, separar por tipo, cadastrar e levar ou pedir a retirada).
3. **Dado** que ele está logado, **quando** abre a página, **então** ela aparece no menu lateral e
   o menu completo continua aparecendo.

**Regras:** RNF01. Também atende à integração da Missão, Visão e Valores pedida em Administração.
**No projeto:** UC03 · tela [`03-sobre`](prints/03-sobre.png) · [ADR-100](ADRs/ADR-100.md).

---

## Sugestão para a parte individual da apresentação

O enunciado pede que cada integrante relacione **uma história** à modelagem e ao código,
justifique **uma decisão de design** e explique **um teste**. Uma divisão possível, para o grupo
ajustar como preferir:

| Integrante | História | Decisão (ADR) | Teste |
| --- | --- | --- | --- |
| Gilvan Pedro | HU06 Solicitar descarte | [ADR-097](ADRs/ADR-097.md) transação em cada gravação | "Falha de gravação" (validação web) |
| Sidney Emanuel | HU05 Ponto de coleta mais perto | [ADR-077](ADRs/ADR-077.md) Dijkstra a partir do bairro | T12 (Mariana, Setor Bueno) |
| Guilherme Scarcela | HU07 Acompanhar o pedido | [ADR-095](ADRs/ADR-095.md) API REST no lugar do Thymeleaf | "Privacidade do histórico" (validação web) |
| João Paulo | HU08 Atender a fila | [ADR-062](ADRs/ADR-062.md) fila encadeada | BD16 (fila depois de reiniciar) |
| Dários Suess | HU03 Cadastrar o eletrônico | [ADR-004](ADRs/ADR-004.md) código mod 5 | T02 e T03 (código pela categoria) |

Para cada uma, o caminho é: ler a história aqui, achar o caso de uso no
[diagrama](Diagramas/01-casos-de-uso.md), abrir a tela no sistema, mostrar o método no código
(o [diagrama de classes](Diagramas/04-classes.md) diz onde fica) e mostrar o teste passando.
