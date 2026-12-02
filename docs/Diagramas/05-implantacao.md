# Diagrama de implantação

Mostra **onde** cada parte do Echoes roda e como elas se conectam. Na demonstração tudo roda no
mesmo notebook, mas o desenho separa as três peças porque cada uma poderia estar numa máquina
diferente sem mudar o código (só o `.env`).

## Diagrama

```mermaid
flowchart LR
    subgraph PC["Dispositivo do usuário (computador ou celular)"]
        direction TB
        NAV["Navegador web<br/>(Chrome, Edge, Firefox...)"]
        subgraph FRONT["Páginas do Echoes"]
            HTML["HTML + CSS<br/>login, início, resíduos,<br/>solicitações, fila, log..."]
            JS["JavaScript<br/>api.js e um .js por página"]
        end
        NAV --- FRONT
    end

    subgraph SRV["Servidor de aplicação (notebook do grupo)"]
        direction TB
        subgraph JVM["JVM: Java 25"]
            subgraph BOOT["Spring Boot 4 + Tomcat embutido, porta 8080"]
                EST["Arquivos estáticos<br/>resources/frontend_ecocode"]
                API["EcoCodeController<br/>rotas /api/*"]
                CORE["Services, Repositories<br/>e estruturas (AVL, Fila,<br/>Pilha, Grafo, Dijkstra)"]
                JDBC["ConexaoBanco<br/>+ MySQL Connector/J"]
            end
        end
        ENV[".env<br/>DB_URL, DB_USUARIO, DB_SENHA"]
        API --> CORE --> JDBC
        ENV -. lido ao iniciar .-> JDBC
    end

    subgraph BD["Servidor de banco de dados"]
        direction TB
        MYSQL["MySQL 8<br/>porta 3306"]
        SCHEMA[("Banco Echoes<br/>usuarios, residuos, solicitacoes,<br/>ponto_coleta, logs_auditoria, sessoes")]
        MYSQL --- SCHEMA
    end

    FRONT -- "HTTP GET<br/>páginas, CSS, JS e imagens" --> EST
    JS -- "HTTP + JSON<br/>fetch /api/...<br/>cabeçalho X-EcoCode: web<br/>cookie ecocode_session" --> API
    JDBC -- "JDBC / TCP 3306<br/>SQL com transação" --> MYSQL
```

## O que roda em cada nó

| Nó | O que tem | Para que serve |
| --- | --- | --- |
| Dispositivo do usuário | Navegador | Mostra as telas e chama a API com `fetch`. Não guarda dado nenhum, só o cookie da sessão |
| Servidor de aplicação | Java 25, Spring Boot com Tomcat embutido, o projeto Echoes e o `.env` | Entrega as páginas, recebe as requisições, aplica as regras e mantém as estruturas em memória |
| Servidor de banco | MySQL 8 com o banco `Echoes` | Guarda tudo de forma permanente. Ao subir, o sistema carrega os dados daqui para a memória |

Detalhes que valem citar na apresentação:

- O cookie `ecocode_session` é `HttpOnly` e `SameSite=Lax`, então o JavaScript da página não
  consegue ler o token. A sessão dura 30 dias (RN06) e fica na tabela `sessoes`.
- A API só responde se a requisição trouxer o cabeçalho `X-EcoCode: web`, que o `api.js` sempre
  envia.
- Os bairros e as arestas do grafo ficam no código (`GrafoBairros`), não no banco (ADR-092).

## Como configurar, executar e demonstrar

### O que precisa ter instalado

- JDK 25
- Maven (ou o Maven que vem dentro do IntelliJ)
- MySQL 8 rodando na porta 3306

### Passo a passo

1. **Criar o banco.** No terminal, na raiz do projeto (ou com os mesmos comandos no MySQL
   Workbench):

   ```
   mysql -u root -p < docs/banco/Echoes.sql
   ```

   O script `Echoes.sql` é o mesmo do documento de Banco de Dados II: ele mesmo cria o banco
   `Echoes`, as seis tabelas, as views, as functions, as procedures, os triggers, o evento de
   limpeza das sessões e os usuários do MySQL (ADR-103). Quem já tem o banco antigo `EcoCode`,
   criado com o script curto `docs/banco/EcoCode.sql`, pode continuar com ele: basta usar
   `EcoCode` no `DB_URL`.
2. **Configurar o acesso.** Copie o `.env.example` para `.env`, na raiz do projeto, e preencha:

   ```
   DB_URL=jdbc:mysql://localhost:3306/Echoes
   DB_USUARIO=root
   DB_SENHA=sua_senha
   ```

3. **Subir o servidor.** Rode a classe `backend_ecocode.ServidorApplication` pelo IntelliJ, ou no
   terminal:

   ```
   mvn verify
   java -jar target/Projeto_APP_ReciclagemDeLixoEletronico-1.0-SNAPSHOT.jar
   ```

4. **Abrir o site.** No navegador, acesse `http://localhost:8080/login.html`.
5. **Criar o primeiro gerente.** Crie uma conta pelo site e promova ela direto no banco:

   ```
   mysql -u root -p Echoes -e "UPDATE usuarios SET cargo = 'GERENTE' WHERE email = 'seu@email'"
   ```

   A partir dele, cadastre os pontos de coleta e promova os funcionários pela interface.

### Roteiro de demonstração (fluxo principal)

1. Criar uma conta nova em `cadastro.html` (escolhendo o bairro).
2. Entrar e cadastrar um resíduo. Mostrar que o código foi gerado sozinho.
3. Abrir Pontos de coleta e mostrar o ponto mais próximo do bairro.
4. Solicitar o descarte e ver a solicitação **Pendente** com a posição na fila.
5. Tentar pedir de novo o mesmo resíduo: ele não aparece mais (rejeição pela RN13).
6. Sair e entrar com uma conta de funcionário. Abrir a fila, pegar a próxima (**Em rota**) e
   concluir (**Concluída**).
7. Entrar como gerente e abrir o log de auditoria, mostrando as duas ações registradas.

Existe também o modo terminal (classe `backend_ecocode.Main`), que usa os mesmos services e o
mesmo banco. Serve de plano B se o navegador der problema na hora.
