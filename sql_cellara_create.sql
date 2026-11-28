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
	CONSTRAINT fk_setor_empresa
		FOREIGN KEY (fk_empresa) REFERENCES empresa(id)
);

CREATE TABLE tipo_sensor (
	id TINYINT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(45) NOT NULL UNIQUE
);

CREATE TABLE sensor (
	id INT PRIMARY KEY AUTO_INCREMENT,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    fk_tipo TINYINT NOT NULL,
	fk_setor INT NOT NULL,
    CONSTRAINT fk_sensor_tipo
		FOREIGN KEY (fk_tipo) REFERENCES tipo_sensor(id),
	CONSTRAINT fk_sensor_setor
		FOREIGN KEY (fk_setor) REFERENCES setor(id)
);

CREATE TABLE captura (
	id BIGINT PRIMARY KEY AUTO_INCREMENT,
    dthr_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valor FLOAT NOT NULL,
	fk_sensor INT NOT NULL,
	CONSTRAINT fk_captura
		FOREIGN KEY (fk_sensor) REFERENCES sensor(id)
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

INSERT INTO setor (nome, fk_empresa) VALUES
	('A', 1),
	('B', 1),
	('C', 1),
	('D', 2),
	('E', 2),
	('A', 2),
	('B', 3),
	('C', 3),
	('D', 3);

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
	('2026-02-27', 1.80, NULL, 1),
	('2026-03-06', 2.80, NULL, 1),
	('2026-03-13', 3.80, NULL, 1),
	('2026-03-20', 4.70, NULL, 1),
	('2026-03-27', 5.70, 1, 1),
	('2026-04-03', 6.70, 1, 1),
	('2026-04-10', 7.70, 1, 1),
	('2026-04-17', 8.70, 1, 1),
	('2026-04-24', 9.60, 1, 1),
	('2026-05-01', 10.60, 2, 1),
	('2026-05-08', 11.60, 2, 1),
	('2026-05-10', 1.90, NULL, 1),
	('2026-05-17', 2.90, NULL, 1),
	('2026-05-24', 3.90, NULL, 1),
	('2026-05-27', 4.50, NULL, 1);
    
INSERT INTO soiling_loss (dthr_registro, valor, fk_tipo_alerta, fk_setor) VALUES
	('2026-05-28', 9.30, NULL, 2);