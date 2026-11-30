# Diagrama de classes

O projeto tem muitas classes, e um diagrama só com todas fica ilegível. Por isso são três:

1. **Domínio**: as entidades e os enums, que são o "vocabulário" do sistema (usuário, resíduo,
   solicitação...).
2. **Camadas**: como o controller, os services, os repositories e o banco se ligam.
3. **Estruturas de dados e utilitários**: onde entram a fila, a pilha, a AVL, o grafo com o
   Dijkstra e as classes de apoio.

Os atributos e métodos são os do código atual (pacote `backend_ecocode`). Getters e setters simples
foram omitidos para caber.

## 1. Domínio (Domain/Entities e Domain/Enums)

```mermaid
classDiagram
    direction LR

    class Usuario {
        -UUID id
        -String nomeCompleto
        -String cpf
        -String email
        -String senhaCriptografada
        -CargoUsuario cargoUsuario
        -LocalDate dataNascimento
        -Bairro bairro
        +getDataNascimento() String
        +setBairro(Bairro)
    }

    class Residuo {
        -UUID id
        -UUID usuarioId
        -String codigo
        -TipoResiduo tipo_residuo
        -int quantidade
        -String descricao
        -StatusResiduo status
        +getCategoriaResiduo() String
        +setStatus(StatusResiduo)
    }

    class Solicitacao {
        -UUID id
        -UUID usuarioId
        -UUID residuoId
        -StatusSolicitacao status
        -LocalDateTime dataSolicitacao
        +iniciarRota()
        +finalizarRota()
        +cancelarRota()
        +cancelarPorGerente()
    }

    class PontoColeta {
        -UUID id
        -String nome
        -String endereco
        -Bairro bairro
    }

    class RegistroLog {
        -UUID id
        -UUID usuarioId
        -String nomeUsuario
        -LocalDateTime dataRegistro
        -AcaoLog acaoLog
        -String alvo
    }

    class Sessao {
        -String token
        -UUID usuarioId
        -LocalDateTime expiraEm
        +estaVencida() boolean
    }

    class CargoUsuario {
        <<enumeration>>
        GERENTE
        FUNCIONARIO
        USUARIO
    }

    class Bairro {
        <<enumeration>>
        SETOR_CENTRAL
        SETOR_BUENO
        JARDIM_GOIAS
        ...19 bairros
        +getDescricao() String
    }

    class TipoResiduo {
        <<enumeration>>
        COMPUTADORES
        CELULARES
        CABOS
        BATERIAS
        OUTROS
        -byte resto
        +getDescricao() String
    }

    class StatusResiduo {
        <<enumeration>>
        DISPONIVEL
        EM_SOLICITACAO
        DESCARTADO
    }

    class StatusSolicitacao {
        <<enumeration>>
        PENDENTE
        EM_ROTA
        CONCLUIDA
        CANCELADA
    }

    class AcaoLog {
        <<enumeration>>
        CADASTROU_USUARIO
        EDITOU_USUARIO
        PROMOVEU_USUARIO
        REMOVEU_USUARIO
        CADASTROU_PONTO
        EDITOU_PONTO
        EXCLUIU_PONTO
        PEGOU_SOLICITACAO
        CONCLUIU_SOLICITACAO
        CANCELOU_SOLICITACAO
    }

    Usuario "1" <-- "0..*" Residuo : dono (usuarioId)
    Usuario "1" <-- "0..*" Solicitacao : solicitante (usuarioId)
    Residuo "1" <-- "0..*" Solicitacao : residuoId
    Usuario "1" <-- "0..*" RegistroLog : quem fez (usuarioId)
    Usuario "1" <-- "0..*" Sessao : usuarioId

    Usuario --> CargoUsuario
    Usuario --> Bairro
    PontoColeta --> Bairro
    Residuo --> TipoResiduo
    Residuo --> StatusResiduo
    Solicitacao --> StatusSolicitacao
    RegistroLog --> AcaoLog
```

### Pontos para explicar

- As ligações entre entidades são feitas pelo **id** (`usuarioId`, `residuoId`), e não guardando
  o objeto inteiro. É o mesmo jeito das chaves estrangeiras no banco (`id_usuario`, `id_residuo`).
- Um resíduo pode aparecer em **várias** solicitações ao longo do tempo (uma cancelada e depois
  uma nova), mas só uma **ativa** por vez (RN13). Quem garante isso é o `StatusResiduo`.
- As regras de troca de status ficam dentro da própria `Solicitacao` (`iniciarRota`,
  `finalizarRota`, `cancelarRota`, `cancelarPorGerente`). Assim nenhuma outra classe consegue pular
  de Pendente direto para Concluída.
- `TipoResiduo` guarda o `resto` (0 a 4) usado para conferir a categoria pelo código do resíduo
  (código mod 5).

