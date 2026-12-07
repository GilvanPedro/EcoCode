-- =====================================================================
-- Echoes - Exemplos de uso das views, functions, procedures e triggers
-- Rodar DEPOIS do Echoes.sql.
--
-- IMPORTANTE: rode num banco de teste (pode recriar com o Echoes.sql).
-- Os exemplos gravam registros no log, e o log não pode ser apagado
-- (RN07), então essas pessoas de exemplo ficam no banco para sempre.
-- Pela mesma razão, o arquivo foi feito para rodar uma vez só: na
-- segunda vez as procedures reclamam, porque os pedidos já mudaram.
--
-- As linhas marcadas com "ERRO ESPERADO" estão comentadas porque o
-- Workbench para no primeiro erro. Tire o comentário de uma por vez
-- para ver a mensagem do trigger ou da procedure.
-- =====================================================================

USE Echoes;

-- ---------------------------------------------------------------------
-- 1. Dados de exemplo
-- No sistema de verdade quem grava é o Java. Aqui vai direto para
-- conseguir testar sem abrir o programa. As senhas são só texto de
-- exemplo, não são cifras de verdade.
-- ---------------------------------------------------------------------

INSERT INTO usuarios (id, nome_completo, cpf, email, senha_criptografada, cargo, data_nascimento, bairro) VALUES
('a0000000-0000-0000-0000-000000000001', 'Paula Exemplo Gerente',     '52998224725', 'paula.exemplo@echoes.com',  'xxexemplo1', 'GERENTE',     '1990-03-12', 'SETOR_BUENO'),
('a0000000-0000-0000-0000-000000000002', 'Rafael Exemplo Funcionario','12345678909', 'rafael.exemplo@echoes.com', 'xxexemplo2', 'FUNCIONARIO', '1995-08-01', 'SETOR_CAMPINAS'),
('a0000000-0000-0000-0000-000000000003', 'Livia Exemplo Usuaria',     '98765432100', 'livia.exemplo@echoes.com',  'xxexemplo3', 'USUARIO',     '2001-11-20', 'JARDIM_GOIAS'),
('a0000000-0000-0000-0000-000000000004', 'Otavio Exemplo Usuario',    '71460238001', 'otavio.exemplo@echoes.com', 'xxexemplo4', 'USUARIO',     '1988-05-30', 'SETOR_OESTE');

-- Códigos seguindo a regra do mod 5 (RN03): 0 computadores, 1 celulares,
-- 2 cabos, 3 baterias, 4 outros.
INSERT INTO residuos (id, id_usuario, codigo, tipo_residuo, quantidade, descricao, status) VALUES
('b0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000003', '900005', 'COMPUTADORES', 1, 'Notebook antigo que nao liga',   'EM_SOLICITACAO'),
('b0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000003', '900001', 'CELULARES',    2, 'Dois celulares com tela quebrada', 'EM_SOLICITACAO'),
('b0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000004', '900002', 'CABOS',        5, 'Cabos USB e carregadores',         'EM_SOLICITACAO'),
('b0000000-0000-0000-0000-000000000004', 'a0000000-0000-0000-0000-000000000004', '900003', 'BATERIAS',     3, 'Pilhas e uma bateria de celular',  'DISPONIVEL');

INSERT INTO solicitacoes (id, id_usuario, id_residuo, status, data_solicitacao) VALUES
('c0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000003', 'b0000000-0000-0000-0000-000000000001', 'PENDENTE', '2026-11-25 09:00:00'),
('c0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000004', 'b0000000-0000-0000-0000-000000000003', 'PENDENTE', '2026-11-25 10:30:00'),
('c0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000003', 'b0000000-0000-0000-0000-000000000002', 'PENDENTE', '2026-11-26 14:15:00');

