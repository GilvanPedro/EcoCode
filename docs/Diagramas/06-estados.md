# Diagramas de estados

Não é um dos diagramas obrigatórios, mas ajuda muito a explicar as regras de negócio. Ele mostra
por quais situações uma solicitação e um resíduo passam, e o que faz cada um mudar.

## Solicitação de descarte

```mermaid
stateDiagram-v2
    direction LR
    [*] --> Pendente : usuário solicita o descarte
    Pendente --> EmRota : funcionário ou gerente pega a próxima da fila
    EmRota --> Concluida : coletor conclui a coleta
    Pendente --> Cancelada : dono cancela (RN04) ou gerente cancela (RN12)
    EmRota --> Cancelada : só o gerente cancela (RN12)
    Concluida --> [*]
    Cancelada --> [*]

    EmRota : Em rota
    Concluida : Concluída
```

Na classe `Solicitacao`, cada seta é um método: `iniciarRota()`, `finalizarRota()`,
`cancelarRota()` (do dono) e `cancelarPorGerente()`. Se alguém tentar uma troca que não está no
desenho, como concluir um pedido que ainda está Pendente, o método lança um erro.

## Resíduo

```mermaid
stateDiagram-v2
    direction LR
    [*] --> Disponivel : usuário cadastra o resíduo
    Disponivel --> EmSolicitacao : entra numa solicitação
    EmSolicitacao --> Disponivel : a solicitação foi cancelada
    EmSolicitacao --> Descartado : a solicitação foi concluída
    Descartado --> [*]
    Disponivel --> [*] : dono exclui

    Disponivel : Disponível
    EmSolicitacao : Em solicitação
    note right of Disponivel
        Só neste estado o dono
        pode editar ou excluir (RN15)
    end note
```

Os dois diagramas andam juntos: é a mudança de status da solicitação que muda o status do resíduo.
É isso que garante a RN13 (um resíduo só pode estar em uma solicitação ativa por vez).