## 2. Camadas do sistema

```mermaid
classDiagram
    direction TB

    class EcoCodeController {
        <<RestController /api>>
        -Instanciador app
        -PersistenciaBancoSessao sessoes
        -gravar(operacao) T
        -atual(req) Usuario
        +solicitar(Pedido, req) Solicitacao
        +pegar(req) Solicitacao
        +concluir(id, req) Solicitacao
        +cancelar(id, req) Solicitacao
    }

    class Instanciador {
        cria e liga todos os objetos
        +getUsuariosService()
        +getResiduosService()
        +getSolicitacoesService()
        +getPontoColetaService()
        +getLogService()
    }

    class GerenciarUsuariosService {
        +cadastrar(...) Usuario
        +cadastroGerente(quem, ...) Usuario
        +editar(usuarioLogado, ...) Usuario
        +promoverUsuario(gerente, cpf, cargo) Usuario
        +remover(quem, cpf)
    }
    class GerenciarResiduosService {
        +salvar(dono, tipo, qtd, desc) Residuo
        +editar(quem, codigo, qtd, desc) Residuo
        +excluir(quem, codigo)
        +alterarStatus(id, status)
        +listarDoUsuario(usuarioId) List
    }
    class GerenciarSolicitacoesService {
        -FilaEncadeada~Solicitacao~ filaPendentes
        -Map emRota
        +solicitar(solicitante, residuoId) Solicitacao
        +pegarProxima(coletor) Solicitacao
        +concluir(coletor, id) Solicitacao
        +cancelar(quem, id) Solicitacao
        +posicaoNaFila(id) int
    }
    class GerenciarPontoColetaService {
        -Grafo~Bairro~ grafo
        +cadastrar(quem, nome, end, bairro) PontoColeta
        +editar(quem, id, ...) PontoColeta
        +excluir(quem, id)
        +pontoMaisProximo(usuario) PontoColeta
    }
    class GerenciarLogService {
        +registrar(quem, acao, alvo)
        +listar(quemConsulta) List
    }

    class GerenciarUsuariosRepository {
        -Map~String,Usuario~ usuarios
    }
    class GerenciarResiduosRepository {
        -ArvoreAVL~String,Residuo~ residuos
    }
    class GerenciarSolicitacoesRepository {
        -Map~UUID,Solicitacao~ solicitacoes
    }
    class GerenciarPontoColetaRepository {
        -Map~UUID,PontoColeta~ pontos
    }
    class GerenciarLogRepository {
        -PilhaEncadeada~RegistroLog~ pilha
    }

    class Persistencia~T~ {
        <<interface>>
        +carregar() List~T~
        +salvar(List~T~ itens)
    }
    class PersistenciaBancoX {
        uma classe por tabela:
        Usuario, Residuo, Solicitacao,
        PontoColeta e Log
    }
    class PersistenciaBancoSessao {
        +salvar(Sessao)
        +buscar(token) Sessao
        +apagar(token)
    }
    class ConexaoBanco {
        lê DB_URL, DB_USUARIO, DB_SENHA do .env
        +emTransacao(operacao) T
        +abrir() Acesso
    }

    EcoCodeController --> Instanciador
    EcoCodeController --> PersistenciaBancoSessao
    EcoCodeController ..> ConexaoBanco : abre a transação

    Instanciador *-- GerenciarUsuariosService
    Instanciador *-- GerenciarResiduosService
    Instanciador *-- GerenciarSolicitacoesService
    Instanciador *-- GerenciarPontoColetaService
    Instanciador *-- GerenciarLogService

    GerenciarSolicitacoesService --> GerenciarResiduosService
    GerenciarSolicitacoesService --> GerenciarLogService
    GerenciarUsuariosService --> GerenciarLogService
    GerenciarPontoColetaService --> GerenciarLogService

    GerenciarUsuariosService --> GerenciarUsuariosRepository
    GerenciarResiduosService --> GerenciarResiduosRepository
    GerenciarSolicitacoesService --> GerenciarSolicitacoesRepository
    GerenciarPontoColetaService --> GerenciarPontoColetaRepository
    GerenciarLogService --> GerenciarLogRepository

    GerenciarUsuariosRepository --> Persistencia
    GerenciarResiduosRepository --> Persistencia
    GerenciarSolicitacoesRepository --> Persistencia
    GerenciarPontoColetaRepository --> Persistencia
    GerenciarLogRepository --> Persistencia

    Persistencia <|.. PersistenciaBancoX
    PersistenciaBancoX ..> ConexaoBanco
    PersistenciaBancoSessao ..> ConexaoBanco
```

