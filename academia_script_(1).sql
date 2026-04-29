-- SISTEMA DE GESTAO ADMINISTRATIVA DE ACADEMIA
-- Integrantes: [Matheus da Silva Ferreira Souza RGM: 11252101266]
-- Numero do grupo: [numero do grupo 5]
-- Banco: MySQL

DROP DATABASE IF EXISTS academia_db;
CREATE DATABASE academia_db;
USE academia_db;

-- Tabela de alunos
CREATE TABLE aluno (
    id_aluno INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(14) NOT NULL UNIQUE,
    data_nascimento DATE NOT NULL,
    telefone VARCHAR(20),
    email VARCHAR(100) UNIQUE
);

-- Tabela de planos
CREATE TABLE plano (
    id_plano INT AUTO_INCREMENT PRIMARY KEY,
    nome_plano VARCHAR(80) NOT NULL,
    descricao VARCHAR(150),
    duracao_meses INT NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ATIVO'
);

-- Tabela de matriculas
CREATE TABLE matricula (
    id_matricula INT AUTO_INCREMENT PRIMARY KEY,
    id_aluno INT NOT NULL,
    id_plano INT NOT NULL,
    data_inicio DATE NOT NULL,
    data_fim DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ATIVA',
    CONSTRAINT fk_matricula_aluno FOREIGN KEY (id_aluno) REFERENCES aluno(id_aluno),
    CONSTRAINT fk_matricula_plano FOREIGN KEY (id_plano) REFERENCES plano(id_plano),
    CONSTRAINT chk_datas_matricula CHECK (data_fim > data_inicio)
);

-- Tabela de pagamentos
CREATE TABLE pagamento (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_matricula INT NOT NULL,
    data_pagamento DATE NOT NULL,
    valor_pago DECIMAL(10,2) NOT NULL,
    forma_pagamento VARCHAR(30) NOT NULL,
    status_pagamento VARCHAR(20) NOT NULL,
    CONSTRAINT fk_pagamento_matricula FOREIGN KEY (id_matricula) REFERENCES matricula(id_matricula)
);

-- Tabela de acessos
CREATE TABLE acesso (
    id_acesso INT AUTO_INCREMENT PRIMARY KEY,
    id_aluno INT NOT NULL,
    data_hora_acesso DATETIME NOT NULL,
    status_acesso VARCHAR(20) NOT NULL,
    observacao VARCHAR(150),
    CONSTRAINT fk_acesso_aluno FOREIGN KEY (id_aluno) REFERENCES aluno(id_aluno)
);

-- Tabela de instrutores
CREATE TABLE instrutor (
    id_instrutor INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(14) NOT NULL UNIQUE,
    telefone VARCHAR(20),
    email VARCHAR(100) UNIQUE,
    especialidade VARCHAR(80) NOT NULL
);

-- Tabela de treinos
CREATE TABLE treino (
    id_treino INT AUTO_INCREMENT PRIMARY KEY,
    id_instrutor INT NOT NULL,
    nome_treino VARCHAR(80) NOT NULL,
    descricao VARCHAR(200),
    data_inicio DATE NOT NULL,
    data_fim DATE,
    objetivo VARCHAR(100),
    CONSTRAINT fk_treino_instrutor FOREIGN KEY (id_instrutor) REFERENCES instrutor(id_instrutor),
    CONSTRAINT chk_datas_treino CHECK (data_fim IS NULL OR data_fim >= data_inicio)
);

-- Entidade associativa entre aluno e treino
CREATE TABLE aluno_treino (
    id_aluno INT NOT NULL,
    id_treino INT NOT NULL,
    data DATE NOT NULL,
    PRIMARY KEY (id_aluno, id_treino, data),
    CONSTRAINT fk_aluno_treino_aluno FOREIGN KEY (id_aluno) REFERENCES aluno(id_aluno),
    CONSTRAINT fk_aluno_treino_treino FOREIGN KEY (id_treino) REFERENCES treino(id_treino)
);

