USE cellara;

SELECT * FROM usuario;

-- CREATE VIEW vw_ultimo_sl_setor AS
-- SELECT
--     b.valor,
--     b.dt_registro,
--     s.id AS id_setor
-- FROM bloqueamento_luz b
-- JOIN setor s
--     ON b.fk_setor = s.id
-- WHERE b.dt_registro = (
--     SELECT MAX(b2.dt_registro)
--     FROM bloqueamento_luz b2
--     WHERE b2.fk_setor = b.fk_setor
-- );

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
	CREATE PROCEDURE buscarUltimosSoilingLoss()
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

CALL buscarUltimosSoilingLoss();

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


