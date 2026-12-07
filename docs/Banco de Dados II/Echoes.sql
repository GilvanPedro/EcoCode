-- =====================================================================
-- Echoes - Script do banco de dados (MySQL 8)
-- Projeto Integrador - Banco de Dados II
-- Grupo: Gilvan Pedro, Sidney Emanuel, Guilherme Scarcela,
--        João Paulo e Dários Suess
--
-- Ordem do script:
--   Parte 1 - Banco e tabelas
--   Parte 2 - Views
--   Parte 3 - Functions
--   Parte 4 - Stored procedures
--   Parte 5 - Triggers
--   Parte 6 - Evento de limpeza das sessões
--   Parte 7 - Usuários do banco e permissões
--
-- Os exemplos de uso estão no arquivo Echoes-exemplos.sql.
--
-- Banco novo: rode o arquivo inteiro.
-- Banco que já existe (com dados de teste): as tabelas têm
-- IF NOT EXISTS e não são recriadas, então dá para rodar o arquivo
-- inteiro também. Só as melhorias da Parte 1 (CHECK da acao_log,
-- índices) não entram numa tabela que já existia. Para isso tem o
-- bloco "Ajustes para banco antigo" no fim da Parte 1.
-- =====================================================================

-- Se quiser começar do zero, tire o comentário da linha abaixo.
-- CUIDADO: apaga todos os dados.
-- DROP DATABASE IF EXISTS Echoes;

CREATE DATABASE IF NOT EXISTS Echoes
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_0900_ai_ci;

USE Echoes;


-- =====================================================================
-- PARTE 1 - TABELAS
-- Os nomes das colunas são os mesmos que as classes PersistenciaBancoX
-- usam no Java. Não renomear sem mexer nelas também.
-- =====================================================================

-- Pessoas que usam o sistema. O cargo define o que cada uma pode fazer.
CREATE TABLE IF NOT EXISTS usuarios (
    id                  VARCHAR(36)  PRIMARY KEY,
    nome_completo       VARCHAR(150) NOT NULL,
    cpf                 VARCHAR(11)  NOT NULL UNIQUE,       -- RN01
    email               VARCHAR(100) NOT NULL UNIQUE,       -- RN02
    senha_criptografada TEXT         NOT NULL,              -- Cifra Afim (ADR-084)
    cargo               VARCHAR(20)  NOT NULL
        CHECK (cargo IN ('USUARIO','FUNCIONARIO','GERENTE')),
    data_nascimento     DATE         NOT NULL,
    bairro              VARCHAR(50)  NOT NULL               -- RN11 e RN16
        CHECK (bairro IN (
            'SETOR_CENTRAL', 'SETOR_OESTE', 'SETOR_CAMPINAS',
            'SETOR_LESTE_UNIVERSITARIO', 'SETOR_BUENO', 'SETOR_MARISTA',
            'JARDIM_GOIAS', 'SETOR_PEDRO_LUDOVICO', 'JARDIM_AMERICA',
            'PARQUE_AMAZONIA', 'SETOR_JAO', 'JARDIM_GUANABARA',
            'JARDIM_NOVO_MUNDO', 'CIDADE_JARDIM', 'JARDIM_CURITIBA',
            'SETOR_FAICALVILLE', 'RESIDENCIAL_CAMPOS_DOURADOS',
            'JARDIM_SAO_JOSE', 'PARQUE_ELDORADO_OESTE'
        ))
);

-- Resíduos eletrônicos cadastrados. Cada um tem um dono (RN14).
CREATE TABLE IF NOT EXISTS residuos (
    id           VARCHAR(36) PRIMARY KEY,
    id_usuario   VARCHAR(36) NOT NULL,
    codigo       VARCHAR(20) NOT NULL UNIQUE,               -- RN03
    tipo_residuo VARCHAR(15) NOT NULL
        CHECK (tipo_residuo IN ('COMPUTADORES','CELULARES','CABOS','BATERIAS','OUTROS')),
    quantidade   INT         NOT NULL
        CHECK (quantidade > 0),
    descricao    TEXT,
    status       VARCHAR(15) NOT NULL
        CHECK (status IN ('DISPONIVEL','EM_SOLICITACAO','DESCARTADO')),

    FOREIGN KEY (id_usuario) REFERENCES usuarios(id),
    INDEX idx_residuos_usuario (id_usuario),
    INDEX idx_residuos_status (status)
);

