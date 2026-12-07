-- ============================================================================
-- TESTES E CONSULTAS DE VERIFICAÇÃO
-- ============================================================================

-- Teste 1: Resultado da procedure (com e sem imc_tmb)
SELECT @id_conta_ana AS id_ana, @msg_ana AS msg_ana, @id_conta_pedro AS id_pedro, @msg_pedro AS msg_pedro;

-- Teste 2: View unificada de login/perfis
SELECT * FROM vw_perfis_autenticacao;

-- Teste 3: Ficha de treino completa com exercícios
SELECT
    cl.nome_cliente,
    ft.titulo_treino,
    ex.nome_exercicios,
    ex.grupoMuscular_exercicios,
    ifc.series_ficha,
    ifc.repeticoes_ficha,
    ifc.descansoSegundos_ficha
FROM itemFichaContem ifc
JOIN fichasTreino ft ON ft.id_fichaTreino = ifc.id_fichaTreino
JOIN clientes cl ON cl.id_cliente = ft.id_cliente
JOIN exercicios ex ON ex.id_exercicios = ifc.id_exercicios;

-- Teste 4: Trigger de login atualizando ultimo_login_em na tabela contas
INSERT INTO sessoes_login (id_conta, token_hash, dispositivo, ip_origem, expira_em)
VALUES (@id_conta_ana, SHA2('token_teste_ana_001', 256), 'Android App', '187.45.10.2', DATE_ADD(NOW(), INTERVAL 7 DAY));

SELECT id_conta, email, ultimo_login_em, tentativas_login_falhas
FROM contas
WHERE id_conta = @id_conta_ana;