-- Inserts - minimo de 5 tuplas por tabela
INSERT INTO aluno (nome, cpf, data_nascimento, telefone, email) VALUES
('Ana Souza', '111.111.111-11', '2001-03-10', '(11) 90000-0001', 'ana.souza@email.com'),
('Bruno Lima', '222.222.222-22', '1998-07-22', '(11) 90000-0002', 'bruno.lima@email.com'),
('Carla Mendes', '333.333.333-33', '1995-12-05', '(11) 90000-0003', 'carla.mendes@email.com'),
('Diego Santos', '444.444.444-44', '2000-01-18', '(11) 90000-0004', 'diego.santos@email.com'),
('Eduarda Alves', '555.555.555-55', '1999-09-30', '(11) 90000-0005', 'eduarda.alves@email.com');

INSERT INTO plano (nome_plano, descricao, duracao_meses, valor, status) VALUES
('Mensal Basico', 'Plano mensal com acesso a musculacao', 1, 120.00, 'ATIVO'),
('Mensal Completo', 'Plano mensal com musculacao e aulas coletivas', 1, 160.00, 'ATIVO'),
('Trimestral', 'Plano com validade de tres meses', 3, 330.00, 'ATIVO'),
('Semestral', 'Plano com validade de seis meses', 6, 600.00, 'ATIVO'),
('Anual', 'Plano com validade de doze meses', 12, 1100.00, 'ATIVO');

INSERT INTO matricula (id_aluno, id_plano, data_inicio, data_fim, status) VALUES
((SELECT id_aluno FROM aluno WHERE cpf = '111.111.111-11'), (SELECT id_plano FROM plano WHERE nome_plano = 'Mensal Basico'), '2026-04-01', '2026-05-01', 'ATIVA'),
((SELECT id_aluno FROM aluno WHERE cpf = '222.222.222-22'), (SELECT id_plano FROM plano WHERE nome_plano = 'Mensal Completo'), '2026-04-02', '2026-05-02', 'ATIVA'),
((SELECT id_aluno FROM aluno WHERE cpf = '333.333.333-33'), (SELECT id_plano FROM plano WHERE nome_plano = 'Trimestral'), '2026-03-15', '2026-06-13', 'ATIVA'),
((SELECT id_aluno FROM aluno WHERE cpf = '444.444.444-44'), (SELECT id_plano FROM plano WHERE nome_plano = 'Semestral'), '2026-01-10', '2026-07-09', 'ATIVA'),
((SELECT id_aluno FROM aluno WHERE cpf = '555.555.555-55'), (SELECT id_plano FROM plano WHERE nome_plano = 'Anual'), '2026-02-01', '2027-02-01', 'ATIVA');

INSERT INTO pagamento (id_matricula, data_pagamento, valor_pago, forma_pagamento, status_pagamento) VALUES
((SELECT id_matricula FROM matricula WHERE id_aluno = (SELECT id_aluno FROM aluno WHERE cpf = '111.111.111-11')), '2026-04-01', 120.00, 'Pix', 'PAGO'),
((SELECT id_matricula FROM matricula WHERE id_aluno = (SELECT id_aluno FROM aluno WHERE cpf = '222.222.222-22')), '2026-04-02', 160.00, 'Cartao', 'PAGO'),
((SELECT id_matricula FROM matricula WHERE id_aluno = (SELECT id_aluno FROM aluno WHERE cpf = '333.333.333-33')), '2026-03-15', 330.00, 'Dinheiro', 'PAGO'),
((SELECT id_matricula FROM matricula WHERE id_aluno = (SELECT id_aluno FROM aluno WHERE cpf = '444.444.444-44')), '2026-01-10', 600.00, 'Pix', 'PAGO'),
((SELECT id_matricula FROM matricula WHERE id_aluno = (SELECT id_aluno FROM aluno WHERE cpf = '555.555.555-55')), '2026-02-01', 1100.00, 'Cartao', 'PAGO');

INSERT INTO acesso (id_aluno, data_hora_acesso, status_acesso, observacao) VALUES
((SELECT id_aluno FROM aluno WHERE cpf = '111.111.111-11'), '2026-04-10 08:00:00', 'PERMITIDO', 'Plano ativo'),
((SELECT id_aluno FROM aluno WHERE cpf = '222.222.222-22'), '2026-04-10 09:30:00', 'PERMITIDO', 'Plano ativo'),
((SELECT id_aluno FROM aluno WHERE cpf = '333.333.333-33'), '2026-04-10 10:15:00', 'PERMITIDO', 'Plano ativo'),
((SELECT id_aluno FROM aluno WHERE cpf = '444.444.444-44'), '2026-04-11 17:20:00', 'PERMITIDO', 'Plano ativo'),
((SELECT id_aluno FROM aluno WHERE cpf = '555.555.555-55'), '2026-04-11 18:40:00', 'PERMITIDO', 'Plano ativo');