-- Pedidos de descarte. Viram a fila de coletas do funcionário.
CREATE TABLE IF NOT EXISTS solicitacoes (
    id               VARCHAR(36) PRIMARY KEY,
    id_usuario       VARCHAR(36) NOT NULL,
    id_residuo       VARCHAR(36) NOT NULL,
    status           VARCHAR(12) NOT NULL
        CHECK (status IN ('PENDENTE','EM_ROTA','CONCLUIDA','CANCELADA')),
    data_solicitacao DATETIME    NOT NULL,

    FOREIGN KEY (id_usuario) REFERENCES usuarios(id),
    FOREIGN KEY (id_residuo) REFERENCES residuos(id),
    -- a fila busca por status e ordena pela data
    INDEX idx_solicitacoes_fila (status, data_solicitacao),
    INDEX idx_solicitacoes_residuo (id_residuo)
);

-- Ecopontos. Não liga com nenhuma tabela: o ponto mais próximo é
-- calculado no Java pelo Dijkstra (ADR-087, ADR-092).
CREATE TABLE IF NOT EXISTS ponto_coleta (
    id       VARCHAR(36)  PRIMARY KEY,
    nome     VARCHAR(150) NOT NULL,
    endereco TEXT         NOT NULL,
    bairro   VARCHAR(50)  NOT NULL                          -- era 30, igualei com usuarios
        CHECK (bairro IN (
            'SETOR_CENTRAL', 'SETOR_OESTE', 'SETOR_CAMPINAS',
            'SETOR_LESTE_UNIVERSITARIO', 'SETOR_BUENO', 'SETOR_MARISTA',
            'JARDIM_GOIAS', 'SETOR_PEDRO_LUDOVICO', 'JARDIM_AMERICA',
            'PARQUE_AMAZONIA', 'SETOR_JAO', 'JARDIM_GUANABARA',
            'JARDIM_NOVO_MUNDO', 'CIDADE_JARDIM', 'JARDIM_CURITIBA',
            'SETOR_FAICALVILLE', 'RESIDENCIAL_CAMPOS_DOURADOS',
            'JARDIM_SAO_JOSE', 'PARQUE_ELDORADO_OESTE'
        ))
);

-- Log de auditoria. Só recebe INSERT (RN07, ver triggers).
CREATE TABLE IF NOT EXISTS logs_auditoria (
    id            VARCHAR(36) PRIMARY KEY,
    id_usuario    VARCHAR(36) NOT NULL,
    acao_log      VARCHAR(30) NOT NULL
        CHECK (acao_log IN (
            'CADASTROU_USUARIO', 'EDITOU_USUARIO', 'PROMOVEU_USUARIO', 'REMOVEU_USUARIO',
            'CADASTROU_PONTO', 'EDITOU_PONTO', 'EXCLUIU_PONTO',
            'PEGOU_SOLICITACAO', 'CONCLUIU_SOLICITACAO', 'CANCELOU_SOLICITACAO'
        )),
    alvo          TEXT        NOT NULL,
    data_registro DATETIME    NOT NULL,

    FOREIGN KEY (id_usuario) REFERENCES usuarios(id),
    INDEX idx_logs_data (data_registro)
);

-- Sessões do "manter conectado" (ADR-091). No computador fica só o token.
CREATE TABLE IF NOT EXISTS sessoes (
    token      VARCHAR(36) PRIMARY KEY,
    id_usuario VARCHAR(36) NOT NULL,
    expiracao  DATETIME    NOT NULL,                        -- RN06: login + 30 dias

    FOREIGN KEY (id_usuario) REFERENCES usuarios(id)
);

-- ---------------------------------------------------------------------
-- Ajustes para banco antigo
-- Só precisa rodar UMA vez, se o banco foi criado com o script velho
-- (antes de 27/11). Num banco novo, pode pular. Rodar de novo dá erro
-- de "nome duplicado", o que não estraga nada.
-- ---------------------------------------------------------------------
-- ALTER TABLE ponto_coleta MODIFY bairro VARCHAR(50) NOT NULL;
-- ALTER TABLE logs_auditoria ADD CONSTRAINT chk_acao_log CHECK (acao_log IN (
--     'CADASTROU_USUARIO', 'EDITOU_USUARIO', 'PROMOVEU_USUARIO', 'REMOVEU_USUARIO',
--     'CADASTROU_PONTO', 'EDITOU_PONTO', 'EXCLUIU_PONTO',
--     'PEGOU_SOLICITACAO', 'CONCLUIU_SOLICITACAO', 'CANCELOU_SOLICITACAO'));
-- CREATE INDEX idx_residuos_usuario ON residuos (id_usuario);
-- CREATE INDEX idx_residuos_status ON residuos (status);
-- CREATE INDEX idx_solicitacoes_fila ON solicitacoes (status, data_solicitacao);
-- CREATE INDEX idx_solicitacoes_residuo ON solicitacoes (id_residuo);
-- CREATE INDEX idx_logs_data ON logs_auditoria (data_registro);


