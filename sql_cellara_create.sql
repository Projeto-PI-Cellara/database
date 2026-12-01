CREATE DATABASE cellara;
USE cellara;

CREATE TABLE empresa (
	id INT PRIMARY KEY AUTO_INCREMENT,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
	cnpj CHAR(14) NOT NULL UNIQUE,
	razao_social VARCHAR(100) NOT NULL,
    nome_fantasia VARCHAR(100) NOT NULL,
    dthr_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    potencia_placa INT NOT NULL
);

CREATE TABLE usuario (
	id INT PRIMARY KEY AUTO_INCREMENT,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    senha VARCHAR(256) NOT NULL,
    administrador BOOLEAN NOT NULL DEFAULT FALSE,
    fk_empresa INT NOT NULL,
    CONSTRAINT fk_usuario_empresa
		FOREIGN KEY (fk_empresa) REFERENCES empresa(id)
);

CREATE TABLE codigo_ativacao (
	id INT PRIMARY KEY AUTO_INCREMENT,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    texto CHAR(16) NOT NULL UNIQUE,
    dthr_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    dthr_expiracao DATETIME NOT NULL,
    dthr_uso DATETIME NULL,
    dthr_exclusao DATETIME NULL,
    fk_admin INT NOT NULL,
    fk_usuario INT NULL UNIQUE,
    CONSTRAINT fk_codigo_ativacao_admin
		FOREIGN KEY (fk_admin) REFERENCES usuario(id),
	CONSTRAINT fk_codigo_ativacao_usuario
		FOREIGN KEY (fk_usuario) REFERENCES usuario(id)
);

CREATE TABLE setor (
	id INT PRIMARY KEY AUTO_INCREMENT,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    nome VARCHAR(100) NOT NULL,
	fk_empresa INT NOT NULL,
    dthr_ultima_limpeza DATETIME NULL,
	CONSTRAINT fk_setor_empresa
		FOREIGN KEY (fk_empresa) REFERENCES empresa(id)
);

CREATE TABLE tipo_sensor (
	id TINYINT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(45) NOT NULL UNIQUE
);

CREATE TABLE sensor (
	fk_setor INT NOT NULL,
    fk_tipo TINYINT NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (fk_setor, fk_tipo),
	FOREIGN KEY (fk_tipo) REFERENCES tipo_sensor(id),
	FOREIGN KEY (fk_setor) REFERENCES setor(id)
);

CREATE TABLE captura (
	id BIGINT PRIMARY KEY AUTO_INCREMENT,
    dthr_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valor FLOAT NOT NULL,
	fk_setor INT NOT NULL,
    fk_tipo_sensor TINYINT NOT NULL,
	CONSTRAINT fk_captura_sensor
		FOREIGN KEY (fk_setor, fk_tipo_sensor) REFERENCES sensor(fk_setor, fk_tipo)
);

CREATE TABLE tipo_alerta (
	id TINYINT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(45) NOT NULL UNIQUE
);

CREATE TABLE soiling_loss (
	id INT PRIMARY KEY AUTO_INCREMENT,
	dthr_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
	valor DECIMAL(5,2) NOT NULL,
	fk_tipo_alerta TINYINT NULL,
	fk_setor INT NOT NULL,
	CONSTRAINT fk_soiling_loss_tipo_alerta
		FOREIGN KEY (fk_tipo_alerta) REFERENCES tipo_alerta(id),
	CONSTRAINT fk_soiling_loss_setor
		FOREIGN KEY (fk_setor) REFERENCES setor(id)
);
    
INSERT INTO empresa (cnpj, razao_social, nome_fantasia, potencia_placa) VALUES
	('12345678901234', 'Luz do Sol Placas Solares Ltda.', 'Luz do Sol', 550),
    ('12345678901235', 'Photomais Placas Solares Ltda.', 'Photomais', 550),
    ('12345678901236', 'Vidasolar Ltda.', 'Vidasolar', 400);

INSERT INTO usuario (nome, email, senha, administrador, fk_empresa) VALUES
	('Arthur Carvalho', 'arthur.carvalho@luzdosol.com', SHA2('Arthur1234!', 256), 1, 1),
	('Brayan Carvalho', 'brayan.carvalho@luzdosol.com', SHA2('Brayan1234!', 256), 0, 1),
	('Caíque Tomochigue', 'caique.tomochigue@photomais.com', SHA2('Caíque1234!', 256), 1, 2),
	('Enzo Miguel', 'enzo.miguel@photomais.com', SHA2('Enzo1234!', 256), 0, 2),
	('Gabriel Santos', 'gabriel.santos@photomais.com', SHA2('Gabriel1234!', 256), 1, 3),
	('Henrique Albuquerque', 'henrique.albuquerque@photomais.com', SHA2('Henrique1234!', 256), 0, 3);

INSERT INTO codigo_ativacao (texto, dthr_expiracao, dthr_uso, dthr_exclusao, fk_admin, fk_usuario) VALUES
	('ABCDEFGH', '2026-11-26 14:00:00', '2026-11-25 14:00:00', NULL, 1, 2),
	('ABCDEFGI', '2026-11-27 14:00:00', '2026-11-26 14:00:00', NULL, 2, 4),
	('ABCDEFGJ', '2026-11-27 14:00:00', '2026-11-26 14:00:00', NULL, 3, 6);

