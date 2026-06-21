-- ============================================================
--  PROJETO ARCA – Animais Resgatados, Cuidados e Acolhidos
--  DDL – Criação do Banco de Dados
-- ============================================================

-- Criação do banco de dados
CREATE DATABASE IF NOT EXISTS arca
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE arca;

-- ============================================================
-- TABELA: Abrigo
-- ============================================================
CREATE TABLE Abrigo (
    id_abrigo     INT            NOT NULL AUTO_INCREMENT,
    nome          VARCHAR(100)   NOT NULL,
    endereco      VARCHAR(200)   NOT NULL,
    bairro        VARCHAR(100)   NOT NULL,
    cidade        VARCHAR(100)   NOT NULL DEFAULT 'Serra',
    uf            CHAR(2)        NOT NULL DEFAULT 'ES',
    capacidade    INT            NOT NULL,
    telefone      VARCHAR(20),
    email         VARCHAR(100),
    data_abertura DATE,
    CONSTRAINT pk_abrigo PRIMARY KEY (id_abrigo)
);

-- ============================================================
-- TABELA: Veterinario
-- ============================================================
CREATE TABLE Veterinario (
    id_veterinario INT           NOT NULL AUTO_INCREMENT,
    nome           VARCHAR(100)  NOT NULL,
    crmv           VARCHAR(20)   NOT NULL,
    especialidade  VARCHAR(100),
    telefone       VARCHAR(20),
    email          VARCHAR(100),
    CONSTRAINT pk_veterinario  PRIMARY KEY (id_veterinario),
    CONSTRAINT uq_vet_crmv     UNIQUE (crmv)
);

-- ============================================================
-- TABELA: Pessoa
-- ============================================================
CREATE TABLE Pessoa (
    cpf            CHAR(11)      NOT NULL,
    nome           VARCHAR(100)  NOT NULL,
    data_nascimento DATE,
    email          VARCHAR(100),
    telefone       VARCHAR(20),
    cep            CHAR(8),
    endereco       VARCHAR(200),
    bairro         VARCHAR(100),
    cidade         VARCHAR(100)  NOT NULL DEFAULT 'Serra',
    uf             CHAR(2)       NOT NULL DEFAULT 'ES',
    data_cadastro  DATE          NOT NULL,
    CONSTRAINT pk_pessoa PRIMARY KEY (cpf)
);

-- ============================================================
-- TABELA: Animal
-- ============================================================
CREATE TABLE Animal (
    id_animal       INT           NOT NULL AUTO_INCREMENT,
    nome            VARCHAR(100),
    especie         ENUM('Cão','Gato') NOT NULL,
    raca            VARCHAR(100),
    cor             VARCHAR(80),
    sexo            ENUM('Macho','Fêmea') NOT NULL,
    idade_estimada  INT                            COMMENT 'Idade em meses',
    peso            DECIMAL(5,2),
    microchip       VARCHAR(50),
    castrado        TINYINT(1)    NOT NULL DEFAULT 0,
    vacinado        TINYINT(1)    NOT NULL DEFAULT 0,
    status          ENUM('Resgatado','Disponível','Adotado',
                         'Em Tratamento','Em Castração','Óbito')
                    NOT NULL DEFAULT 'Resgatado',
    data_entrada    DATE          NOT NULL,
    observacoes     TEXT,
    id_abrigo       INT,
    CONSTRAINT pk_animal       PRIMARY KEY (id_animal),
    CONSTRAINT uq_animal_chip  UNIQUE (microchip),
    CONSTRAINT fk_animal_abr   FOREIGN KEY (id_abrigo)
        REFERENCES Abrigo (id_abrigo)
        ON UPDATE CASCADE ON DELETE SET NULL
);

-- ============================================================
-- TABELA: Resgate
-- ============================================================
CREATE TABLE Resgate (
    id_resgate        INT          NOT NULL AUTO_INCREMENT,
    id_animal         INT,
    cpf_solicitante   CHAR(11),
    data_solicitacao  DATE         NOT NULL,
    data_resgate      DATE,
    logradouro        VARCHAR(200) NOT NULL,
    bairro            VARCHAR(100),
    cidade            VARCHAR(100) NOT NULL DEFAULT 'Serra',
    uf                CHAR(2)      NOT NULL DEFAULT 'ES',
    descricao         TEXT,
    status            ENUM('Solicitado','Em Andamento','Concluído','Cancelado')
                      NOT NULL DEFAULT 'Solicitado',
    CONSTRAINT pk_resgate      PRIMARY KEY (id_resgate),
    CONSTRAINT fk_res_animal   FOREIGN KEY (id_animal)
        REFERENCES Animal (id_animal)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_res_pessoa   FOREIGN KEY (cpf_solicitante)
        REFERENCES Pessoa (cpf)
        ON UPDATE CASCADE ON DELETE SET NULL
);