INSERT INTO instrutor (nome, cpf, telefone, email, especialidade) VALUES
('Marcos Oliveira', '666.666.666-66', '(11) 91111-0001', 'marcos.oliveira@academia.com', 'Musculacao'),
('Patricia Ramos', '777.777.777-77', '(11) 91111-0002', 'patricia.ramos@academia.com', 'Funcional'),
('Renato Costa', '888.888.888-88', '(11) 91111-0003', 'renato.costa@academia.com', 'Cardio'),
('Juliana Rocha', '999.999.999-99', '(11) 91111-0004', 'juliana.rocha@academia.com', 'Pilates'),
('Felipe Martins', '000.000.000-00', '(11) 91111-0005', 'felipe.martins@academia.com', 'Hipertrofia');

INSERT INTO treino (id_instrutor, nome_treino, descricao, data_inicio, data_fim, objetivo) VALUES
((SELECT id_instrutor FROM instrutor WHERE cpf = '666.666.666-66'), 'Treino A', 'Peito, ombro e triceps', '2026-04-01', '2026-05-01', 'Hipertrofia'),
((SELECT id_instrutor FROM instrutor WHERE cpf = '777.777.777-77'), 'Treino B', 'Costas e biceps', '2026-04-02', '2026-05-02', 'Forca'),
((SELECT id_instrutor FROM instrutor WHERE cpf = '888.888.888-88'), 'Treino C', 'Pernas completas', '2026-03-15', '2026-06-13', 'Resistencia'),
((SELECT id_instrutor FROM instrutor WHERE cpf = '999.999.999-99'), 'Treino D', 'Cardio e resistencia', '2026-01-10', '2026-07-09', 'Condicionamento'),
((SELECT id_instrutor FROM instrutor WHERE cpf = '000.000.000-00'), 'Treino E', 'Hipertrofia geral', '2026-02-01', '2027-02-01', 'Hipertrofia');

INSERT INTO aluno_treino (id_aluno, id_treino, data) VALUES
((SELECT id_aluno FROM aluno WHERE cpf = '111.111.111-11'), (SELECT id_treino FROM treino WHERE nome_treino = 'Treino A'), '2026-04-01'),
((SELECT id_aluno FROM aluno WHERE cpf = '222.222.222-22'), (SELECT id_treino FROM treino WHERE nome_treino = 'Treino B'), '2026-04-02'),
((SELECT id_aluno FROM aluno WHERE cpf = '333.333.333-33'), (SELECT id_treino FROM treino WHERE nome_treino = 'Treino C'), '2026-03-15'),
((SELECT id_aluno FROM aluno WHERE cpf = '444.444.444-44'), (SELECT id_treino FROM treino WHERE nome_treino = 'Treino D'), '2026-01-10'),
((SELECT id_aluno FROM aluno WHERE cpf = '555.555.555-55'), (SELECT id_treino FROM treino WHERE nome_treino = 'Treino E'), '2026-02-01');

-- Consultas uteis para teste
SELECT a.nome, p.nome_plano, m.data_inicio, m.data_fim, m.status
FROM aluno a
JOIN matricula m ON a.id_aluno = m.id_aluno
JOIN plano p ON p.id_plano = m.id_plano
WHERE CURDATE() BETWEEN m.data_inicio AND m.data_fim;

SELECT a.nome, ac.data_hora_acesso, ac.status_acesso, ac.observacao
FROM aluno a
JOIN acesso ac ON a.id_aluno = ac.id_aluno
ORDER BY ac.data_hora_acesso;

SELECT a.nome AS aluno, t.nome_treino, i.nome AS instrutor, at.data
FROM aluno_treino at
JOIN aluno a ON a.id_aluno = at.id_aluno
JOIN treino t ON t.id_treino = at.id_treino
JOIN instrutor i ON i.id_instrutor = t.id_instrutor
ORDER BY at.data;