-- =====================================================================
-- PARTE 2 - VIEWS
-- Consultas que o sistema faz toda hora, já prontas com os JOINs.
-- =====================================================================

-- Fila de coletas (RF07, RN05): pedidos pendentes do mais antigo para
-- o mais novo, com o que o coletor precisa saber para ir buscar.
CREATE OR REPLACE VIEW vw_fila_coletas AS
SELECT s.id               AS id_solicitacao,
       s.data_solicitacao,
       u.nome_completo    AS solicitante,
       u.bairro,
       r.codigo           AS codigo_residuo,
       r.tipo_residuo,
       r.quantidade,
       r.descricao
FROM solicitacoes s
JOIN usuarios u ON u.id = s.id_usuario
JOIN residuos r ON r.id = s.id_residuo
WHERE s.status = 'PENDENTE'
ORDER BY s.data_solicitacao, s.id;

-- Acompanhamento das solicitações (RF06): todas, com o status atual.
-- O usuário filtra pelo próprio id: WHERE id_usuario = '...'
CREATE OR REPLACE VIEW vw_acompanhamento_solicitacoes AS
SELECT s.id               AS id_solicitacao,
       s.id_usuario,
       u.nome_completo    AS solicitante,
       r.codigo           AS codigo_residuo,
       r.tipo_residuo,
       r.quantidade,
       s.status,
       s.data_solicitacao
FROM solicitacoes s
JOIN usuarios u ON u.id = s.id_usuario
JOIN residuos r ON r.id = s.id_residuo;

-- Resíduos que ainda podem ir para descarte (RN13): só os DISPONIVEL.
CREATE OR REPLACE VIEW vw_residuos_disponiveis AS
SELECT r.id,
       r.id_usuario,
       u.nome_completo AS dono,
       r.codigo,
       r.tipo_residuo,
       r.quantidade,
       r.descricao
FROM residuos r
JOIN usuarios u ON u.id = r.id_usuario
WHERE r.status = 'DISPONIVEL';

-- Log de auditoria legível (RF09): o nome de quem fez vem pelo JOIN,
-- do mais recente para o mais antigo.
CREATE OR REPLACE VIEW vw_log_auditoria AS
SELECT l.data_registro,
       u.nome_completo AS responsavel,
       u.cargo         AS cargo_atual,
       l.acao_log,
       l.alvo
FROM logs_auditoria l
JOIN usuarios u ON u.id = l.id_usuario
ORDER BY l.data_registro DESC;

-- Resumo por tipo de resíduo: quantos itens cadastrados, quantos já
-- foram descartados. Serve para o painel do gerente e para a apresentação.
CREATE OR REPLACE VIEW vw_resumo_por_tipo AS
SELECT tipo_residuo,
       COUNT(*)                                                        AS cadastros,
       SUM(quantidade)                                                 AS unidades,
       SUM(CASE WHEN status = 'DESCARTADO' THEN quantidade ELSE 0 END) AS unidades_descartadas
FROM residuos
GROUP BY tipo_residuo;


-- =====================================================================
-- PARTE 3 - FUNCTIONS
-- =====================================================================

DROP FUNCTION IF EXISTS fn_categoria_residuo;
DROP FUNCTION IF EXISTS fn_cpf_valido;
DROP FUNCTION IF EXISTS fn_sessao_valida;
DROP FUNCTION IF EXISTS fn_posicao_na_fila;

DELIMITER $$

-- RN03 / ADR-004: o código é gerado de forma que código mod 5 seja a
-- categoria. Essa função faz a conta ao contrário: recebe o código e
-- devolve o tipo. Ex.: '000011' -> 11 mod 5 = 1 -> CELULARES.
CREATE FUNCTION fn_categoria_residuo(p_codigo VARCHAR(20))
RETURNS VARCHAR(15)
DETERMINISTIC
BEGIN
    RETURN CASE CAST(p_codigo AS UNSIGNED) MOD 5
        WHEN 0 THEN 'COMPUTADORES'
        WHEN 1 THEN 'CELULARES'
        WHEN 2 THEN 'CABOS'
        WHEN 3 THEN 'BATERIAS'
        ELSE 'OUTROS'
    END;
