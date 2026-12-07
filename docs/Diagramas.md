# Diagramas UML do Echoes

Os diagramas ficam na pasta [`Diagramas/`](Diagramas/README.md), um arquivo Mermaid por
diagrama ([ADR-102](ADRs/ADR-102.md)). Esta página junta todos num lugar só, já em imagem, para
quem quer bater o olho sem abrir arquivo por arquivo. A explicação de cada um está no
[README da pasta](Diagramas/README.md) e no próprio arquivo `.md` de cada diagrama.

| Diagrama | Arquivo | Responde a pergunta |
| --- | --- | --- |
| Casos de uso | [01-casos-de-uso.md](Diagramas/01-casos-de-uso.md) | Quem usa o sistema e o que cada um pode fazer? |
| Atividades | [02-atividades-solicitacao-descarte.md](Diagramas/02-atividades-solicitacao-descarte.md) | Quais passos acontecem num pedido de descarte, do começo ao fim? |
| Sequência | [03-sequencia-solicitacao-descarte.md](Diagramas/03-sequencia-solicitacao-descarte.md) | Quais classes conversam entre si nesse pedido, e em que ordem? |
| Classes | [04-classes.md](Diagramas/04-classes.md) | Como o código está organizado? |
| Implantação | [05-implantacao.md](Diagramas/05-implantacao.md) | Onde cada parte roda, e como colocar para funcionar? |
| Estados (extra) | [06-estados.md](Diagramas/06-estados.md) | Por quais status passam a solicitação e o resíduo? |

Os de atividades e de sequência mostram o fluxo de solicitação de descarte, como pede o
enunciado do PI.

## 1. Casos de uso

Quatro atores (visitante, usuário, funcionário e gerente) e 22 casos de uso, cada um ligado ao
requisito e às regras de negócio.

![Casos de uso](Diagramas/imagens/01-casos-de-uso.png)

## 2. Atividades: solicitação de descarte

O pedido de descarte em raias: o que o usuário faz, o que o sistema confere e o que a equipe faz.

![Atividades](Diagramas/imagens/02-atividades-solicitacao-descarte.png)

## 3. Sequência: solicitação de descarte

As classes conversando no pedido, com a transação e as rejeições pelas regras RN13 e RN14.

![Sequência, parte 1](Diagramas/imagens/03-sequencia-solicitacao-descarte-1.png)

![Sequência, parte 2](Diagramas/imagens/03-sequencia-solicitacao-descarte-2.png)

![Sequência, parte 3](Diagramas/imagens/03-sequencia-solicitacao-descarte-3.png)

## 4. Classes

Domínio, camadas e estruturas de dados feitas pelo grupo.

![Classes: domínio](Diagramas/imagens/04-classes-1.png)

![Classes: camadas](Diagramas/imagens/04-classes-2.png)

![Classes: estruturas de dados](Diagramas/imagens/04-classes-3.png)

## 5. Implantação

Navegador, servidor Spring Boot (porta 8080) e MySQL 8 (porta 3306). O passo a passo para rodar
está em [05-implantacao.md](Diagramas/05-implantacao.md).

![Implantação](Diagramas/imagens/05-implantacao.png)

## 6. Estados (extra)

O ciclo de vida da solicitação e do resíduo.

![Estados da solicitação](Diagramas/imagens/06-estados-1.png)

![Estados do resíduo](Diagramas/imagens/06-estados-2.png)
