USE cellara;

SELECT * FROM usuario;

-- Gráfico de Soiling Loss por setor
DELIMITER $$
CREATE PROCEDURE listarSoilingLossPorSetor(IN setor_id INT)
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

CALL listarSoilingLossPorSetor(1);

-- Gráfico de último Soiling Loss de todos os setores
DELIMITER $$
CREATE PROCEDURE buscarSoilingLoss()
BEGIN
	SELECT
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
END$$
DELIMITER ;

CALL buscarSoilingLoss();

-- Registros de alertas
DELIMITER $$
CREATE PROCEDURE listarAlertas()
BEGIN
	SELECT
		s.nome AS setor,
		ta.nome AS alerta    
	FROM tipo_alerta ta
	JOIN soiling_loss sl ON sl.fk_tipo_alerta = ta.id
	JOIN setor s ON sl.fk_setor = s.id
	ORDER BY sl.dthr_registro DESC;
END$$
DELIMITER ;

CALL listarAlertas();