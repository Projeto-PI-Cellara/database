USE cellara;

SELECT * FROM usuario;

-- Indicador de Soiling Loss atual
DELIMITER $$
CREATE PROCEDURE buscar_sl_por_setor(setor_id INT)
BEGIN
    SELECT
        sl.valor AS sl_atual,
        (
			SELECT sl2.valor FROM soiling_loss sl2
			WHERE sl2.fk_setor = sl.fk_setor AND
				TIMESTAMPDIFF(MONTH, sl2.dthr_registro, sl.dthr_registro) = 1
			ORDER BY sl2.dthr_registro DESC
			LIMIT 1
        ) AS sl_passado
    FROM soiling_loss sl
    WHERE sl.fk_setor = setor_id
    ORDER BY sl.dthr_registro DESC
    LIMIT 1;
END$$
DELIMITER ;

CALL buscar_sl_por_setor(1);

-- Indicador de potência desperdiçada por sujeira
-- TRATAR NO BACKEND: separar registros de controle e de sujeira, converter para potência usando a potencia_placa e calcular 
-- a potência desperdiçada subtraindo a potência esperada da potência real
CREATE VIEW vw_captura_por_tipo AS
SELECT
	s.id AS setor_id,
	s.nome AS setor_nome,
    ts.nome AS tipo_sensor,
	c.valor AS irradiancia,
    c.dthr_registro,
    e.potencia_placa
FROM captura c
JOIN setor s ON c.fk_setor = s.id
JOIN tipo_sensor ts ON c.fk_tipo_sensor = ts.id
JOIN empresa e ON s.fk_empresa = e.id
ORDER BY s.nome, c.dthr_registro, c.fk_tipo_sensor, c.valor DESC;

SELECT * FROM vw_captura_por_tipo;

-- Indicador de recomendação de dias até a próxima limpeza
-- TRATAR NO BACKEND: calcular a média de aumento de Soiling Loss por dia e usar na fórmula:
-- QTD_DIAS = (10 - ULTIMO_SOILING_LOSS) / AUMENTO_POR_DIA
CREATE VIEW vw_sl_pos_limpeza AS
SELECT
	s.id AS setor_id,
	s.nome AS setor_nome,
    s.dthr_ultima_limpeza,
	sl.valor AS sl,
    sl.dthr_registro    
FROM soiling_loss sl
JOIN setor s ON sl.fk_setor = s.id
WHERE sl.dthr_registro > s.dthr_ultima_limpeza
ORDER BY s.nome, sl.dthr_registro DESC;

SELECT * FROM vw_sl_pos_limpeza;

-- Gráfico de Soiling Loss por setor
DELIMITER $$
CREATE PROCEDURE listar_sl_por_setor(setor_id INT)
BEGIN
	SELECT
		sl.valor,
		sl.dthr_registro
	FROM soiling_loss sl
	JOIN setor s ON sl.fk_setor = s.id
	WHERE s.id = setor_id
	ORDER BY sl.dthr_registro DESC
	LIMIT 365;
END$$
DELIMITER ;

CALL listar_sl_por_setor(1);

-- Gráfico de último Soiling Loss de todos os setores
CREATE VIEW vw_ultimos_sl AS
SELECT
	s.id AS setor_id,
    s.nome AS setor_nome,
	sl.valor
FROM soiling_loss sl
JOIN setor s ON sl.fk_setor = s.id
WHERE sl.dthr_registro = (
	SELECT
		MAX(sl2.dthr_registro)
	FROM soiling_loss sl2
	JOIN setor s ON sl2.fk_setor = s.id
	WHERE s.id = sl.fk_setor
);

SELECT * FROM vw_ultimos_sl;

-- Registros de alertas
CREATE VIEW vw_registro_alertas AS
SELECT
	s.id AS setor_id,
	s.nome AS setor_nome,
	ta.nome AS tipo,
    sl.valor AS sl,
    sl.dthr_registro AS dthr_registro
FROM tipo_alerta ta
JOIN soiling_loss sl ON sl.fk_tipo_alerta = ta.id
JOIN setor s ON sl.fk_setor = s.id
ORDER BY sl.dthr_registro DESC;

SELECT * FROM vw_registro_alertas;

-- View de login de usuário
CREATE VIEW vw_login_usuario AS
SELECT u.id AS usuario_id, u.nome, u.email, u.administrador, 
	u.fk_empresa, e.nome_fantasia, s.id AS setores_ids, s.nome AS setores_nomes 
FROM usuario u JOIN empresa e ON u.fk_empresa = e.id
JOIN setor s ON s.fk_empresa = e.id;

SELECT * FROM vw_login_usuario;

-- View para buscar código de ativação
CREATE VIEW vw_buscar_codigo_ativacao AS
SELECT 
	ca.id AS cod_id, 
	ca.texto, 
	e.id AS empresa_id
FROM codigo_ativacao ca
	JOIN usuario u ON u.id = ca.fk_admin
	JOIN empresa e ON e.id = u.fk_empresa
WHERE ca.ativo = true AND u.administrador = true;

SELECT * FROM vw_buscar_codigo_ativacao;
