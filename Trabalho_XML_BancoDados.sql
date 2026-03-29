/* =========================================================
   TRABALHO DE INTEGRAÇÃO XML / BANCO DE DADOS
   TEMA: Plataforma de Assinaturas de Livros
   SGBD: SQL Server
   ========================================================= */

/* =========================================================
   ETAPA 1 - CRIAÇÃO DO BANCO DE DADOS
   ========================================================= */

IF DB_ID('AssinaturaLivrosDB') IS NOT NULL
BEGIN
    ALTER DATABASE AssinaturaLivrosDB 
    SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE AssinaturaLivrosDB;
END;
GO

CREATE DATABASE AssinaturaLivrosDB;
GO

USE AssinaturaLivrosDB;
GO

/* =========================================================
   ETAPA 2 - CRIAÇÃO DAS TABELAS
   ========================================================= */

/* -------------------------
   TABELA: CLIENTE
   ------------------------- */
CREATE TABLE Cliente (
    id_cliente INT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(14) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    telefone VARCHAR(20) NOT NULL,
    data_nascimento DATE NOT NULL,
    status_cliente VARCHAR(20) NOT NULL
        CHECK (status_cliente IN ('Ativo', 'Inativo', 'Suspenso'))
);
GO

/* -------------------------
   TABELA: ENDERECO
   ------------------------- */
CREATE TABLE Endereco (
    id_endereco INT PRIMARY KEY,
    id_cliente INT NOT NULL,
    logradouro VARCHAR(120) NOT NULL,
    numero VARCHAR(10) NOT NULL,
    complemento VARCHAR(50) NULL,
    bairro VARCHAR(60) NOT NULL,
    cidade VARCHAR(60) NOT NULL,
    estado VARCHAR(2) NOT NULL,
    cep VARCHAR(9) NOT NULL,
    pais VARCHAR(50) NOT NULL,
    CONSTRAINT FK_Endereco_Cliente
        FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente)
);
GO

/* -------------------------
   TABELA: PLANO_ASSINATURA
   ------------------------- */
CREATE TABLE Plano_Assinatura (
    id_plano INT PRIMARY KEY,
    nome_plano VARCHAR(50) NOT NULL,
    descricao VARCHAR(200) NOT NULL,
    valor_mensal DECIMAL(10,2) NOT NULL CHECK (valor_mensal > 0),
    frequencia_entrega VARCHAR(30) NOT NULL,
    quantidade_livros INT NOT NULL CHECK (quantidade_livros > 0),
    status_plano VARCHAR(20) NOT NULL
        CHECK (status_plano IN ('Ativo', 'Inativo'))
);
GO

/* -------------------------
   TABELA: ASSINATURA
   ------------------------- */
CREATE TABLE Assinatura (
    id_assinatura INT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_plano INT NOT NULL,
    data_inicio DATE NOT NULL,
    data_fim DATE NULL,
    status_assinatura VARCHAR(20) NOT NULL
        CHECK (status_assinatura IN ('Ativa', 'Cancelada', 'Pausada')),
    renovacao_automatica BIT NOT NULL,
    CONSTRAINT FK_Assinatura_Cliente
        FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente),
    CONSTRAINT FK_Assinatura_Plano
        FOREIGN KEY (id_plano) REFERENCES Plano_Assinatura(id_plano)
);
GO

/* -------------------------
   TABELA: AUTOR
   ------------------------- */
CREATE TABLE Autor (
    id_autor INT PRIMARY KEY,
    nome_autor VARCHAR(100) NOT NULL,
    nacionalidade VARCHAR(50) NOT NULL,
    data_nascimento DATE NOT NULL
);
GO

/* -------------------------
   TABELA: CATEGORIA
   ------------------------- */
CREATE TABLE Categoria (
    id_categoria INT PRIMARY KEY,
    nome_categoria VARCHAR(50) NOT NULL,
    descricao_categoria VARCHAR(150) NOT NULL
);
GO

/* -------------------------
   TABELA: LIVRO
   ------------------------- */
CREATE TABLE Livro (
    id_livro INT PRIMARY KEY,
    id_autor INT NOT NULL,
    id_categoria INT NOT NULL,
    titulo VARCHAR(150) NOT NULL,
    isbn VARCHAR(20) NOT NULL UNIQUE,
    editora VARCHAR(80) NOT NULL,
    ano_publicacao INT NOT NULL,
    idioma VARCHAR(30) NOT NULL,
    sinopse VARCHAR(255) NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL CHECK (preco_unitario > 0),
    CONSTRAINT FK_Livro_Autor
        FOREIGN KEY (id_autor) REFERENCES Autor(id_autor),
    CONSTRAINT FK_Livro_Categoria
        FOREIGN KEY (id_categoria) REFERENCES Categoria(id_categoria)
);
GO