INSERT INTO setor (nome, fk_empresa, dthr_ultima_limpeza) VALUES
	('A', 1, '2026-11-08 12:00:00'),
	('B', 1, NULL),
	('C', 1, NULL),
    ('D', 1, NULL),
    ('E', 1, NULL),
	('A', 2, NULL),
	('B', 2, NULL),
	('C', 2, NULL),
	('A', 3, NULL),
	('B', 3, NULL),
	('C', 3, NULL);

INSERT INTO tipo_sensor (nome) VALUES
	('controle'),
    ('sujeira');

INSERT INTO sensor (fk_setor, fk_tipo) VALUES
	(1, 1),
	(1, 2),
	(2, 1),
	(2, 2),
	(3, 1),
	(3, 2),
	(4, 1),
	(4, 2),
	(5, 1),
	(5, 2),
	(6, 1),
	(6, 2),
	(7, 1),
	(7, 2),
	(8, 1),
	(8, 2),
    (9, 2),
    (9, 1);
    
INSERT INTO tipo_alerta (nome) VALUES
	('atenção'),
    ('crítico');

INSERT INTO soiling_loss (dthr_registro, valor, fk_tipo_alerta, fk_setor) VALUES
	('2026-09-10 12:00:00', 1.90, NULL, 1),
	('2026-09-20 12:00:00', 4.10, NULL, 1),
	('2026-09-30 12:00:00', 6.30, 1, 1),
	('2026-10-10 12:00:00', 8.60, 1, 1),
	('2026-10-20 12:00:00', 10.40, 2, 1),
	('2026-10-22 12:00:00', 1.80, NULL, 1),
	('2026-10-30 12:00:00', 3.40, NULL, 1),
	('2026-11-07 12:00:00', 4.90, NULL, 1),
	('2026-11-14 12:00:00', 6.40, 1, 1),
	('2026-11-21 12:00:00', 7.60, 1, 1),
	('2026-11-27 12:00:00', 8.10, 1, 1),
	('2026-11-27 12:00:00', 7.50, 1, 2),
	('2026-11-27 12:00:00', 9.60, 1, 3),
	('2026-11-27 12:00:00', 2.90, NULL, 4),
	('2026-11-27 12:00:00', 14.20, 2, 5),
	('2026-11-27 12:00:00', 4.30, NULL, 6),
	('2026-11-27 12:00:00', 10.90, 2, 7),
	('2026-11-27 12:00:00', 6.10, 1, 8),
	('2026-11-27 12:00:00', 2.00, NULL, 9),
	('2026-11-28 12:00:00', 8.50, 1, 1),
	('2026-11-28 12:00:00', 7.80, 1, 2),
	('2026-11-28 12:00:00', 3.00, NULL, 4),
	('2026-11-28 12:00:00', 14.60, 2, 5),
	('2026-11-28 12:00:00', 4.50, NULL, 6),
	('2026-11-28 12:00:00', 11.20, 2, 7),
	('2026-11-28 12:00:00', 6.30, 1, 8),
	('2026-11-28 12:00:00', 2.10, NULL, 9);

INSERT INTO captura (dthr_registro, valor, fk_setor, fk_tipo_sensor) VALUES
    ('2026-11-27 12:00:00', 960.0, 1, 1),
    ('2026-11-27 12:00:01', 882.2, 1, 2),
    ('2026-11-27 12:00:02', 955.0, 2, 1),
    ('2026-11-27 12:00:03', 883.4, 2, 2),
    ('2026-11-27 12:00:04', 962.0, 3, 1),
    ('2026-11-27 12:00:05', 869.6, 3, 2),
    ('2026-11-27 12:00:06', 970.0, 4, 1),
    ('2026-11-27 12:00:07', 941.9, 4, 2),
    ('2026-11-27 12:00:08', 948.0, 5, 1),
    ('2026-11-27 12:00:09', 813.4, 5, 2),
    ('2026-11-27 12:00:10', 965.0, 6, 1),
    ('2026-11-27 12:00:11', 923.5, 6, 2),
    ('2026-11-27 12:00:12', 952.0, 7, 1),
    ('2026-11-27 12:00:13', 848.2, 7, 2),
    ('2026-11-27 12:00:14', 968.0, 8, 1),
    ('2026-11-27 12:00:15', 909.0, 8, 2),
    ('2026-11-27 12:00:16', 958.0, 9, 1),
    ('2026-11-27 12:00:17', 938.8, 9, 2),

    ('2026-11-28 12:00:00', 972.0, 1, 1),
    ('2026-11-28 12:00:01', 889.4, 1, 2),
    ('2026-11-28 12:00:02', 948.0, 2, 1),
    ('2026-11-28 12:00:03', 874.1, 2, 2),
    ('2026-11-28 12:00:06', 966.0, 4, 1),
    ('2026-11-28 12:00:07', 937.0, 4, 2),
    ('2026-11-28 12:00:08', 957.0, 5, 1),
    ('2026-11-28 12:00:09', 817.3, 5, 2),
    ('2026-11-28 12:00:10', 978.0, 6, 1),
    ('2026-11-28 12:00:11', 934.0, 6, 2),
    ('2026-11-28 12:00:12', 961.0, 7, 1),
    ('2026-11-28 12:00:13', 853.4, 7, 2),
    ('2026-11-28 12:00:14', 970.0, 8, 1),
    ('2026-11-28 12:00:15', 908.9, 8, 2),
    ('2026-11-28 12:00:16', 953.0, 9, 1),
    ('2026-11-28 12:00:17', 933.0, 9, 2);