USE banco_ifitiness;

-- ============================================================================
-- DADOS INICIAIS (PLANOS, MODALIDADES, EXERCÍCIOS, EQUIPE E CLIENTES)
-- ============================================================================

-- 1. Planos
INSERT INTO planos (nome_plano, valorMensal_plano, fidelidadeMeses_plano, convidadosMes_plano, beneficios_plano) VALUES
('Plano Smart', 99.90, 0, 1, 'Acesso às salas de treino e 1 convidado por mês'),
('Plano Iron', 149.90, 6, 3, 'Acesso total, aulas coletivas e 3 convidados por mês'),
('Plano VIP Black', 229.90, 12, 5, 'Acesso VIP, avaliação física trimestral, salas exclusivas e 5 convidados');

-- 2. Modalidades
INSERT INTO modalidades (nome_modalidades, descricao_modalidades) VALUES
('Musculação', 'Treinamento resistido com pesos livres e máquinas'),
('Funcional', 'Treino dinâmico de força, agilidade e condicionamento'),
('HIIT', 'Treino intervalado de alta intensidade');

-- 3. Exercícios
INSERT INTO exercicios (nome_exercicios, grupoMuscular_exercicios) VALUES
('Supino Reto com Barra', 'Peitoral'),
('Agachamento Livre', 'Pernas e Glúteos'),
('Puxada Alta na Polia', 'Costas'),
('Desenvolvimento com Halteres', 'Ombros');

-- 4. Colaborador inicial (Admin / Treinador)
INSERT INTO contas (email, senha_hash, tipo_conta, status_conta, email_verificado_em)
VALUES ('admin@ifitness.com', '$2y$10$hashExemploAdminIfitness1234567890', 'colaborador', 'ativo', NOW());

SET @id_conta_admin = LAST_INSERT_ID();

INSERT INTO colaboradores (id_conta, nome_colaborador, telefone_colaborador, cpf_colaborador, cargo, departamento)
VALUES (@id_conta_admin, 'Rafael Martins', '19998887766', '12345678901', 'admin', 'Gestão e Treinos');

-- 5. Clientes iniciais (um com imc_tmb preenchido e outro com NULL)
CALL sp_cadastrar_cliente(
    'ana.beatriz@ifitness.com',
    '$2y$10$hashExemploClienteAna1234567890',
    'Ana Beatriz Rocha',
    '23456789012',
    '19997776655',
    'Plano Iron',
    22.40,
    @id_conta_ana,
    @msg_ana
);

CALL sp_cadastrar_cliente(
    'pedro.henrique@ifitness.com',
    '$2y$10$hashExemploClientePedro123456789',
    'Pedro Henrique Silva',
    '34567890123',
    '19996665544',
    'Plano Smart',
    NULL,
    @id_conta_pedro,
    @msg_pedro
);

-- 6. Matrícula, Ficha de Treino, Grade, Reserva e Sala do Espaço Online
INSERT INTO matriculas (id_cliente, id_plano, status_matricula)
SELECT c.id_cliente, p.id_plano, 'ativa'
FROM clientes c
JOIN planos p ON p.nome_plano = 'Plano Iron'
WHERE c.id_conta = @id_conta_ana;

INSERT INTO fichasTreino (id_cliente, id_colaborador, titulo_treino, objetivo_treino)
SELECT c.id_cliente, col.id_colaborador, 'Treino A - Hipertrofia Inicial', 'Ganho de massa magra e adaptação'
FROM clientes c
CROSS JOIN colaboradores col
WHERE c.id_conta = @id_conta_ana AND col.id_conta = @id_conta_admin;

SET @id_ficha_ana = LAST_INSERT_ID();

INSERT INTO itemFichaContem (id_exercicios, id_fichaTreino, series_ficha, repeticoes_ficha, descansoSegundos_ficha, observacao_ficha)
SELECT e.id_exercicios, @id_ficha_ana, 4, '10-12', 75, 'Controlar a descida do movimento'
FROM exercicios e
WHERE e.nome_exercicios IN ('Supino Reto com Barra', 'Agachamento Livre');

INSERT INTO gradeHorarios (id_modalidades, id_colaborador, dia_semanaHorario, hora_inicio, hora_fim, vagas_maximas)
SELECT m.id_modalidades, col.id_colaborador, 2, '07:00:00', '08:00:00', 25
FROM modalidades m
CROSS JOIN colaboradores col
WHERE m.nome_modalidades = 'Funcional' AND col.id_conta = @id_conta_admin;

SET @id_grade_seg = LAST_INSERT_ID();

INSERT INTO reservas_grade (id_gradeHorario, id_cliente, data_aula)
SELECT @id_grade_seg, c.id_cliente, '2026-12-14'
FROM clientes c
WHERE c.id_conta = @id_conta_ana;

INSERT INTO espacos_salas (slug, titulo, descricao, visibilidade, id_criador_conta)
VALUES ('comunidade-ifitness', 'Comunidade iFitness', 'Avisos, desafios semanais e dúvidas com treinadores', 'somente_clientes', @id_conta_admin);

INSERT INTO membros_sala (id_sala, id_conta, papel_sala)
VALUES (LAST_INSERT_ID(), @id_conta_ana, 'participante');