/* -------------------------
   TABELA: CAIXA_ASSINATURA
   ------------------------- */
CREATE TABLE Caixa_Assinatura (
    id_caixa INT PRIMARY KEY,
    id_assinatura INT NOT NULL,
    mes_referencia INT NOT NULL CHECK (mes_referencia BETWEEN 1 AND 12),
    ano_referencia INT NOT NULL,
    data_montagem DATE NOT NULL,
    data_envio_prevista DATE NOT NULL,
    status_caixa VARCHAR(20) NOT NULL
        CHECK (status_caixa IN ('Montada', 'Enviada', 'Entregue', 'Atrasada')),
    CONSTRAINT FK_Caixa_Assinatura
        FOREIGN KEY (id_assinatura) REFERENCES Assinatura(id_assinatura)
);
GO

/* -------------------------
   TABELA: ITEM_CAIXA
   ------------------------- */
CREATE TABLE Item_Caixa (
    id_item_caixa INT PRIMARY KEY,
    id_caixa INT NOT NULL,
    id_livro INT NOT NULL,
    quantidade INT NOT NULL CHECK (quantidade > 0),
    observacao VARCHAR(120) NULL,
    CONSTRAINT FK_ItemCaixa_Caixa
        FOREIGN KEY (id_caixa) REFERENCES Caixa_Assinatura(id_caixa),
    CONSTRAINT FK_ItemCaixa_Livro
        FOREIGN KEY (id_livro) REFERENCES Livro(id_livro)
);
GO

/* -------------------------
   TABELA: PAGAMENTO
   ------------------------- */
CREATE TABLE Pagamento (
    id_pagamento INT PRIMARY KEY,
    id_assinatura INT NOT NULL,
    data_pagamento DATE NOT NULL,
    valor_pago DECIMAL(10,2) NOT NULL CHECK (valor_pago > 0),
    status_pagamento VARCHAR(20) NOT NULL
        CHECK (status_pagamento IN ('Pago', 'Pendente', 'Atrasado')),
    metodo_pagamento VARCHAR(30) NOT NULL,
    codigo_transacao VARCHAR(40) NOT NULL UNIQUE,
    CONSTRAINT FK_Pagamento_Assinatura
        FOREIGN KEY (id_assinatura) REFERENCES Assinatura(id_assinatura)
);
GO

/* -------------------------
   TABELA: ENTREGA
   ------------------------- */
CREATE TABLE Entrega (
    id_entrega INT PRIMARY KEY,
    id_caixa INT NOT NULL UNIQUE,
    id_endereco INT NOT NULL,
    data_postagem DATE NULL,
    data_entrega DATE NULL,
    codigo_rastreio VARCHAR(30) NOT NULL UNIQUE,
    status_entrega VARCHAR(20) NOT NULL
        CHECK (status_entrega IN ('Postado', 'Em Transporte', 'Entregue', 'Atrasado')),
    transportadora VARCHAR(60) NOT NULL,
    frete DECIMAL(10,2) NOT NULL CHECK (frete >= 0),
    CONSTRAINT FK_Entrega_Caixa
        FOREIGN KEY (id_caixa) REFERENCES Caixa_Assinatura(id_caixa),
    CONSTRAINT FK_Entrega_Endereco
        FOREIGN KEY (id_endereco) REFERENCES Endereco(id_endereco)
);
GO

/* -------------------------
   TABELA: AVALIACAO
   ------------------------- */
CREATE TABLE Avaliacao (
    id_avaliacao INT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_caixa INT NOT NULL,
    nota INT NOT NULL CHECK (nota BETWEEN 1 AND 5),
    comentario VARCHAR(200) NULL,
    data_avaliacao DATE NOT NULL,
    tipo_avaliacao VARCHAR(20) NOT NULL
        CHECK (tipo_avaliacao IN ('Caixa', 'Servico')),
    CONSTRAINT FK_Avaliacao_Cliente
        FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente),
    CONSTRAINT FK_Avaliacao_Caixa
        FOREIGN KEY (id_caixa) REFERENCES Caixa_Assinatura(id_caixa)
);
GO

/* =========================================================
   ETAPA 3 - INSERÇÃO DOS DADOS
   MÍNIMO DE 5 REGISTROS EM CADA TABELA
   ========================================================= */

