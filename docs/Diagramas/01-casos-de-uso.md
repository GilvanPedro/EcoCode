# Diagrama de casos de uso

Mostra quem usa o Echoes e o que cada um consegue fazer. O Mermaid não tem um tipo próprio para
casos de uso, então o diagrama usa um fluxograma: os atores ficam do lado de fora, os casos de uso
(em formato de pílula) ficam dentro do retângulo "Sistema Echoes".

## Atores

| Ator | Quem é |
| --- | --- |
| Visitante | Qualquer pessoa que abriu o site e ainda não entrou na conta |
| Usuário | Cidadão com conta. Cadastra os resíduos e pede o descarte |
| Funcionário | Equipe de coleta. Faz tudo que o usuário faz e ainda atende a fila |
| Gerente | Administra o sistema. Faz tudo que o funcionário faz e cuida de pontos, cargos e log |

A linha tracejada "também é" mostra a herança entre atores: o gerente também é funcionário, e o
funcionário também é usuário. Isso bate com o código, que só barra quem tem cargo `USUARIO` na fila
(RN05) e só libera para `GERENTE` o que é de gerente.

## Diagrama

```mermaid
flowchart LR
    VIS["Visitante"]
    USU["Usuário"]
    FUN["Funcionário"]
    GER["Gerente"]

    FUN -. também é .-> USU
    GER -. também é .-> FUN

    subgraph SIS["Sistema Echoes"]
        direction TB
        UC01(["UC01 Criar conta"])
        UC02(["UC02 Entrar no sistema"])
        UC03(["UC03 Ver a página Sobre"])

        UC04(["UC04 Editar o próprio perfil"])
        UC05(["UC05 Cadastrar resíduo"])
        UC06(["UC06 Editar ou excluir resíduo"])
        UC07(["UC07 Consultar meus resíduos"])
        UC08(["UC08 Consultar pontos de coleta"])
        UC09(["UC09 Ver ponto de coleta mais próximo"])
        UC10(["UC10 Solicitar descarte"])
        UC11(["UC11 Acompanhar minhas solicitações"])
        UC12(["UC12 Cancelar solicitação pendente"])

        UC13(["UC13 Ver fila de coletas"])
        UC14(["UC14 Pegar a próxima solicitação"])
        UC15(["UC15 Concluir coleta"])

        UC16(["UC16 Manter pontos de coleta"])
        UC17(["UC17 Alterar cargo pelo CPF"])
        UC18(["UC18 Cadastrar usuário com cargo"])
        UC19(["UC19 Remover usuário"])
        UC20(["UC20 Cancelar qualquer solicitação"])
        UC21(["UC21 Ver todas as solicitações"])
        UC22(["UC22 Consultar log de auditoria"])

        INC1(["Gerar código do resíduo"])
        INC2(["Calcular menor distância (Dijkstra)"])
        INC3(["Registrar ação no log"])
    end

    VIS --- UC01
    VIS --- UC02
    VIS --- UC03

    USU --- UC04
    USU --- UC05
    USU --- UC06
    USU --- UC07
    USU --- UC08
    USU --- UC09
    USU --- UC10
    USU --- UC11
    USU --- UC12

    FUN --- UC13
    FUN --- UC14
    FUN --- UC15

    GER --- UC16
    GER --- UC17
    GER --- UC18
    GER --- UC19
    GER --- UC20
    GER --- UC21
    GER --- UC22

    UC05 -. include .-> INC1
    UC09 -. include .-> INC2
    UC14 -. include .-> INC3
    UC15 -. include .-> INC3
    UC16 -. include .-> INC3
    UC17 -. include .-> INC3
    UC18 -. include .-> INC3
    UC19 -. include .-> INC3
    UC20 -. include .-> INC3
    UC09 -. extend .-> UC10

    classDef ator fill:#10291C,color:#ffffff,stroke:#10291C
    classDef uc fill:#E8F4EC,stroke:#1E7A46,color:#10291C
    classDef inc fill:#ffffff,stroke:#1E7A46,stroke-dasharray:4 3,color:#10291C
    class VIS,USU,FUN,GER ator
    class UC01,UC02,UC03,UC04,UC05,UC06,UC07,UC08,UC09,UC10,UC11,UC12,UC13,UC14,UC15,UC16,UC17,UC18,UC19,UC20,UC21,UC22 uc
    class INC1,INC2,INC3 inc
```

## Casos de uso e requisitos

| Caso de uso | Requisito | Regras de negócio |
| --- | --- | --- |
| UC01 Criar conta | RF01 | RN01, RN02, RN11, RN16 |
| UC02 Entrar no sistema | RF01 | RN06 (sessão de 30 dias) |
| UC03 Ver a página Sobre | (Administração: Missão, Visão e Valores) | |
| UC04 Editar o próprio perfil | RF01 | RN02 |
| UC05 Cadastrar resíduo | RF02 | RN03, RN14 |
| UC06 Editar ou excluir resíduo | RF02 | RN14, RN15 |
| UC07 Consultar meus resíduos | RF02 | RN14 |
| UC08 Consultar pontos de coleta | RF03 | |
| UC09 Ver ponto mais próximo | RF04 | RN11, RN16 |
| UC10 Solicitar descarte | RF05 | RN13, RN14 |
| UC11 Acompanhar minhas solicitações | RF06 | |
| UC12 Cancelar solicitação pendente | RF06 | RN04 |
| UC13 Ver fila de coletas | RF07 | RN05 |
| UC14 Pegar a próxima solicitação | RF07, RF08 | RN05 |
| UC15 Concluir coleta | RF07, RF08 | RN05, RN13 |
| UC16 Manter pontos de coleta | RF03, RF08 | RN05, RN17 |
| UC17 Alterar cargo pelo CPF | RF10, RF08 | RN08, RN09, RN10 |
| UC18 Cadastrar usuário com cargo | RF01, RF08 | |
| UC19 Remover usuário | RF01, RF08 | RN18 |
| UC20 Cancelar qualquer solicitação | RF07, RF08 | RN12 |
| UC21 Ver todas as solicitações | RF07 | |
| UC22 Consultar log de auditoria | RF09 | RN05, RN07 |

## Como ler os "include" e "extend"

- **include**: o caso de uso sempre chama o outro. Toda vez que o gerente altera um cargo, por
  exemplo, o sistema grava a ação no log. Não tem como pular.
- **extend**: o caso de uso pode ser chamado de vez em quando. Na tela de solicitar descarte o
  sistema já mostra o ponto mais próximo, mas o pedido funciona mesmo se não houver ponto
  cadastrado.

## Observação sobre o código atual

Alguns casos de uso estão prontos no back-end (no `Service`), mas ainda não têm tela no site:

- UC18 Cadastrar usuário com cargo: só pela tela de terminal (`TelaGerenciarUsuariosTerminal`).
- UC19 Remover usuário: existe `GerenciarUsuariosService.remover`, mas não há rota na API.
- UC16, parte de excluir ponto: existe `GerenciarPontoColetaService.excluir`, mas não há rota
  `DELETE /api/pontos/{id}`.