-- ============================================================
-- TABELA: Adocao
-- ============================================================
CREATE TABLE Adocao (
    id_adocao         INT          NOT NULL AUTO_INCREMENT,
    id_animal         INT          NOT NULL,
    cpf_adotante      CHAR(11)     NOT NULL,
    data_solicitacao  DATE         NOT NULL,
    data_adocao       DATE,
    status            ENUM('Solicitado','Em Análise','Aprovado',
                           'Concluído','Cancelado')
                      NOT NULL DEFAULT 'Solicitado',
    observacoes       TEXT,
    CONSTRAINT pk_adocao       PRIMARY KEY (id_adocao),
    CONSTRAINT fk_ado_animal   FOREIGN KEY (id_animal)
        REFERENCES Animal (id_animal)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ado_pessoa   FOREIGN KEY (cpf_adotante)
        REFERENCES Pessoa (cpf)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ============================================================
-- TABELA: Castracao
-- ============================================================
CREATE TABLE Castracao (
    id_castracao      INT          NOT NULL AUTO_INCREMENT,
    id_animal         INT          NOT NULL,
    cpf_solicitante   CHAR(11),
    id_veterinario    INT,
    data_solicitacao  DATE         NOT NULL,
    data_procedimento DATE,
    status            ENUM('Solicitado','Agendado','Concluído','Cancelado')
                      NOT NULL DEFAULT 'Solicitado',
    observacoes       TEXT,
    CONSTRAINT pk_castracao      PRIMARY KEY (id_castracao),
    CONSTRAINT fk_cas_animal     FOREIGN KEY (id_animal)
        REFERENCES Animal (id_animal)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_cas_pessoa     FOREIGN KEY (cpf_solicitante)
        REFERENCES Pessoa (cpf)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_cas_vet        FOREIGN KEY (id_veterinario)
        REFERENCES Veterinario (id_veterinario)
        ON UPDATE CASCADE ON DELETE SET NULL
);

-- ============================================================
-- TABELA: Denuncia
-- ============================================================
CREATE TABLE Denuncia (
    id_denuncia       INT          NOT NULL AUTO_INCREMENT,
    cpf_denunciante   CHAR(11),
    data_denuncia     DATE         NOT NULL,
    logradouro        VARCHAR(200) NOT NULL,
    bairro            VARCHAR(100),
    cidade            VARCHAR(100) NOT NULL DEFAULT 'Serra',
    uf                CHAR(2)      NOT NULL DEFAULT 'ES',
    descricao         TEXT         NOT NULL,
    tipo              ENUM('Maus-tratos','Abandono','Acidente','Outro')
                      NOT NULL,
    status            ENUM('Registrada','Em Análise','Em Atendimento',
                           'Concluída','Arquivada')
                      NOT NULL DEFAULT 'Registrada',
    CONSTRAINT pk_denuncia     PRIMARY KEY (id_denuncia),
    CONSTRAINT fk_den_pessoa   FOREIGN KEY (cpf_denunciante)
        REFERENCES Pessoa (cpf)
        ON UPDATE CASCADE ON DELETE SET NULL
);

-- ============================================================
-- TABELA: Atendimento_Veterinario
-- ============================================================
CREATE TABLE Atendimento_Veterinario (
    id_atendimento   INT          NOT NULL AUTO_INCREMENT,
    id_animal        INT          NOT NULL,
    id_veterinario   INT          NOT NULL,
    data_atendimento DATE         NOT NULL,
    tipo             ENUM('Consulta','Vacinação','Cirurgia','Exame','Tratamento')
                     NOT NULL,
    descricao        TEXT,
    diagnostico      TEXT,
    CONSTRAINT pk_atendimento    PRIMARY KEY (id_atendimento),
    CONSTRAINT fk_ate_animal     FOREIGN KEY (id_animal)
        REFERENCES Animal (id_animal)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ate_vet        FOREIGN KEY (id_veterinario)
        REFERENCES Veterinario (id_veterinario)
        ON UPDATE CASCADE ON DELETE RESTRICT
);
