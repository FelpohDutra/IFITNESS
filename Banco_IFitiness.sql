DROP DATABASE IF EXISTS banco_ifitiness;
CREATE DATABASE banco_ifitiness
	CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE banco_ifitiness;

CREATE TABLE contas 
(
	id_conta INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(150) NOT NULL,
    senha_hash VARCHAR(255) NOT NULL,
    tipo_conta ENUM('colaborador', 'cliente') NOT NULL,
    status_conta ENUM('pendente_verificacao', 'ativo', 'suspenso', 'excluido')
		NOT NULL DEFAULT 'pendente_verificacao',
	email_verificado_em DATETIME NULL,
    tentativas_login_falhas TINYINT UNSIGNED NOT NULL DEFAULT 0,
    bloqueado_ate DATETIME NULL,
    ultimo_login_em DATETIME NULL,
    criado_em DATETIME NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT uq_contas_email UNIQUE (email),
    CONSTRAINT chk_contas_tentativas CHECK (tentativas_login_falhas <= 5),
    
    INDEX idx_contas_tipo_status (tipo_conta, status_conta)
)ENGINE=InnoDB;

CREATE TABLE colaboradores
(
	id_colaborador INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_conta INT UNSIGNED NOT NULL,
    nome_colaborador VARCHAR(120) NOT NULL,
    telefone_colaborador VARCHAR(20) NOT NULL,
    cpf_colaborador CHAR(11) NOT NULL,
    cargo ENUM('admin', 'treinador(a)', 'suporte') NOT NULL DEFAULT 'suporte',
    departamento VARCHAR(60) NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,	
    
    CONSTRAINT uq_colaboradores_conta UNIQUE (id_conta),
    CONSTRAINT uq_colaboradores_cpf UNIQUE (cpf_colaborador),
    CONSTRAINT chk_colaboradores_doc_len CHECK (CHAR_LENGTH(TRIM(cpf_colaborador)) = 11),
    
    CONSTRAINT fk_colaboradores_conta
		FOREIGN KEY (id_conta) REFERENCES contas (id_conta)
        ON DELETE CASCADE
        ON UPDATE CASCADE
)ENGINE=InnoDB;

CREATE TABLE clientes
(
	id_cliente INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_conta INT UNSIGNED NOT NULL,
    nome_cliente VARCHAR(120) NOT NULL,
    cpf_cliente CHAR(11) NOT NULL,
    telefone_cliente VARCHAR(20) NOT NULL,
    plano ENUM('Plano Smart', 'Plano Iron', 'Plano VIP Black') NOT NULL DEFAULT 'Plano Smart',
    imc_tmb_clientes DECIMAL(7, 2) NULL,
    
    CONSTRAINT uq_clientes_conta UNIQUE (id_conta),
    CONSTRAINT uq_clientes_cpf UNIQUE (cpf_cliente),
    CONSTRAINT chk_clientes_doc_len CHECK (CHAR_LENGTH(TRIM(cpf_cliente)) = 11),
 
	CONSTRAINT fk_clientes_conta
		FOREIGN KEY (id_conta) REFERENCES contas (id_conta)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
	
    INDEX idx_clientes_plano (plano)
)ENGINE=InnoDB;

CREATE TABLE planos
(
	id_plano INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome_plano VARCHAR(120) NOT NULL,
    valorMensal_plano DECIMAL(8, 2) NOT NULL,
    fidelidadeMeses_plano INT UNSIGNED NOT NULL DEFAULT 0,
    convidadosMes_plano INT UNSIGNED NOT NULL DEFAULT 0,
    beneficios_plano VARCHAR(360) NOT NULL,
    ativo_plano BOOLEAN NOT NULL DEFAULT TRUE,
    
    CONSTRAINT uq_planos_nome UNIQUE (nome_plano),
    CONSTRAINT chk_planos_valor CHECK(valorMensal_plano >= 0)
)ENGINE=InnoDB;

CREATE TABLE modalidades
(
	id_modalidades INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome_modalidades VARCHAR(120) NOT NULL,
    descricao_modalidades VARCHAR(255) NOT NULL,
    ativa_modalidades BOOLEAN NOT NULL DEFAULT TRUE,
    
    CONSTRAINT uq_modalidades_nome UNIQUE (nome_modalidades)
)ENGINE=InnoDB;