/* CLIENTE */
INSERT INTO Cliente (id_cliente, nome, cpf, email, telefone, data_nascimento, status_cliente) VALUES
(1, 'Ana Souza', '123.456.789-01', 'ana@email.com', '(11)98888-1001', '1995-03-10', 'Ativo'),
(2, 'Bruno Lima', '123.456.789-02', 'bruno@email.com', '(11)98888-1002', '1990-06-15', 'Ativo'),
(3, 'Carla Mendes', '123.456.789-03', 'carla@email.com', '(11)98888-1003', '1988-01-20', 'Ativo'),
(4, 'Diego Alves', '123.456.789-04', 'diego@email.com', '(11)98888-1004', '1992-09-08', 'Suspenso'),
(5, 'Elaine Rocha', '123.456.789-05', 'elaine@email.com', '(11)98888-1005', '1998-12-01', 'Ativo');
GO

/* ENDERECO */
INSERT INTO Endereco (id_endereco, id_cliente, logradouro, numero, complemento, bairro, cidade, estado, cep, pais) VALUES
(1, 1, 'Rua das Flores', '120', 'Apto 12', 'Centro', 'Itu', 'SP', '13300-100', 'Brasil'),
(2, 2, 'Av. Brasil', '450', NULL, 'Vila Nova', 'Sorocaba', 'SP', '18000-200', 'Brasil'),
(3, 3, 'Rua da Paz', '89', 'Casa', 'Jardim Europa', 'Campinas', 'SP', '13000-300', 'Brasil'),
(4, 4, 'Rua dos Pinheiros', '1000', 'Bloco B', 'Pinheiros', 'São Paulo', 'SP', '05422-000', 'Brasil'),
(5, 5, 'Av. Central', '55', NULL, 'Centro', 'Jundiaí', 'SP', '13200-400', 'Brasil');
GO

/* PLANO_ASSINATURA */
INSERT INTO Plano_Assinatura (id_plano, nome_plano, descricao, valor_mensal, frequencia_entrega, quantidade_livros, status_plano) VALUES
(1, 'Básico', 'Plano com 1 livro por mês', 39.90, 'Mensal', 1, 'Ativo'),
(2, 'Leitor Plus', 'Plano com 2 livros por mês', 69.90, 'Mensal', 2, 'Ativo'),
(3, 'Premium', 'Plano com 3 livros por mês', 99.90, 'Mensal', 3, 'Ativo'),
(4, 'Semestral', 'Plano pago por 6 meses', 35.90, 'Mensal', 1, 'Ativo'),
(5, 'Família', 'Plano com 4 livros por mês', 129.90, 'Mensal', 4, 'Ativo');
GO

/* ASSINATURA */
INSERT INTO Assinatura (id_assinatura, id_cliente, id_plano, data_inicio, data_fim, status_assinatura, renovacao_automatica) VALUES
(1, 1, 2, '2026-01-05', NULL, 'Ativa', 1),
(2, 2, 1, '2026-01-10', NULL, 'Ativa', 1),
(3, 3, 3, '2026-02-01', NULL, 'Ativa', 0),
(4, 4, 1, '2026-01-15', '2026-03-01', 'Cancelada', 0),
(5, 5, 5, '2026-02-20', NULL, 'Ativa', 1);
GO

/* AUTOR */
INSERT INTO Autor (id_autor, nome_autor, nacionalidade, data_nascimento) VALUES
(1, 'Machado de Assis', 'Brasileira', '1839-06-21'),
(2, 'Clarice Lispector', 'Brasileira', '1920-12-10'),
(3, 'George Orwell', 'Britânica', '1903-06-25'),
(4, 'J.K. Rowling', 'Britânica', '1965-07-31'),
(5, 'Yuval Noah Harari', 'Israelense', '1976-02-24');
GO

/* CATEGORIA */
INSERT INTO Categoria (id_categoria, nome_categoria, descricao_categoria) VALUES
(1, 'Romance', 'Livros de ficção romântica e literatura clássica'),
(2, 'Fantasia', 'Livros com elementos fantásticos'),
(3, 'Distopia', 'Livros de sociedades fictícias e críticas sociais'),
(4, 'Biografia', 'Histórias e relatos de vida'),
(5, 'História', 'Livros sobre contexto histórico e análise social');
GO

