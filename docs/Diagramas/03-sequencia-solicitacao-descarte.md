# Diagrama de sequência: solicitação de descarte

O diagrama de atividades mostra **o que** acontece. Este mostra **quem conversa com quem** dentro
do código, na ordem das chamadas. Os nomes das caixas são as classes de verdade do projeto, então dá
para abrir o arquivo e seguir junto.

São três partes: abrir a tela, enviar o pedido e acompanhar/atender o pedido.

## Parte 1: abrir a tela Solicitar descarte

```mermaid
sequenceDiagram
    autonumber
    actor U as Usuário
    participant F as Front<br/>solicitar-descarte.js
    participant C as EcoCodeController
    participant SB as PersistenciaBancoSessao
    participant RS as GerenciarResiduosService
    participant PS as GerenciarPontoColetaService
    participant D as Dijkstra

    U->>F: abre solicitar-descarte.html
    par resíduos do usuário
        F->>C: GET /api/residuos (cookie ecocode_session)
        C->>SB: buscar(token)
        SB-->>C: Sessao
        Note over C: atual(req): se a sessão não existe<br/>ou venceu, responde 401 (RN06)
        C->>RS: listarDoUsuario(usuario.id)
        RS-->>C: lista de Residuo
        C-->>F: 200 + JSON
    and ponto mais próximo
        F->>C: GET /api/pontos/proximo
        C->>PS: pontoMaisProximo(usuario)
        PS->>D: calcular(usuario.bairro)
        D-->>PS: distância até cada bairro
        PS-->>C: PontoColeta mais perto
        C-->>F: 200 + JSON
    end
    F-->>U: mostra só os resíduos DISPONÍVEIS<br/>e o ponto mais próximo
```

## Parte 2: enviar o pedido

```mermaid
sequenceDiagram
    autonumber
    actor U as Usuário
    participant F as Front<br/>solicitar-descarte.js
    participant C as EcoCodeController
    participant CB as ConexaoBanco
    participant SS as GerenciarSolicitacoesService
    participant RS as GerenciarResiduosService
    participant RR as GerenciarResiduosRepository<br/>(Árvore AVL)
    participant SR as GerenciarSolicitacoesRepository
    participant Q as FilaEncadeada
    participant DB as MySQL

    U->>F: marca o resíduo e confirma
    F->>C: POST /api/pedidos {residuoId}
    C->>C: atual(req) descobre quem está logado
    C->>CB: emTransacao(...)
    CB->>DB: abre conexão, autoCommit = false
    CB->>SS: solicitar(usuario, residuoId)
    SS->>RS: buscarPorId(residuoId)
    RS-->>SS: Residuo

    alt resíduo é de outra pessoa (RN14)
        SS-->>CB: AcessoNegadoException
        CB->>DB: rollback
        CB-->>C: repassa o erro
        C-->>F: 403 "Você só pode pedir descarte dos seus resíduos"
        F-->>U: mostra o aviso de erro
    else resíduo já está em solicitação ou descartado (RN13)
        SS-->>CB: IllegalArgumentException
        CB->>DB: rollback
        CB-->>C: repassa o erro
        C-->>F: 400 "Esse resíduo já está em uma solicitação..."
        F-->>U: mostra o aviso de erro
    else tudo certo
        SS->>SS: new Solicitacao(usuarioId, residuoId)<br/>status = PENDENTE
        SS->>RS: alterarStatus(residuoId, EM_SOLICITACAO)
        RS->>RR: editar(residuo)
        RR->>DB: grava os resíduos (upsert)
        SS->>SR: salvar(solicitacao)
        SR->>DB: grava as solicitações (upsert)
        SS->>Q: enfileirar(solicitacao)
        SS-->>CB: Solicitacao
        CB->>DB: commit
        CB-->>C: Solicitacao
        C-->>F: 200 + JSON da solicitação
        F-->>U: "Solicitação registrada" e vai para Minhas solicitações
    end
```

Se o banco der erro no meio, o `ConexaoBanco` desfaz tudo (rollback) e o controller recria o
`Instanciador`, recarregando a memória a partir do banco. Assim a fila e a árvore não ficam com
um pedido que não foi gravado. Isso resolve a pendência de transação que estava aberta na ADR-088.

## Parte 3: acompanhar e atender o pedido

```mermaid
sequenceDiagram
    autonumber
    actor U as Usuário
    actor E as Funcionário ou gerente
    participant C as EcoCodeController
    participant SS as GerenciarSolicitacoesService
    participant Q as FilaEncadeada
    participant RS as GerenciarResiduosService
    participant L as GerenciarLogService
    participant DB as MySQL

    U->>C: GET /api/pedidos
    C->>SS: listarDoUsuario(usuario.id)
    SS-->>C: solicitações do usuário
    C->>SS: posicaoNaFila(id) para cada PENDENTE
    SS->>Q: listar()
    Q-->>SS: pedidos na ordem de chegada
    SS-->>C: posição (1, 2, 3...)
    C-->>U: status e posição na fila

    E->>C: POST /api/pedidos/proximo
    C->>SS: pegarProxima(coletor)
    alt cargo USUARIO (RN05)
        SS-->>C: AcessoNegadoException
        C-->>E: 403 "Usuário não pode pegar uma solicitação"
    else funcionário ou gerente
        SS->>Q: desenfileirar() até achar uma PENDENTE
        Q-->>SS: Solicitacao
        SS->>SS: iniciarRota() status = EM_ROTA
        SS->>DB: atualiza a solicitação
        SS->>L: registrar(coletor, PEGOU_SOLICITACAO, id)
        L->>DB: INSERT no log
        C-->>E: solicitação em rota
    end

    E->>C: POST /api/pedidos/{id}/concluir
    C->>SS: concluir(coletor, id)
    SS->>SS: finalizarRota() status = CONCLUIDA
    SS->>DB: atualiza a solicitação
    SS->>RS: alterarStatus(residuoId, DESCARTADO)
    RS->>DB: atualiza o resíduo
    SS->>L: registrar(coletor, CONCLUIU_SOLICITACAO, id)
    L->>DB: INSERT no log
    C-->>E: solicitação concluída
    Note over U,C: na próxima vez que o usuário abrir a tela,<br/>o pedido aparece como Concluída
```

As chamadas de escrita da parte 3 também passam pelo `ConexaoBanco.emTransacao`, igual à parte 2.
Ficou de fora do desenho só para ele caber na tela.