END$$

-- RN01: confere os dois dígitos verificadores do CPF, a mesma conta
-- que o Java faz no cadastro. Devolve 1 se for válido e 0 se não for.
-- Recebe só os 11 números, sem ponto e traço (como fica na tabela).
CREATE FUNCTION fn_cpf_valido(p_cpf VARCHAR(11))
RETURNS TINYINT
DETERMINISTIC
BEGIN
    DECLARE i     INT DEFAULT 1;
    DECLARE soma  INT DEFAULT 0;
    DECLARE resto INT;
    DECLARE dv1   INT;
    DECLARE dv2   INT;

    IF p_cpf IS NULL OR p_cpf NOT REGEXP '^[0-9]{11}$' THEN
        RETURN 0;
    END IF;

    -- 111.111.111-11, 222.222.222-22... passam na conta mas não valem
    -- (se tirar todas as ocorrências do primeiro número e não sobrar nada,
    -- é porque os 11 são iguais)
    IF REPLACE(p_cpf, LEFT(p_cpf, 1), '') = '' THEN
        RETURN 0;
    END IF;

    -- primeiro dígito: pesos de 10 até 2 nos 9 primeiros números
    WHILE i <= 9 DO
        SET soma = soma + CAST(SUBSTRING(p_cpf, i, 1) AS UNSIGNED) * (11 - i);
        SET i = i + 1;
    END WHILE;
    SET resto = soma MOD 11;
    SET dv1 = IF(resto < 2, 0, 11 - resto);

    -- segundo dígito: pesos de 11 até 2 nos 10 primeiros números
    SET i = 1;
    SET soma = 0;
    WHILE i <= 10 DO
        SET soma = soma + CAST(SUBSTRING(p_cpf, i, 1) AS UNSIGNED) * (12 - i);
        SET i = i + 1;
    END WHILE;
    SET resto = soma MOD 11;
    SET dv2 = IF(resto < 2, 0, 11 - resto);

    RETURN IF(dv1 = CAST(SUBSTRING(p_cpf, 10, 1) AS UNSIGNED)
          AND dv2 = CAST(SUBSTRING(p_cpf, 11, 1) AS UNSIGNED), 1, 0);
END$$

-- RN06: diz se o token ainda abre uma sessão válida (existe e não
-- passou da expiração). 1 = válida, 0 = vencida ou inexistente.
CREATE FUNCTION fn_sessao_valida(p_token VARCHAR(36))
RETURNS TINYINT
READS SQL DATA
BEGIN
    DECLARE v_expiracao DATETIME;

    SELECT expiracao INTO v_expiracao
    FROM sessoes
    WHERE token = p_token;

    RETURN IF(v_expiracao IS NOT NULL AND v_expiracao > NOW(), 1, 0);
END$$

-- RF06: posição de uma solicitação na fila (1 = próxima a ser pega).
-- Devolve 0 se ela não estiver mais pendente.
CREATE FUNCTION fn_posicao_na_fila(p_id_solicitacao VARCHAR(36))
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_status VARCHAR(12);
    DECLARE v_data   DATETIME;
    DECLARE v_antes  INT;

    SELECT status, data_solicitacao INTO v_status, v_data
    FROM solicitacoes
    WHERE id = p_id_solicitacao;

    IF v_status IS NULL OR v_status <> 'PENDENTE' THEN
        RETURN 0;
    END IF;

    -- conta quantas pendentes estão na frente (mesma ordem da view da fila)
    SELECT COUNT(*) INTO v_antes
    FROM solicitacoes
    WHERE status = 'PENDENTE'
      AND (data_solicitacao < v_data
           OR (data_solicitacao = v_data AND id < p_id_solicitacao));

    RETURN v_antes + 1;
END$$

DELIMITER ;


-- =====================================================================
-- PARTE 4 - STORED PROCEDURES
-- Cada uma faz várias mudanças que precisam acontecer juntas, então
-- todas rodam dentro de uma transação. Se qualquer passo der erro, o
-- HANDLER desfaz tudo (ROLLBACK) e devolve o erro para quem chamou.
-- Os erros de regra de negócio usam SQLSTATE '45000' com a mensagem.
-- =====================================================================

