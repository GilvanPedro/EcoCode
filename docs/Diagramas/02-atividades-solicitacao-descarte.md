# Diagrama de atividades: solicitação de descarte

Mostra o caminho completo de um pedido de descarte, do momento em que a pessoa abre a tela até o
resíduo ser recolhido. Cada coluna (raia) é quem faz o passo: o usuário, o sistema e a equipe de
coleta (funcionário ou gerente).

Pense numa senha de padaria: a pessoa pede a senha (solicitação Pendente), espera a vez olhando o
painel (posição na fila), o atendente chama o próximo (Em rota) e entrega o pedido (Concluída). Se
a pessoa desiste antes de ser chamada, a senha é cancelada.

## Diagrama

```mermaid
flowchart TB
    INICIO((" ")):::inicio

    subgraph RU["Usuário"]
        direction TB
        U1["Entra no sistema"]
        U2["Abre a tela Solicitar descarte"]
        U3["Cadastra um resíduo<br/>(tipo, quantidade, descrição)"]
        U4["Marca um ou mais resíduos disponíveis"]
        U5["Confirma o pedido"]
        U6["Acompanha a solicitação<br/>em Minhas solicitações"]
        U7{"Quer cancelar?"}
        U8["Cancela o pedido"]
        U9["Entrega o resíduo ao coletor"]
    end

    subgraph RS["Sistema Echoes"]
        direction TB
        S1{"Sessão válida?<br/>(RN06)"}
        S2["Lista os resíduos DISPONÍVEIS do usuário<br/>e mostra o ponto mais próximo (Dijkstra)"]
        S3{"Tem resíduo<br/>disponível?"}
        S4["Gera o código do resíduo (RN03)<br/>e grava com status DISPONÍVEL"]
        S5{"Resíduo é do usuário<br/>e está DISPONÍVEL?<br/>(RN13, RN14)"}
        S6["Recusa o pedido<br/>e mostra a mensagem de erro"]
        S7["Cria a solicitação PENDENTE<br/>e muda o resíduo para EM SOLICITAÇÃO"]
        S8["Grava no banco (transação)<br/>e coloca no fim da fila"]
        S9["Mostra status e posição na fila"]
        S10{"Ainda está<br/>PENDENTE? (RN04)"}
        S11["Muda para CANCELADA<br/>e o resíduo volta a DISPONÍVEL"]
        S12["Muda para EM ROTA<br/>e registra no log"]
        S13["Muda para CONCLUÍDA, resíduo DESCARTADO<br/>e registra no log"]
        S14["Recusa o cancelamento"]
    end

    subgraph RE["Funcionário ou gerente"]
        direction TB
        E1["Abre a fila de coletas"]
        E2["Pega a próxima solicitação"]
        E3["Vai até o endereço e recolhe"]
        E4["Marca a coleta como concluída"]
    end

    FIM1((" ")):::fim
    FIM2((" ")):::fim

    INICIO --> U1 --> S1
    S1 -- não --> U1
    S1 -- sim --> U2 --> S2 --> S3
    S3 -- não --> U3 --> S4 --> S2
    S3 -- sim --> U4 --> U5 --> S5
    S5 -- não --> S6 --> U2
    S5 -- sim --> S7 --> S8 --> S9 --> U6 --> U7
    U7 -- sim --> U8 --> S10
    S10 -- sim --> S11 --> FIM1
    S10 -- não --> S14 --> U6
    U7 -- não --> E1 --> E2 --> S12 --> E3 --> U9 --> E4 --> S13 --> FIM2

    classDef inicio fill:#10291C,stroke:#10291C
    classDef fim fill:#10291C,stroke:#1E7A46,stroke-width:4px
    classDef passo fill:#E8F4EC,stroke:#1E7A46,color:#10291C
    classDef decisao fill:#ffffff,stroke:#1E7A46,color:#10291C
    class U1,U2,U3,U4,U5,U6,U8,U9,S2,S4,S6,S7,S8,S9,S11,S12,S13,S14,E1,E2,E3,E4 passo
    class S1,S3,S5,S10,U7 decisao
    style RU fill:#F7FBF8,stroke:#1E7A46
    style RS fill:#F7FBF8,stroke:#1E7A46
    style RE fill:#F7FBF8,stroke:#1E7A46
```

## Passo a passo em texto

1. O usuário entra. Se a sessão venceu (mais de 30 dias, RN06), ele precisa fazer login de novo.
2. Na tela Solicitar descarte, o sistema mostra só os resíduos dele que estão **Disponíveis** e,
   ao lado, o ponto de coleta mais próximo do bairro dele.
3. Se não houver resíduo disponível, ele cadastra um. O código é gerado pelo sistema (RN03).
4. Ele marca os resíduos e confirma. Para cada resíduo marcado o front faz um pedido separado,
   porque cada solicitação guarda um resíduo só.
5. O sistema confere se o resíduo é dele (RN14) e se ainda está disponível (RN13). Se não for, o
   pedido é recusado com a mensagem do erro.
6. Se passar, a solicitação nasce **Pendente**, o resíduo vira **Em solicitação**, tudo é gravado
   numa transação no MySQL e o pedido entra no fim da fila (`FilaEncadeada`).
7. Na tela Minhas solicitações, o usuário vê o status e a posição na fila.
8. Enquanto o pedido está Pendente, ele pode cancelar (RN04). O resíduo volta a ficar disponível.
9. Do outro lado, um funcionário ou gerente pega a próxima da fila. A solicitação vira **Em rota**
   e a ação vai para o log.
10. Depois de recolher, ele conclui. A solicitação vira **Concluída**, o resíduo vira
    **Descartado** e a ação vai para o log.

O gerente também pode cancelar um pedido Em rota (RN12). Esse caminho aparece no
[diagrama de estados](06-estados.md) para não poluir este aqui.