CREATE TABLE exercicios
(
	id_exercicios INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome_exercicios VARCHAR(120) NOT NULL,
    grupoMuscular_exercicios VARCHAR(120) NOT NULL,
    
    INDEX idx_exercicios_grupo (grupoMuscular_exercicios)
)ENGINE=InnoDB;

CREATE TABLE matriculas
(
	id_matricula INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT UNSIGNED NOT NULL,
    id_plano INT UNSIGNED NOT NULL,
    dataInicio_matricula DATETIME NULL DEFAULT CURRENT_TIMESTAMP,
    dataFim_matricula DATETIME NULL,
    status_matricula ENUM('ativa', 'suspensa', 'cancelada', 'encerrada') NOT NULL DEFAULT 'ativa',
    
    CONSTRAINT fk_matriculas_cliente
		FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
	
    CONSTRAINT fk_matriculas_plano
		FOREIGN KEY (id_plano) REFERENCES planos (id_plano)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    
	INDEX idx_matriculas_cliente_status (id_cliente, status_matricula)
)ENGINE=InnoDB;

CREATE TABLE depoimentos
(
	id_depoimento INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_conta INT UNSIGNED NOT NULL,
    nome_exibicao VARCHAR(120) NOT NULL,
    texto VARCHAR(360) NOT NULL,
    aprovado BOOLEAN NOT NULL DEFAULT FALSE,
    criado_em_depoimento DATETIME NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_depoimentos_conta
		FOREIGN KEY (id_conta) REFERENCES contas (id_conta)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
        
	INDEX idx_depoimentos_aprovado (aprovado)
)ENGINE=InnoDB;

CREATE TABLE agendamentosExperimental
(
	id_agendamentos INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_modalidades INT UNSIGNED NOT NULL,
    nome_lead VARCHAR(120) NOT NULL,
    contato_lead VARCHAR(120) NULL,
    status_agendamento ENUM('Agendamento confimado', 'Esperando Confirmacao', 'Cancelado') NOT NULL DEFAULT 'Esperando Confirmacao',
    turno_agendamento ENUM('Manha(04:30 / 11:00)', 'Tarde(12:00 / 18:00)', 'Noite(18:00 / 2:00)') NOT NULL DEFAULT 'Manha(04:30 / 11:00)',
    criadoEm_agendamento DATETIME NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_agendamentosExperimental_modalidades
		FOREIGN KEY (id_modalidades) REFERENCES modalidades (id_modalidades)
        ON DELETE CASCADE
        ON UPDATE CASCADE
)ENGINE=InnoDB;

CREATE TABLE gradeHorarios
(
	id_gradeHorario INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_modalidades INT UNSIGNED NOT NULL,
    id_colaborador INT UNSIGNED NULL,
    dia_semanaHorario TINYINT UNSIGNED NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fim TIME NOT NULL,
    vagas_maximas INT UNSIGNED NOT NULL DEFAULT 20,
    
    CONSTRAINT chk_grade_dia_semana CHECK (dia_semanaHorario BETWEEN 1 AND 7),
    CONSTRAINT chk_grade_vagas CHECK (vagas_maximas > 0),
	
    CONSTRAINT fk_gradeHorarios_modalidades
		FOREIGN KEY (id_modalidades) REFERENCES modalidades (id_modalidades)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
        
	CONSTRAINT fk_gradeHorarios_colaborador
		FOREIGN KEY (id_colaborador) REFERENCES colaboradores (id_colaborador)
        ON DELETE SET NULL
        ON UPDATE CASCADE
)ENGINE=InnoDB;

CREATE TABLE reservas_grade
(
	id_reserva INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_gradeHorario INT UNSIGNED NOT NULL,
    id_cliente INT UNSIGNED NOT NULL,
    data_aula DATE NOT NULL,
    status_reserva ENUM('reservado', 'presente', 'falta', 'cancelado') NOT NULL DEFAULT 'reservado',
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT uq_reserva_unica UNIQUE (id_gradeHorario, id_cliente, data_aula),
    
    CONSTRAINT fk_reservas_grade
		FOREIGN KEY (id_gradeHorario) REFERENCES gradeHorarios (id_gradeHorario)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
	
    CONSTRAINT fk_reservas_cliente
		FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente)
        ON DELETE CASCADE
        ON UPDATE CASCADE
)ENGINE=InnoDB;