INSERT INTO ponto_coleta (id, nome, endereco, bairro) VALUES
('d0000000-0000-0000-0000-000000000001', 'Ecoponto Exemplo Bueno', 'Rua T-30, Setor Bueno', 'SETOR_BUENO');

-- Uma sessão válida e uma vencida, para testar a RN06
INSERT INTO sessoes (token, id_usuario, expiracao) VALUES
('e0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000003', NOW() + INTERVAL 30 DAY),
('e0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000004', NOW() - INTERVAL 1 DAY);


-- ---------------------------------------------------------------------
-- 2. Views
-- ---------------------------------------------------------------------

-- Fila do funcionário: os três pedidos, do mais antigo para o mais novo
SELECT * FROM vw_fila_coletas;

-- O que a Livia vê em "Minhas solicitações"
SELECT codigo_residuo, tipo_residuo, status, data_solicitacao
FROM vw_acompanhamento_solicitacoes
WHERE id_usuario = 'a0000000-0000-0000-0000-000000000003';

-- Resíduos que ainda podem ir para descarte (só as baterias do Otavio)
SELECT * FROM vw_residuos_disponiveis;

-- Resumo por tipo
SELECT * FROM vw_resumo_por_tipo;


-- ---------------------------------------------------------------------
-- 3. Functions
-- ---------------------------------------------------------------------

-- Categoria pelo código: 000011 -> CELULARES, 000010 -> COMPUTADORES
SELECT fn_categoria_residuo('000011') AS cod_11,
       fn_categoria_residuo('000010') AS cod_10,
       fn_categoria_residuo('000044') AS cod_44;

-- Conferindo se o tipo gravado bate com o código de todos os resíduos.
-- Se aparecer alguma linha aqui, tem resíduo com código errado.
SELECT codigo, tipo_residuo, fn_categoria_residuo(codigo) AS tipo_pelo_codigo
FROM residuos
WHERE tipo_residuo <> fn_categoria_residuo(codigo);

-- CPF: o primeiro é válido, o segundo tem o último dígito errado,
-- o terceiro é tudo igual
SELECT fn_cpf_valido('52998224725') AS valido,
       fn_cpf_valido('52998224724') AS digito_errado,
       fn_cpf_valido('11111111111') AS repetido;

-- Sessão: a primeira vale, a segunda venceu ontem, a terceira não existe
SELECT fn_sessao_valida('e0000000-0000-0000-0000-000000000001') AS sessao_livia,
       fn_sessao_valida('e0000000-0000-0000-0000-000000000002') AS sessao_otavio,
       fn_sessao_valida('nao-existe')                          AS sessao_falsa;

-- Posição de cada pedido na fila
SELECT id, status, fn_posicao_na_fila(id) AS posicao
FROM solicitacoes
WHERE id LIKE 'c0000000%';


-- ---------------------------------------------------------------------
-- 4. Procedures
-- ---------------------------------------------------------------------

-- O Rafael (funcionário) pega o próximo da fila: o notebook da Livia
CALL sp_pegar_proxima_solicitacao('a0000000-0000-0000-0000-000000000002');

-- Agora a fila tem dois, e o pedido dos cabos subiu para a posição 1
SELECT * FROM vw_fila_coletas;

-- O Rafael conclui a coleta: solicitação CONCLUIDA e notebook DESCARTADO
CALL sp_concluir_solicitacao('c0000000-0000-0000-0000-000000000001',
                             'a0000000-0000-0000-0000-000000000002');
SELECT status FROM residuos WHERE id = 'b0000000-0000-0000-0000-000000000001';

-- A Livia cancela o pedido dos celulares (é dela e está Pendente).
-- Os celulares voltam a ficar DISPONIVEL. Não gera log (não é gerente).
CALL sp_cancelar_solicitacao('c0000000-0000-0000-0000-000000000003',
                             'a0000000-0000-0000-0000-000000000003');
SELECT codigo, status FROM residuos WHERE id = 'b0000000-0000-0000-0000-000000000002';