/* LIVRO */
INSERT INTO Livro (id_livro, id_autor, id_categoria, titulo, isbn, editora, ano_publicacao, idioma, sinopse, preco_unitario) VALUES
(1, 1, 1, 'Dom Casmurro', '978-85-001-0001', 'Editora A', 1899, 'Português', 'Romance clássico brasileiro.', 29.90),
(2, 2, 1, 'A Hora da Estrela', '978-85-001-0002', 'Editora B', 1977, 'Português', 'Obra marcante da literatura brasileira.', 24.90),
(3, 3, 3, '1984', '978-85-001-0003', 'Editora C', 1949, 'Português', 'Distopia política e social.', 34.90),
(4, 4, 2, 'Harry Potter e a Pedra Filosofal', '978-85-001-0004', 'Editora D', 1997, 'Português', 'Fantasia e aventura.', 49.90),
(5, 5, 5, 'Sapiens', '978-85-001-0005', 'Editora E', 2011, 'Português', 'História da humanidade.', 59.90);
GO

/* CAIXA_ASSINATURA */
INSERT INTO Caixa_Assinatura (id_caixa, id_assinatura, mes_referencia, ano_referencia, data_montagem, data_envio_prevista, status_caixa) VALUES
(1, 1, 1, 2026, '2026-01-20', '2026-01-22', 'Entregue'),
(2, 2, 1, 2026, '2026-01-21', '2026-01-23', 'Entregue'),
(3, 3, 2, 2026, '2026-02-15', '2026-02-17', 'Enviada'),
(4, 4, 2, 2026, '2026-02-10', '2026-02-12', 'Atrasada'),
(5, 5, 3, 2026, '2026-03-10', '2026-03-12', 'Montada');
GO

/* ITEM_CAIXA */
INSERT INTO Item_Caixa (id_item_caixa, id_caixa, id_livro, quantidade, observacao) VALUES
(1, 1, 1, 1, 'Livro principal do mês'),
(2, 1, 3, 1, 'Livro bônus'),
(3, 2, 2, 1, 'Livro selecionado pelo cliente'),
(4, 3, 4, 2, 'Combo fantasia'),
(5, 5, 5, 1, 'Livro histórico em destaque');
GO

/* PAGAMENTO */
INSERT INTO Pagamento (id_pagamento, id_assinatura, data_pagamento, valor_pago, status_pagamento, metodo_pagamento, codigo_transacao) VALUES
(1, 1, '2026-01-05', 69.90, 'Pago', 'Cartão de Crédito', 'TXN0001'),
(2, 2, '2026-01-10', 39.90, 'Pago', 'PIX', 'TXN0002'),
(3, 3, '2026-02-01', 99.90, 'Pago', 'Boleto', 'TXN0003'),
(4, 4, '2026-02-10', 39.90, 'Atrasado', 'Boleto', 'TXN0004'),
(5, 5, '2026-02-20', 129.90, 'Pago', 'Cartão de Crédito', 'TXN0005');
GO

/* ENTREGA */
INSERT INTO Entrega (id_entrega, id_caixa, id_endereco, data_postagem, data_entrega, codigo_rastreio, status_entrega, transportadora, frete) VALUES
(1, 1, 1, '2026-01-22', '2026-01-25', 'BR123456001', 'Entregue', 'Correios', 15.00),
(2, 2, 2, '2026-01-23', '2026-01-26', 'BR123456002', 'Entregue', 'Jadlog', 18.50),
(3, 3, 3, '2026-02-17', NULL, 'BR123456003', 'Em Transporte', 'Correios', 17.00),
(4, 4, 4, '2026-02-12', NULL, 'BR123456004', 'Atrasado', 'Transportadora X', 20.00),
(5, 5, 5, NULL, NULL, 'BR123456005', 'Postado', 'Correios', 16.50);
GO

/* AVALIACAO */
INSERT INTO Avaliacao (id_avaliacao, id_cliente, id_caixa, nota, comentario, data_avaliacao, tipo_avaliacao) VALUES
(1, 1, 1, 5, 'Excelente seleção de livros.', '2026-01-28', 'Caixa'),
(2, 2, 2, 4, 'Entrega rápida e bom atendimento.', '2026-01-29', 'Servico'),
(3, 3, 3, 5, 'Gostei muito da curadoria.', '2026-02-25', 'Caixa'),
(4, 4, 4, 2, 'Entrega demorou além do esperado.', '2026-02-28', 'Servico'),
(5, 5, 5, 4, 'Boa expectativa para os próximos meses.', '2026-03-20', 'Caixa');
GO

/* =========================================================
   ETAPA 4 - CONSULTA 1 COM JOIN E EXPORTAÇÃO XML
   Requisitos atendidos:
   - JOIN entre 4 ou mais tabelas
   - sem PKs no resultado
   - uso de aliases em tabelas e colunas
   - uso de funções de manipulação de dados
   ========================================================= */