DROP PROCEDURE IF EXISTS sp_pegar_proxima_solicitacao;
DROP PROCEDURE IF EXISTS sp_concluir_solicitacao;
DROP PROCEDURE IF EXISTS sp_cancelar_solicitacao;
DROP PROCEDURE IF EXISTS sp_alterar_cargo;
DROP PROCEDURE IF EXISTS sp_limpar_sessoes_vencidas;

DELIMITER $$

-- RF07 / RN05: o funcionário ou gerente pega o pedido mais antigo da
-- fila. O pedido vai para EM_ROTA e a ação vai para o log.
CREATE PROCEDURE sp_pegar_proxima_solicitacao(IN p_id_funcionario VARCHAR(36))
BEGIN
    DECLARE v_cargo VARCHAR(20);
    DECLARE v_id    VARCHAR(36);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT cargo INTO v_cargo FROM usuarios WHERE id = p_id_funcionario;
    IF v_cargo IS NULL OR v_cargo NOT IN ('FUNCIONARIO', 'GERENTE') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN05: so funcionario ou gerente pode pegar pedidos da fila';
    END IF;

    START TRANSACTION;

    -- FOR UPDATE trava a linha: se dois funcionários clicarem juntos,
    -- o segundo espera e pega o pedido seguinte, e não o mesmo.
    SELECT id INTO v_id
    FROM solicitacoes
    WHERE status = 'PENDENTE'
    ORDER BY data_solicitacao, id
    LIMIT 1
    FOR UPDATE;

    IF v_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A fila de solicitacoes esta vazia';
    END IF;

    UPDATE solicitacoes SET status = 'EM_ROTA' WHERE id = v_id;

    INSERT INTO logs_auditoria (id, id_usuario, acao_log, alvo, data_registro)
    VALUES (UUID(), p_id_funcionario, 'PEGOU_SOLICITACAO', CONCAT('Solicitacao ', v_id), NOW());

    COMMIT;

    SELECT * FROM vw_acompanhamento_solicitacoes WHERE id_solicitacao = v_id;
END$$

-- RF07 / RN13: termina a coleta. A solicitação vira CONCLUIDA e o
-- resíduo vira DESCARTADO, e não volta mais para a lista.
CREATE PROCEDURE sp_concluir_solicitacao(IN p_id_solicitacao VARCHAR(36),
                                         IN p_id_funcionario VARCHAR(36))
BEGIN
    DECLARE v_cargo   VARCHAR(20);
    DECLARE v_status  VARCHAR(12);
    DECLARE v_residuo VARCHAR(36);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT cargo INTO v_cargo FROM usuarios WHERE id = p_id_funcionario;
    IF v_cargo IS NULL OR v_cargo NOT IN ('FUNCIONARIO', 'GERENTE') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN05: so funcionario ou gerente pode concluir coletas';
    END IF;

    START TRANSACTION;

    SELECT status, id_residuo INTO v_status, v_residuo
    FROM solicitacoes
    WHERE id = p_id_solicitacao
    FOR UPDATE;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solicitacao nao encontrada';
    END IF;
    IF v_status <> 'EM_ROTA' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'So da para concluir uma solicitacao que esta Em rota';
    END IF;

    UPDATE solicitacoes SET status = 'CONCLUIDA' WHERE id = p_id_solicitacao;
    UPDATE residuos SET status = 'DESCARTADO' WHERE id = v_residuo;

    INSERT INTO logs_auditoria (id, id_usuario, acao_log, alvo, data_registro)
    VALUES (UUID(), p_id_funcionario, 'CONCLUIU_SOLICITACAO',
            CONCAT('Solicitacao ', p_id_solicitacao), NOW());

    COMMIT;
END$$

-- RN04 e RN12: cancelamento.
--   Usuário comum: só a própria solicitação e só se estiver PENDENTE.
--   Gerente: qualquer uma que esteja PENDENTE ou EM_ROTA, e vai para o log.
-- Nos dois casos o resíduo volta a ficar DISPONIVEL (RN13).
CREATE PROCEDURE sp_cancelar_solicitacao(IN p_id_solicitacao VARCHAR(36),
                                         IN p_id_usuario VARCHAR(36))