-- A Paula (gerente) promove o Otavio a funcionário pelo CPF
CALL sp_alterar_cargo('a0000000-0000-0000-0000-000000000001', '71460238001', 'FUNCIONARIO');
SELECT nome_completo, cargo FROM usuarios WHERE cpf = '71460238001';

-- Limpeza das sessões: apaga a do Otavio, que estava vencida
CALL sp_limpar_sessoes_vencidas();

-- Tudo o que as procedures fizeram ficou registrado
SELECT * FROM vw_log_auditoria;

-- ERRO ESPERADO (RN05): a Livia é usuária comum e tenta pegar da fila
-- CALL sp_pegar_proxima_solicitacao('a0000000-0000-0000-0000-000000000003');

-- ERRO ESPERADO (RN09): a Paula tenta mudar o próprio cargo
-- CALL sp_alterar_cargo('a0000000-0000-0000-0000-000000000001', '52998224725', 'USUARIO');

-- ERRO ESPERADO (RN04): a Livia tenta cancelar o pedido do Otavio
-- CALL sp_cancelar_solicitacao('c0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000003');

-- ERRO ESPERADO (RN12): cancelar uma solicitação que já foi concluída
-- CALL sp_cancelar_solicitacao('c0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001');


-- ---------------------------------------------------------------------
-- 5. Triggers
-- Todos estes dão erro de propósito. Tire o comentário de um por vez.
-- ---------------------------------------------------------------------

-- ERRO ESPERADO (RN07): editar um registro do log
-- UPDATE logs_auditoria SET alvo = 'mudei' LIMIT 1;

-- ERRO ESPERADO (RN07): apagar o log
-- DELETE FROM logs_auditoria;

-- ERRO ESPERADO (RN13): segundo pedido para os cabos, que já estão na fila
-- INSERT INTO solicitacoes (id, id_usuario, id_residuo, status, data_solicitacao)
-- VALUES (UUID(), 'a0000000-0000-0000-0000-000000000004', 'b0000000-0000-0000-0000-000000000003', 'PENDENTE', NOW());

-- ERRO ESPERADO (RN14): a Livia pedindo o descarte das baterias do Otavio
-- INSERT INTO solicitacoes (id, id_usuario, id_residuo, status, data_solicitacao)
-- VALUES (UUID(), 'a0000000-0000-0000-0000-000000000003', 'b0000000-0000-0000-0000-000000000004', 'PENDENTE', NOW());

-- ERRO ESPERADO (RN12): reabrir uma solicitação concluída
-- UPDATE solicitacoes SET status = 'PENDENTE' WHERE id = 'c0000000-0000-0000-0000-000000000001';

-- ERRO ESPERADO (RN03): trocar o código de um resíduo
-- UPDATE residuos SET codigo = '999999' WHERE id = 'b0000000-0000-0000-0000-000000000004';

-- ERRO ESPERADO (RN15): editar o notebook, que já foi descartado
-- UPDATE residuos SET quantidade = 10 WHERE id = 'b0000000-0000-0000-0000-000000000001';

-- ERRO ESPERADO (RN15): excluir o notebook descartado
-- DELETE FROM residuos WHERE id = 'b0000000-0000-0000-0000-000000000001';

-- Este NÃO dá erro: o upsert do Java regravando uma solicitação que já
-- existe, sem mudar nada. Mostra que os triggers não atrapalham o JDBC.
INSERT INTO solicitacoes (id, id_usuario, id_residuo, status, data_solicitacao)
VALUES ('c0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000004',
        'b0000000-0000-0000-0000-000000000003', 'PENDENTE', '2026-11-25 10:30:00')
ON DUPLICATE KEY UPDATE status = VALUES(status);

-- Este também não: editar as baterias, que estão Disponíveis
UPDATE residuos SET quantidade = 4 WHERE id = 'b0000000-0000-0000-0000-000000000004';
