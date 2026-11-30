# Documentação do Echoes

Esta pasta guarda tudo o que explica o Echoes por fora do código: o que o sistema precisa fazer,
por que ele foi feito do jeito que foi, como foi testado, como ele está desenhado e de onde vieram
os dados do mapa de Goiânia. O README da raiz do projeto conta o que o sistema é e como rodar.
Aqui fica o resto.

O projeto se chamava EcoCode até 30/11/2026. O nome de produto agora é **Echoes**, e "ecocode"
ficou só nos identificadores do código, como o pacote `backend_ecocode` e o banco `EcoCode`
([ADR-099](ADRs/ADR-099.md)).

| | |
| --- | --- |
| **Projeto** | Echoes, Projeto Integrador (Grupo 05) |
| **Empresa** | ECHOES Ecopontos |
| **Equipe** | Gilvan Pedro, Sidney Emanuel, Guilherme Scarcela, João Paulo e Dários Suess |
| **Última atualização** | 30/11/2026 |
| **Entrega** | 05/12/2026 |
| **Apresentação** | 07/12/2026 |

## O que tem aqui

| Arquivo ou pasta | O que é | Quando abrir |
| --- | --- | --- |
| [`Requisitos.md`](Requisitos.md) | Requisitos funcionais (RF01 a RF10), não funcionais (RNF01 a RNF05) e regras de negócio (RN01 a RN18) | Para saber o que o sistema tem que fazer e qual regra cada parte cumpre |
| [`Diagramas/`](Diagramas/) | Diagramas UML em Mermaid: casos de uso, atividades, sequência, classes, implantação e estados, com um [README](Diagramas/README.md) explicando cada um e os PNG em `imagens/` | Para a parte de modelagem de Design de Software e para a apresentação |
| [`ADR.md`](ADR.md) | Índice geral das decisões de arquitetura: linha do tempo, temas, decisões que mudaram e pendências | Para achar uma decisão ou montar a parte de arquitetura do relatório |
| [`ADRs/`](ADRs/) | Os 102 ADRs, um arquivo por decisão, e o modelo [`ADR-template.md`](ADRs/ADR-template.md) | Para ler uma decisão inteira, com as alternativas e as consequências |
| [`Testes.md`](Testes.md) | Testes do fluxo principal, do banco e da integração web, com critério de aceitação, resultado, bugs e pendências | Para o entregável de testes e para conferir o que já foi validado |
| [`GrafoBairros.md`](GrafoBairros.md) | Os 19 bairros, as 40 arestas com a distância de carro do Google Maps e as distâncias esperadas do Dijkstra | Para explicar o ponto de coleta mais próximo |
| [`banco/EcoCode.sql`](banco/EcoCode.sql) | Script das seis tabelas do banco | Para criar o banco antes de rodar |
| [`PDF/`](PDF/) | Onde vai o PDF da documentação técnica de Design de Software | Ainda vazia |
| [`Referencias/`](Referencias/) | Enunciado do PI e materiais de apoio em PDF | Para conferir o que a disciplina pede |

## Por onde começar

Depende de quem está lendo:

- **Quem vai corrigir ou avaliar:** comece pelo [README da raiz](../README.md), depois
  [`Requisitos.md`](Requisitos.md), os [diagramas](Diagramas/README.md) e o
  [`Testes.md`](Testes.md). Os ADRs explicam o porquê de cada escolha.
- **Quem vai mexer no código:** leia o [diagrama de classes](Diagramas/04-classes.md), a parte de
  arquitetura do [README da raiz](../README.md) e os ADRs do tema que vai mexer, pelo
  [índice por tema](ADR.md#adrs-por-tema).
- **Quem vai apresentar:** a [linha do tempo das ADRs](ADR.md#linha-do-tempo) conta a história do
  projeto, o [diagrama de atividades](Diagramas/02-atividades-solicitacao-descarte.md) explica o
  fluxo principal em um slide, e o roteiro de demonstração está no
  [diagrama de implantação](Diagramas/05-implantacao.md#roteiro-de-demonstração-fluxo-principal).

## Como os documentos se ligam

```text
Requisitos.md  ──  o que o sistema precisa fazer (RF, RNF, RN)
      │
      ├──>  Diagramas/  ──  como o sistema está desenhado       (cada caso de uso cita o RF e as RN)
      │
      ├──>  ADRs/  ──  como e por que cada parte foi feita     (citam os RF, RNF e RN)
      │       └──>  ADR.md   índice de todas
      │
      ├──>  Testes.md  ──  prova de que cada regra funciona    (cada teste cita o RF ou RN)
      │
      └──>  GrafoBairros.md  ──  os dados do grafo usados no ponto mais próximo (RF04)
```

Um exemplo do caminho completo: a regra RN13 diz que um resíduo só pode estar numa solicitação
aberta por vez. O [ADR-071](ADRs/ADR-071.md) explica como isso virou o status do resíduo, o
[diagrama de estados](Diagramas/06-estados.md) mostra os status, o
[diagrama de sequência](Diagramas/03-sequencia-solicitacao-descarte.md) mostra onde o código
recusa o pedido repetido, e os testes T16, T17 e BD20 do [`Testes.md`](Testes.md) provam que
funciona.

## Situação dos documentos

| Documento | Situação |
| --- | --- |
| Requisitos | Completo. Revisado em 30/11 (RNF02 e RNF05 atendidos) |
| Diagramas UML | Completo (30/11): casos de uso, atividades e sequência da solicitação, classes, implantação e estados |
| ADRs | Atualizados até o ADR-102 (30/11). Próximo número livre: ADR-103 |
| Testes | Inclui a validação da integração web. Falta rodar a `Teste` inteira sobre o banco |
| Grafo dos bairros | Completo (19 bairros, 40 arestas) |
| Script do banco | Em `banco/EcoCode.sql` (as seis tabelas). Views, procedures, functions e triggers estão no documento de Banco de Dados II |
| Design de Software | Faltam histórias de usuário, `design.md` (problema, arquitetura e decisões), LGPD e o PDF |

## Regras para escrever aqui

- Português, em frases simples, como se estivesse explicando para um colega.
- O nome do produto é **Echoes**. "EcoCode" só aparece em identificadores do código e nos ADRs
  antigos.
- Datas em DD/MM/AAAA no texto e AAAA-MM-DD no campo "Data" dos ADRs.
- Nome dos integrantes sempre completo: Gilvan Pedro, Sidney Emanuel, Guilherme Scarcela, João
  Paulo e Dários Suess.
- Decisão nova vira ADR novo, a partir do [modelo](ADRs/ADR-template.md). ADR aceito não é
  reescrito: o antigo passa a "Substituída por ADR-XXX". Depois, acrescente a linha no
  [`ADR.md`](ADR.md).
- Teste novo entra no [`Testes.md`](Testes.md) com cenário, tipo (sucesso ou rejeição),
  critério de aceitação e resultado.
- Diagrama que mudar: atualize o bloco Mermaid e exporte o PNG de novo para `Diagramas/imagens/`.
- Ao citar uma regra, use o código dela (RF04, RN13), para dar para procurar.