`PersistenciaBancoX` é um resumo: no código são cinco classes (`PersistenciaBancoUsuario`,
`PersistenciaBancoResiduo`, `PersistenciaBancoSolicitacao`, `PersistenciaBancoPontoColeta` e
`PersistenciaBancoLog`), todas implementando `Persistencia<T>` do mesmo jeito.

## 3. Estruturas de dados e utilitários

```mermaid
classDiagram
    direction LR

    class No~T~ {
        -T valor
        -No~T~ proximoNo
    }
    class FilaEncadeada~T~ {
        -No~T~ inicio
        -No~T~ fim
        -int tamanho
        +enfileirar(T)
        +desenfileirar() T
        +espiar() T
        +listar() List~T~
    }
    class PilhaEncadeada~T~ {
        -No~T~ topo
        -int tamanho
        +empilhar(T)
        +desempilhar() T
        +listar() List~T~
    }
    class NoAVL~K,V~ {
        -K chave
        -V valor
        -int altura
        -NoAVL esquerda
        -NoAVL direita
    }
    class ArvoreAVL~K,V~ {
        -NoAVL raiz
        -int tamanho
        +inserir(K, V)
        +buscar(K) V
        +remover(K)
        +emOrdem() List~V~
        -rotacaoDireita(y)
        -rotacaoEsquerda(x)
        -balancear(no)
    }
    class Grafo~T~ {
        -Map adjacencias
        +adicionarVertice(T)
        +adicionarAresta(origem, destino, distancia)
        +getVizinhos(T) Map
    }
    class Dijkstra~T~ {
        -Map distancias
        -Set visitados
        +calcular(origem) Map
    }
    class GrafoBairros {
        +criar()$ Grafo~Bairro~
    }

    class GerenciarSolicitacoesService
    class GerenciarResiduosRepository
    class GerenciarLogRepository
    class GerenciarPontoColetaService

    class Senhas {
        +proteger(senha)$ String
        +confere(senha, salvo)$ boolean
    }
    class CifraAfim {
        alfabeto de 62 símbolos
        +cifraAfim(mensagem) String
        +descriptografarMensagemAfim(mensagem) String
    }
    class LogarUsuario {
        +logarUsuario(email, senha) Usuario
    }
    class GerarCodigoResiduo {
        +gerarCodigo(tipo) String
    }
    class GerenciarUsuariosService
    class GerenciarResiduosService

    FilaEncadeada *-- No
    PilhaEncadeada *-- No
    ArvoreAVL *-- NoAVL

    GerenciarSolicitacoesService *-- FilaEncadeada : fila de pendentes
    GerenciarResiduosRepository *-- ArvoreAVL : índice por código
    GerenciarLogRepository *-- PilhaEncadeada : mais recente no topo
    GerenciarPontoColetaService --> Grafo : bairros
    GerenciarPontoColetaService ..> Dijkstra : ponto mais próximo
    Dijkstra --> Grafo
    GrafoBairros ..> Grafo : monta 19 bairros

    LogarUsuario ..> Senhas
    GerenciarUsuariosService ..> Senhas
    Senhas ..> CifraAfim : senhas antigas
    GerenciarResiduosService ..> GerarCodigoResiduo
```

### Como ler as setas

| Seta | Significa | Exemplo |
| --- | --- | --- |
| `A --> B` | A guarda uma referência a B (associação) | o service de solicitações tem o service de resíduos |
| `A *-- B` | B é parte de A e nasce com ele (composição) | a fila nasce dentro do service de solicitações |
| `A ..> B` | A só usa B de passagem (dependência) | o service de pontos cria um `Dijkstra` a cada consulta |
| `A <\|.. B` | B implementa a interface A | `PersistenciaBancoResiduo` implementa `Persistencia<Residuo>` |

### Pontos para explicar

- **Camadas**: o controller recebe a requisição HTTP, o service aplica as regras de negócio, o
  repository guarda em memória e manda gravar, e a persistência fala com o MySQL. Cada camada só
  conversa com a de baixo.
- **Interfaces**: cada service e repository implementa uma interface em `Domain/Interfaces`
  (por exemplo `ServiceSolicitacoesInterface`). Elas ficaram fora do desenho para não dobrar o
  número de caixas.
- **Estruturas de dados no lugar certo**: a AVL indexa os resíduos pelo código, a fila guarda a
  ordem de chegada das solicitações, a pilha deixa o log mais recente no topo e o grafo com o
  Dijkstra acha o ponto mais próximo.
- **Trocar o banco é uma linha**: o repository só conhece `Persistencia<T>`. Para voltar ao JSON
  basta trocar `new PersistenciaBancoResiduo()` por `new PersistenciaArquivo<>(...)`.
- **Senhas**: no código atual a classe `Senhas` protege a senha com PBKDF2 (hash com sal). Senhas
  antigas, gravadas com a Cifra Afim, ainda são aceitas no login.