BEGIN
    DECLARE v_cargo   VARCHAR(20);
    DECLARE v_status  VARCHAR(12);
    DECLARE v_dono    VARCHAR(36);
    DECLARE v_residuo VARCHAR(36);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT cargo INTO v_cargo FROM usuarios WHERE id = p_id_usuario;
    IF v_cargo IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Usuario nao encontrado';
    END IF;

    START TRANSACTION;

    SELECT status, id_usuario, id_residuo INTO v_status, v_dono, v_residuo
    FROM solicitacoes
    WHERE id = p_id_solicitacao
    FOR UPDATE;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solicitacao nao encontrada';
    END IF;

    IF v_cargo = 'GERENTE' THEN
        IF v_status NOT IN ('PENDENTE', 'EM_ROTA') THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'RN12: solicitacao concluida ou cancelada nao pode ser cancelada';
        END IF;
    ELSE
        IF v_dono <> p_id_usuario THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'RN04: o usuario so pode cancelar a propria solicitacao';
        END IF;
        IF v_status <> 'PENDENTE' THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'RN04: o usuario so pode cancelar enquanto estiver Pendente';
        END IF;
    END IF;

    UPDATE solicitacoes SET status = 'CANCELADA' WHERE id = p_id_solicitacao;
    UPDATE residuos SET status = 'DISPONIVEL' WHERE id = v_residuo;

    -- igual ao Java (ADR-080): só registra quando quem cancela é o gerente
    IF v_cargo = 'GERENTE' THEN
        INSERT INTO logs_auditoria (id, id_usuario, acao_log, alvo, data_registro)
        VALUES (UUID(), p_id_usuario, 'CANCELOU_SOLICITACAO',
                CONCAT('Solicitacao ', p_id_solicitacao), NOW());
    END IF;

    COMMIT;
END$$

-- RF10 / RN08 / RN09 / RN10: o gerente acha outro usuário pelo CPF e
-- troca o cargo. Ninguém troca o próprio cargo, e toda troca vai para
-- o log com o cargo anterior e o novo.
CREATE PROCEDURE sp_alterar_cargo(IN p_id_gerente VARCHAR(36),
                                  IN p_cpf_alvo VARCHAR(11),
                                  IN p_novo_cargo VARCHAR(20))
BEGIN
    DECLARE v_cargo_gerente  VARCHAR(20);
    DECLARE v_id_alvo        VARCHAR(36);
    DECLARE v_cargo_anterior VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT cargo INTO v_cargo_gerente FROM usuarios WHERE id = p_id_gerente;
    IF v_cargo_gerente IS NULL OR v_cargo_gerente <> 'GERENTE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN08: so o gerente pode alterar cargos';
    END IF;

    IF p_novo_cargo NOT IN ('USUARIO', 'FUNCIONARIO', 'GERENTE') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cargo invalido';
    END IF;

    START TRANSACTION;

    SELECT id, cargo INTO v_id_alvo, v_cargo_anterior
    FROM usuarios
    WHERE cpf = p_cpf_alvo
    FOR UPDATE;

    IF v_id_alvo IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nenhum usuario com esse CPF';
    END IF;
    IF v_id_alvo = p_id_gerente THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN09: ninguem pode alterar o proprio cargo';
    END IF;
    IF v_cargo_anterior = p_novo_cargo THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O usuario ja tem esse cargo';
    END IF;

    UPDATE usuarios SET cargo = p_novo_cargo WHERE id = v_id_alvo;

    INSERT INTO logs_auditoria (id, id_usuario, acao_log, alvo, data_registro)
    VALUES (UUID(), p_id_gerente, 'PROMOVEU_USUARIO',
            CONCAT('CPF ', p_cpf_alvo, ': ', v_cargo_anterior, ' -> ', p_novo_cargo), NOW());

    COMMIT;
END$$

-- RN06: apaga as sessões que já passaram dos 30 dias. Quem tiver o
-- token de uma delas vai ter que fazer login de novo. Devolve quantas
-- foram apagadas.
CREATE PROCEDURE sp_limpar_sessoes_vencidas()
BEGIN
    DELETE FROM sessoes WHERE expiracao <= NOW();
    SELECT ROW_COUNT() AS sessoes_apagadas;
END$$

DELIMITER ;