SELECT
    CONCAT(c.nome, ' - ', p.nome_plano) AS "Cliente_Plano",
    UPPER(c.status_cliente) AS "Status_Cliente",
    p.nome_plano AS "Plano_Assinado",
    p.descricao AS "Descricao_Plano",
    p.frequencia_entrega AS "Frequencia_Entrega",
    p.valor_mensal AS "Valor_Mensal",
    a.status_assinatura AS "Status_Assinatura",
    a.data_inicio AS "Data_Inicio_Assinatura",
    COUNT(cx.id_caixa) AS "Quantidade_Caixas",
    SUM(pg.valor_pago) AS "Valor_Total_Pago",
    AVG(pg.valor_pago) AS "Media_Pagamentos",
    MAX(pg.data_pagamento) AS "Ultimo_Pagamento",
    MONTH(MAX(pg.data_pagamento)) AS "Mes_Ultimo_Pagamento",
    YEAR(MAX(pg.data_pagamento)) AS "Ano_Ultimo_Pagamento",
    ISNULL(MAX(pg.metodo_pagamento), 'Nao informado') AS "Metodo_Pagamento_Recente"
FROM Cliente AS c
INNER JOIN Assinatura AS a
    ON c.id_cliente = a.id_cliente
INNER JOIN Plano_Assinatura AS p
    ON a.id_plano = p.id_plano
INNER JOIN Pagamento AS pg
    ON a.id_assinatura = pg.id_assinatura
LEFT JOIN Caixa_Assinatura AS cx
    ON a.id_assinatura = cx.id_assinatura
GROUP BY
    c.nome,
    c.status_cliente,
    p.nome_plano,
    p.descricao,
    p.frequencia_entrega,
    p.valor_mensal,
    a.status_assinatura,
    a.data_inicio
FOR XML PATH('AssinaturaLivro'), ROOT('AssinaturasLivros');
GO

/* =========================================================
   ETAPA 5 - CONSULTA 2 COM JOIN E EXPORTAÇÃO XML
   Requisitos atendidos:
   - JOIN entre 4 ou mais tabelas
   - sem PKs no resultado
   - uso de aliases em tabelas e colunas
   - uso de funções de manipulação de dados
   ========================================================= */

SELECT
    CONCAT(c.nome, ' / ', e.cidade, '-', e.estado) AS "Cliente_Destino",
    LOWER(e.bairro) AS "Bairro_Entrega",
    e.cidade AS "Cidade_Entrega",
    e.estado AS "Estado_Entrega",
    e.pais AS "Pais_Entrega",
    cx.mes_referencia AS "Mes_Referencia",
    cx.ano_referencia AS "Ano_Referencia",
    en.transportadora AS "Transportadora",
    en.status_entrega AS "Status_Entrega",
    MIN(en.data_postagem) AS "Primeira_Data_Postagem",
    MAX(en.data_entrega) AS "Ultima_Data_Entrega",
    COUNT(ic.id_item_caixa) AS "Quantidade_Itens_Caixa",
    SUM(ic.quantidade) AS "Total_Livros_Enviados",
    AVG(av.nota * 1.0) AS "Media_Avaliacao",
    UPPER(cat.nome_categoria) AS "Categoria_Principal",
    ISNULL(MAX(av.comentario), 'Sem comentario') AS "Comentario_Cliente"
FROM Cliente AS c
INNER JOIN Endereco AS e
    ON c.id_cliente = e.id_cliente
INNER JOIN Assinatura AS a
    ON c.id_cliente = a.id_cliente
INNER JOIN Caixa_Assinatura AS cx
    ON a.id_assinatura = cx.id_assinatura
INNER JOIN Entrega AS en
    ON cx.id_caixa = en.id_caixa
INNER JOIN Item_Caixa AS ic
    ON cx.id_caixa = ic.id_caixa
INNER JOIN Livro AS l
    ON ic.id_livro = l.id_livro
INNER JOIN Categoria AS cat
    ON l.id_categoria = cat.id_categoria
LEFT JOIN Avaliacao AS av
    ON c.id_cliente = av.id_cliente
   AND cx.id_caixa = av.id_caixa
GROUP BY
    c.nome,
    e.bairro,
    e.cidade,
    e.estado,
    e.pais,
    cx.mes_referencia,
    cx.ano_referencia,
    en.transportadora,
    en.status_entrega,
    cat.nome_categoria
FOR XML PATH('EntregaLivro'), ROOT('EntregasLivros');
GO