CREATE TABLE avaliacoesFisicas
(
	id_avaliacaoFisica INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT UNSIGNED NOT NULL,
    data_avaliacao DATETIME NULL DEFAULT CURRENT_TIMESTAMP,
    peso_kg DECIMAL(5, 2) NOT NULL,
    altura_m DECIMAL(3, 2) NOT NULL,
    IMC DECIMAL(5, 2) NULL,
    TMB DECIMAL(7, 2) NULL,
    percentual_gordura DECIMAL(4, 2) NULL,
    observacoes VARCHAR(360) NULL,
    
    CONSTRAINT chk_avaliacao_peso CHECK (peso_kg > 0),
    CONSTRAINT chk_avaliacao_altura CHECK (altura_m > 0),
    
    CONSTRAINT fk_avaliacoesFisicas_cliente
		FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente)
        ON DELETE CASCADE
        ON UPDATE CASCADE
)ENGINE=InnoDB;

CREATE TABLE fichasTreino
(
	id_fichaTreino INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT UNSIGNED NOT NULL,
    id_colaborador INT UNSIGNED NULL,
    titulo_treino VARCHAR(120) NOT NULL,
    objetivo_treino VARCHAR(360) NOT NULL,
    data_criacao DATETIME NULL DEFAULT CURRENT_TIMESTAMP,
    ativa_fichaTreino BOOLEAN NOT NULL DEFAULT TRUE,
    
    CONSTRAINT fk_fichasTreino_cliente
		FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
        
	CONSTRAINT fk_fichasTreino_colaborador
		FOREIGN KEY (id_colaborador) REFERENCES colaboradores (id_colaborador)
        ON DELETE SET NULL
        ON UPDATE CASCADE
)ENGINE=InnoDB;

CREATE TABLE itemFichaContem
(
	id_fichaContem INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_exercicios INT UNSIGNED NOT NULL,
    id_fichaTreino INT UNSIGNED NOT NULL,
    series_ficha INT NOT NULL,
    repeticoes_ficha VARCHAR(30) NOT NULL,
    descansoSegundos_ficha INT UNSIGNED NOT NULL DEFAULT 60,
    observacao_ficha VARCHAR(360) NULL,
    
    CONSTRAINT chk_item_series CHECK (series_ficha > 0),
    
    CONSTRAINT fk_itemFichaContem_exercicios
		FOREIGN KEY (id_exercicios) REFERENCES exercicios (id_exercicios)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
        
	CONSTRAINT fk_itemFichaContem_fichaTreino
		FOREIGN KEY (id_fichaTreino) REFERENCES fichasTreino (id_fichaTreino)
        ON DELETE CASCADE
        ON UPDATE CASCADE
)ENGINE=InnoDB;

CREATE TABLE sessoes_login (
    id_sessao BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_conta INT UNSIGNED NOT NULL,
    token_hash CHAR(64) NOT NULL,
    dispositivo VARCHAR(120) NULL,
    ip_origem VARCHAR(45) NOT NULL,
    expira_em DATETIME NOT NULL,
    revogada BOOLEAN NOT NULL DEFAULT FALSE,
    criada_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_sessoes_token UNIQUE (token_hash),
    CONSTRAINT fk_sessoes_conta
        FOREIGN KEY (id_conta) REFERENCES contas (id_conta)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    INDEX idx_sessoes_conta_ativa (id_conta, revogada, expira_em)
) ENGINE=InnoDB;

CREATE TABLE tokens_verificacao (
    id_token BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_conta INT UNSIGNED NOT NULL,
    tipo ENUM('confirmacao_email', 'redefinicao_senha') NOT NULL,
    codigo_hash CHAR(64) NOT NULL,
    expira_em DATETIME NOT NULL,
    usado_em DATETIME NULL,
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_tokens_codigo UNIQUE (codigo_hash),
    CONSTRAINT fk_tokens_conta
        FOREIGN KEY (id_conta) REFERENCES contas (id_conta)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    INDEX idx_tokens_conta_tipo (id_conta, tipo, usado_em)
) ENGINE=InnoDB;