-- =====================================================================
-- PARTE 5 - TRIGGERS
-- Repetem no banco as regras que o Java já confere. Assim, mesmo se
-- alguém mexer direto no Workbench ou o Java tiver um erro, o dado
-- errado não entra.
--
-- Cuidado com o upsert do Java (ADR-088): num
-- INSERT ... ON DUPLICATE KEY UPDATE, o MySQL dispara o BEFORE INSERT
-- até quando a linha já existe e o comando vira UPDATE. Por isso o
-- trigger de inserir solicitação só confere as regras quando o id
-- ainda não existe na tabela, e os de UPDATE só reclamam quando o
-- valor muda de verdade.
-- =====================================================================

DROP TRIGGER IF EXISTS trg_logs_bloquear_update;
DROP TRIGGER IF EXISTS trg_logs_bloquear_delete;
DROP TRIGGER IF EXISTS trg_solicitacoes_antes_inserir;
DROP TRIGGER IF EXISTS trg_solicitacoes_antes_atualizar;
DROP TRIGGER IF EXISTS trg_residuos_antes_atualizar;
DROP TRIGGER IF EXISTS trg_residuos_antes_excluir;

DELIMITER $$

-- RN07: log gravado não muda.
CREATE TRIGGER trg_logs_bloquear_update
BEFORE UPDATE ON logs_auditoria
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN07: registro de log nao pode ser editado';
END$$

-- RN07: log gravado não é apagado.
CREATE TRIGGER trg_logs_bloquear_delete
BEFORE DELETE ON logs_auditoria
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN07: registro de log nao pode ser excluido';
END$$

-- RN13 e RN14 numa solicitação nova:
--   o resíduo não pode ter outra solicitação Pendente ou Em rota;
--   quem pede tem que ser o dono do resíduo.
CREATE TRIGGER trg_solicitacoes_antes_inserir
BEFORE INSERT ON solicitacoes
FOR EACH ROW
BEGIN
    DECLARE v_dono VARCHAR(36);

    -- se o id já existe, é o upsert do Java regravando a linha: deixa passar
    IF NOT EXISTS (SELECT 1 FROM solicitacoes WHERE id = NEW.id) THEN

        IF EXISTS (SELECT 1 FROM solicitacoes
                   WHERE id_residuo = NEW.id_residuo
                     AND status IN ('PENDENTE', 'EM_ROTA')) THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'RN13: este residuo ja tem uma solicitacao ativa';
        END IF;

        SELECT id_usuario INTO v_dono FROM residuos WHERE id = NEW.id_residuo;
        IF v_dono IS NOT NULL AND v_dono <> NEW.id_usuario THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'RN14: so o dono pode pedir o descarte do residuo';
        END IF;

    END IF;
END$$

-- RN12: solicitação Concluída ou Cancelada é final, o status não muda
-- mais. Os outros campos (quem pediu, qual resíduo, data) nunca mudam.
CREATE TRIGGER trg_solicitacoes_antes_atualizar
BEFORE UPDATE ON solicitacoes
FOR EACH ROW
BEGIN
    IF OLD.status IN ('CONCLUIDA', 'CANCELADA') AND NEW.status <> OLD.status THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN12: solicitacao concluida ou cancelada nao muda mais de status';
    END IF;

    IF NEW.id_usuario <> OLD.id_usuario
       OR NEW.id_residuo <> OLD.id_residuo
       OR NEW.data_solicitacao <> OLD.data_solicitacao THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Na solicitacao, so o status pode ser alterado';
    END IF;
END$$

-- RN03, RN14 e RN15 na edição do resíduo:
--   código, tipo e dono não mudam;
--   quantidade e descrição só mudam enquanto o resíduo está DISPONIVEL.
-- A troca de status é livre aqui (quem cuida dela é o fluxo da solicitação).
CREATE TRIGGER trg_residuos_antes_atualizar
BEFORE UPDATE ON residuos
FOR EACH ROW
BEGIN
    IF NEW.codigo <> OLD.codigo OR NEW.tipo_residuo <> OLD.tipo_residuo THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN03: codigo e tipo do residuo nao podem ser alterados';
    END IF;

    IF NEW.id_usuario <> OLD.id_usuario THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN14: o dono do residuo nao muda';
    END IF;

    -- <=> compara tratando NULL como valor (descricao pode ser NULL)
    IF OLD.status <> 'DISPONIVEL'
       AND (NEW.quantidade <> OLD.quantidade OR NOT (NEW.descricao <=> OLD.descricao)) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN15: so da para editar residuo que esta Disponivel';
    END IF;
END$$

