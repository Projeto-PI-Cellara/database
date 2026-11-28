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


-- Seção Gráfico de Bloqueamento de Luz por sujeira no setor

DELIMITER $$
	CREATE PROCEDURE listarBloqueamentosLuz(IN setor_id INT)
    BEGIN
		SELECT
			sl.valor,
			sl.dthr_registro
		FROM bloqueamento_luz sl
		JOIN setor s ON sl.fk_setor = s.id
        WHERE s.id = setor_id
        ORDER BY sl.dthr_registro DESC
        LIMIT 365;
	END$$
DELIMITER ;

CALL listarBloqueamentosLuz(1);