CREATE TABLE espacos_salas (
    id_sala INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    slug VARCHAR(80) NOT NULL,
    titulo VARCHAR(120) NOT NULL,
    descricao TEXT NULL,
    visibilidade ENUM('publica', 'somente_clientes', 'privada_equipe')
        NOT NULL DEFAULT 'somente_clientes',
    id_criador_conta INT UNSIGNED NOT NULL,
    ativa BOOLEAN NOT NULL DEFAULT TRUE,
    criada_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_salas_slug UNIQUE (slug),
    CONSTRAINT fk_salas_criador
        FOREIGN KEY (id_criador_conta) REFERENCES contas (id_conta)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE membros_sala (
    id_sala INT UNSIGNED NOT NULL,
    id_conta INT UNSIGNED NOT NULL,
    papel_sala ENUM('anfitriao', 'moderador', 'participante') NOT NULL DEFAULT 'participante',
    entrou_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id_sala, id_conta),

    CONSTRAINT fk_membros_sala
        FOREIGN KEY (id_sala) REFERENCES espacos_salas (id_sala)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_membros_conta
        FOREIGN KEY (id_conta) REFERENCES contas (id_conta)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE auditoria_acessos (
    id_auditoria BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_conta INT UNSIGNED NULL,
    email_informado VARCHAR(150) NOT NULL,
    sucesso BOOLEAN NOT NULL,
    motivo_falha VARCHAR(100) NULL,
    ip_origem VARCHAR(45) NOT NULL,
    registrado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_auditoria_conta
        FOREIGN KEY (id_conta) REFERENCES contas (id_conta)
        ON DELETE SET NULL
        ON UPDATE CASCADE,

    INDEX idx_auditoria_email_data (email_informado, registrado_em)
) ENGINE=InnoDB;

-- 7. TRIGGER, VIEW, PROCEDURE E EVENT
DELIMITER //
CREATE TRIGGER trg_sessoes_after_insert
AFTER INSERT ON sessoes_login
FOR EACH ROW
BEGIN
    UPDATE contas
    SET ultimo_login_em = NEW.criada_em,
        tentativas_login_falhas = 0,
        bloqueado_ate = NULL
    WHERE id_conta = NEW.id_conta;
END //
DELIMITER ;

CREATE OR REPLACE VIEW vw_perfis_autenticacao AS
SELECT
    c.id_conta,
    c.email,
    c.tipo_conta,
    c.status_conta,
    c.ultimo_login_em,
    COALESCE(col.nome_colaborador, cl.nome_cliente) AS nome_perfil,
    col.cargo AS cargo_colaborador,
    cl.plano AS plano_cliente
FROM contas c
LEFT JOIN colaboradores col ON col.id_conta = c.id_conta
LEFT JOIN clientes cl ON cl.id_conta = c.id_conta;

DROP PROCEDURE IF EXISTS sp_cadastrar_cliente;

DELIMITER //
CREATE PROCEDURE sp_cadastrar_cliente (
    IN p_email VARCHAR(150),
    IN p_senha_hash VARCHAR(255),
    IN p_nome_cliente VARCHAR(120),
    IN p_cpf_cliente CHAR(11),
    IN p_telefone_cliente VARCHAR(20),
    IN p_plano ENUM('Plano Smart', 'Plano Iron', 'Plano VIP Black'),
    IN p_imc_tmb DECIMAL(7, 2),
    OUT p_id_conta_criada INT UNSIGNED,
    OUT p_mensagem VARCHAR(255)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_id_conta_criada = NULL;
        SET p_mensagem = 'Erro ao cadastrar cliente (verifique se e-mail ou CPF já existem).';
    END;

    START TRANSACTION;

    INSERT INTO contas (email, senha_hash, tipo_conta, status_conta)
    VALUES (LOWER(TRIM(p_email)), p_senha_hash, 'cliente', 'ativo');

    SET p_id_conta_criada = LAST_INSERT_ID();

    INSERT INTO clientes (
        id_conta,
        nome_cliente,
        cpf_cliente,
        telefone_cliente,
        plano,
        imc_tmb_clientes
    )
    VALUES (
        p_id_conta_criada,
        TRIM(p_nome_cliente),
        TRIM(p_cpf_cliente),
        TRIM(p_telefone_cliente),
        COALESCE(p_plano, 'Plano Smart'),
        p_imc_tmb
    );

    COMMIT;
    SET p_mensagem = 'Cliente cadastrado com sucesso!';
END //
DELIMITER ;

SET GLOBAL event_scheduler = ON;

DROP EVENT IF EXISTS evt_limpeza_seguranca;

DELIMITER //
CREATE EVENT evt_limpeza_seguranca
ON SCHEDULE EVERY 1 HOUR
DO
BEGIN
    DELETE FROM sessoes_login
    WHERE expira_em < NOW() OR revogada = TRUE;

    UPDATE contas
    SET bloqueado_ate = NULL,
        tentativas_login_falhas = 0
    WHERE bloqueado_ate IS NOT NULL
      AND bloqueado_ate < NOW();
END //
DELIMITER ;