-- RN15: só exclui resíduo DISPONIVEL.
CREATE TRIGGER trg_residuos_antes_excluir
BEFORE DELETE ON residuos
FOR EACH ROW
BEGIN
    IF OLD.status <> 'DISPONIVEL' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN15: so da para excluir residuo que esta Disponivel';
    END IF;
END$$

DELIMITER ;


-- =====================================================================
-- PARTE 6 - EVENTO
-- Roda a limpeza das sessões vencidas uma vez por dia, de madrugada.
-- Precisa do agendador ligado (no MySQL 8 ele já vem ligado).
-- =====================================================================

DROP EVENT IF EXISTS ev_limpar_sessoes;

CREATE EVENT ev_limpar_sessoes
ON SCHEDULE EVERY 1 DAY
STARTS (CURRENT_DATE + INTERVAL 1 DAY + INTERVAL 3 HOUR)
DO CALL sp_limpar_sessoes_vencidas();


-- =====================================================================
-- PARTE 7 - USUÁRIOS DO BANCO E PERMISSÕES
-- Cada um com o mínimo que precisa. As senhas abaixo são de exemplo:
-- troque antes de usar e não suba a senha de verdade para o Git
-- (a do Java fica no .env, ADR-086).
-- Precisa rodar como root.
-- =====================================================================

-- 1) A aplicação Java. Lê e grava nas tabelas do sistema e chama as
--    rotinas. No log só pode inserir e ler (RN07). Não cria nem apaga
--    tabela.
CREATE USER IF NOT EXISTS 'echoes_app'@'localhost' IDENTIFIED BY 'TroqueEstaSenha#App1';
GRANT SELECT, INSERT, UPDATE, DELETE ON Echoes.usuarios     TO 'echoes_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON Echoes.residuos     TO 'echoes_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON Echoes.solicitacoes TO 'echoes_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON Echoes.ponto_coleta TO 'echoes_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON Echoes.sessoes      TO 'echoes_app'@'localhost';
GRANT SELECT, INSERT                 ON Echoes.logs_auditoria TO 'echoes_app'@'localhost';
GRANT SELECT ON Echoes.vw_fila_coletas                TO 'echoes_app'@'localhost';
GRANT SELECT ON Echoes.vw_acompanhamento_solicitacoes TO 'echoes_app'@'localhost';
GRANT SELECT ON Echoes.vw_residuos_disponiveis        TO 'echoes_app'@'localhost';
GRANT SELECT ON Echoes.vw_log_auditoria               TO 'echoes_app'@'localhost';
GRANT SELECT ON Echoes.vw_resumo_por_tipo             TO 'echoes_app'@'localhost';
GRANT EXECUTE ON Echoes.* TO 'echoes_app'@'localhost';

-- 2) Relatórios (ex.: o professor ou alguém da gestão olhando os
--    números). Só enxerga as views de resumo, sem CPF, e-mail ou senha.
CREATE USER IF NOT EXISTS 'echoes_relatorio'@'localhost' IDENTIFIED BY 'TroqueEstaSenha#Rel1';
GRANT SELECT ON Echoes.vw_resumo_por_tipo TO 'echoes_relatorio'@'localhost';
GRANT SELECT ON Echoes.vw_fila_coletas    TO 'echoes_relatorio'@'localhost';

-- 3) Backup. Precisa ler tudo e travar as tabelas durante o mysqldump,
--    mas não altera nada.
CREATE USER IF NOT EXISTS 'echoes_backup'@'localhost' IDENTIFIED BY 'TroqueEstaSenha#Bkp1';
GRANT SELECT, SHOW VIEW, TRIGGER, LOCK TABLES, EVENT ON Echoes.* TO 'echoes_backup'@'localhost';
-- PROCESS e SHOW_ROUTINE são globais: sem o SHOW_ROUTINE o mysqldump
-- não consegue ler as procedures e functions e o backup sai sem elas.
GRANT PROCESS, SHOW_ROUTINE ON *.* TO 'echoes_backup'@'localhost';

-- 4) O DBA (quem mantém o banco) usa o root ou um usuário com
--    ALL PRIVILEGES no Echoes. Não é criado aqui de propósito.

FLUSH PRIVILEGES;

-- Para conferir o que cada um pode fazer:
-- SHOW GRANTS FOR 'echoes_app'@'localhost';
-- SHOW GRANTS FOR 'echoes_relatorio'@'localhost';
-- SHOW GRANTS FOR 'echoes_backup'@'localhost';

-- Fim do script.
