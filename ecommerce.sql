-- ============================================================
-- Projeto Lógico de Banco de Dados — E-commerce
-- Bootcamp Database Experience (DIO)
-- Script SQL: criação do esquema, inserção de dados para
-- testes e consultas SQL.
-- Compatível com MySQL 8.
-- ============================================================

-- ------------------------------------------------------------
-- 1. Criação do banco de dados
-- ------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS ecommerce;
USE ecommerce;

-- ------------------------------------------------------------
-- 2. Criação das tabelas (DDL)
-- ------------------------------------------------------------

-- Cliente: dados comuns a todos os clientes da plataforma.
CREATE TABLE cliente (
    idCliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    endereco VARCHAR(200)
);

-- Cliente PF: especialização disjunta de cliente (pessoa física).
-- Uma conta é PF ou PJ, nunca as duas: o idCliente aparece em
-- apenas uma das tabelas de especialização.
CREATE TABLE cliente_pf (
    idCliente INT PRIMARY KEY,
    cpf CHAR(11) NOT NULL UNIQUE,
    CONSTRAINT fk_cliente_pf FOREIGN KEY (idCliente)
        REFERENCES cliente (idCliente)
);

-- Cliente PJ: especialização disjunta de cliente (pessoa jurídica).
CREATE TABLE cliente_pj (
    idCliente INT PRIMARY KEY,
    cnpj CHAR(14) NOT NULL UNIQUE,
    CONSTRAINT fk_cliente_pj FOREIGN KEY (idCliente)
        REFERENCES cliente (idCliente)
);

-- Pagamento: um cliente pode ter mais de uma forma de pagamento
-- cadastrada; cada pedido é pago com uma delas.
CREATE TABLE pagamento (
    idPagamento INT AUTO_INCREMENT PRIMARY KEY,
    idCliente INT NOT NULL,
    tipo VARCHAR(30) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Ativo',
    CONSTRAINT fk_pagamento_cliente FOREIGN KEY (idCliente)
        REFERENCES cliente (idCliente)
);

-- Pedido: um cliente pode fazer vários pedidos.
CREATE TABLE pedido (
    idPedido INT AUTO_INCREMENT PRIMARY KEY,
    idCliente INT NOT NULL,
    idPagamento INT,
    status VARCHAR(30) NOT NULL,
    descricao VARCHAR(200),
    frete DECIMAL(10,2) NOT NULL DEFAULT 0,
    dataPedido DATE,
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (idCliente)
        REFERENCES cliente (idCliente),
    CONSTRAINT fk_pedido_pagamento FOREIGN KEY (idPagamento)
        REFERENCES pagamento (idPagamento)
);

-- Entrega: possui status e código de rastreio; um pedido tem
-- uma entrega, com endereço de entrega.
CREATE TABLE entrega (
    idEntrega INT AUTO_INCREMENT PRIMARY KEY,
    idPedido INT NOT NULL,
    status VARCHAR(30) NOT NULL,
    codigoRastreio VARCHAR(30),
    endereco VARCHAR(200),
    CONSTRAINT fk_entrega_pedido FOREIGN KEY (idPedido)
        REFERENCES pedido (idPedido)
);

-- Produto: vendido por uma única plataforma online.
CREATE TABLE produto (
    idProduto INT AUTO_INCREMENT PRIMARY KEY,
    categoria VARCHAR(50),
    descricao VARCHAR(200),
    valor DECIMAL(10,2) NOT NULL
);

-- Fornecedor: cada produto tem um fornecedor.
CREATE TABLE fornecedor (
    idFornecedor INT AUTO_INCREMENT PRIMARY KEY,
    razaoSocial VARCHAR(100) NOT NULL,
    cnpj CHAR(14) NOT NULL UNIQUE
);

-- Estoque: produto em estoque com quantidade por estoque.
CREATE TABLE estoque (
    idEstoque INT AUTO_INCREMENT PRIMARY KEY,
    local VARCHAR(100) NOT NULL
);

-- Vendedor: vendedor terceirizado da plataforma.
CREATE TABLE vendedor (
    idVendedor INT AUTO_INCREMENT PRIMARY KEY,
    razaoSocial VARCHAR(100) NOT NULL,
    cnpj CHAR(14) NOT NULL UNIQUE
);

-- Pedido_Produto: um ou mais produtos compõem um pedido (N:M).
CREATE TABLE pedido_produto (
    idPedido INT NOT NULL,
    idProduto INT NOT NULL,
    quantidade INT NOT NULL DEFAULT 1,
    PRIMARY KEY (idPedido, idProduto),
    CONSTRAINT fk_pp_pedido FOREIGN KEY (idPedido)
        REFERENCES pedido (idPedido),
    CONSTRAINT fk_pp_produto FOREIGN KEY (idProduto)
        REFERENCES produto (idProduto)
);

-- Produto_Fornecedor: produto N:M fornecedor.
CREATE TABLE produto_fornecedor (
    idProduto INT NOT NULL,
    idFornecedor INT NOT NULL,
    PRIMARY KEY (idProduto, idFornecedor),
    CONSTRAINT fk_pf_produto FOREIGN KEY (idProduto)
        REFERENCES produto (idProduto),
    CONSTRAINT fk_pf_fornecedor FOREIGN KEY (idFornecedor)
        REFERENCES fornecedor (idFornecedor)
);

-- Produto_Estoque: produto N:M estoque, com quantidade.
CREATE TABLE produto_estoque (
    idProduto INT NOT NULL,
    idEstoque INT NOT NULL,
    quantidade INT NOT NULL DEFAULT 0,
    PRIMARY KEY (idProduto, idEstoque),
    CONSTRAINT fk_pe_produto FOREIGN KEY (idProduto)
        REFERENCES produto (idProduto),
    CONSTRAINT fk_pe_estoque FOREIGN KEY (idEstoque)
        REFERENCES estoque (idEstoque)
);

-- Produto_Vendedor: produto N:M vendedor.
CREATE TABLE produto_vendedor (
    idProduto INT NOT NULL,
    idVendedor INT NOT NULL,
    PRIMARY KEY (idProduto, idVendedor),
    CONSTRAINT fk_pv_produto FOREIGN KEY (idProduto)
        REFERENCES produto (idProduto),
    CONSTRAINT fk_pv_vendedor FOREIGN KEY (idVendedor)
        REFERENCES vendedor (idVendedor)
);

-- ------------------------------------------------------------
-- 3. Inserção de dados para testes (DML)
-- ------------------------------------------------------------

INSERT INTO cliente (nome, endereco) VALUES
    ('Ana Silva', 'Rua das Flores, 123 - São Paulo/SP'),
    ('Bruno Costa', 'Av. Brasil, 456 - Rio de Janeiro/RJ'),
    ('Comércio Alfa LTDA', 'Rua Industrial, 789 - Belo Horizonte/MG'),
    ('Carla Mendes', 'Rua do Comércio, 10 - Curitiba/PR');

-- Cliente PF (Ana, Bruno e Carla) e cliente PJ (Comércio Alfa).
INSERT INTO cliente_pf (idCliente, cpf) VALUES
    (1, '12345678901'),
    (2, '23456789012'),
    (4, '34567890123');

INSERT INTO cliente_pj (idCliente, cnpj) VALUES
    (3, '12345678000199');

-- Formas de pagamento: Ana tem duas formas cadastradas.
INSERT INTO pagamento (idCliente, tipo, status) VALUES
    (1, 'Cartão de crédito', 'Ativo'),
    (1, 'Pix', 'Ativo'),
    (2, 'Boleto', 'Ativo'),
    (3, 'Cartão de crédito', 'Ativo'),
    (4, 'Cartão de débito', 'Ativo');

INSERT INTO pedido (idCliente, idPagamento, status, descricao, frete, dataPedido) VALUES
    (1, 1, 'Confirmado', 'Pedido de eletrônicos', 15.90, '2026-12-01'),
    (1, 2, 'Em processamento', 'Pedido de livros', 9.90, '2026-12-03'),
    (2, 3, 'Confirmado', 'Pedido de eletrodomésticos', 25.00, '2026-12-02'),
    (3, 4, 'Cancelado', 'Pedido corporativo', 0.00, '2026-12-04'),
    (4, 5, 'Confirmado', 'Pedido de informática', 12.50, '2026-12-05');

INSERT INTO entrega (idPedido, status, codigoRastreio, endereco) VALUES
    (1, 'Em trânsito', 'BR123456789', 'Rua das Flores, 123 - São Paulo/SP'),
    (2, 'Aguardando postagem', 'BR234567890', 'Rua das Flores, 123 - São Paulo/SP'),
    (3, 'Entregue', 'BR345678901', 'Av. Brasil, 456 - Rio de Janeiro/RJ'),
    (5, 'Em trânsito', 'BR456789012', 'Rua do Comércio, 10 - Curitiba/PR');

INSERT INTO produto (categoria, descricao, valor) VALUES
    ('Eletrônicos', 'Smartphone X', 1999.90),
    ('Eletrônicos', 'Fone de ouvido Bluetooth', 249.90),
    ('Livros', 'Livro Banco de Dados', 89.90),
    ('Eletrodomésticos', 'Liquidificador Pro', 349.90),
    ('Informática', 'Teclado mecânico', 299.90);

INSERT INTO fornecedor (razaoSocial, cnpj) VALUES
    ('TechParts Comércio LTDA', '11111111000111'),
    ('Livraria Saber LTDA', '22222222000122');

INSERT INTO estoque (local) VALUES
    ('Centro de distribuição São Paulo'),
    ('Centro de distribuição Rio de Janeiro');

-- O vendedor TechParts possui o mesmo CNPJ do fornecedor
-- TechParts: um vendedor também é fornecedor.
INSERT INTO vendedor (razaoSocial, cnpj) VALUES
    ('TechParts Comércio LTDA', '11111111000111'),
    ('Vendas Online BR LTDA', '33333333000133');

INSERT INTO pedido_produto (idPedido, idProduto, quantidade) VALUES
    (1, 1, 1),
    (1, 2, 2),
    (2, 3, 1),
    (3, 4, 1),
    (5, 5, 1),
    (5, 2, 1);

INSERT INTO produto_fornecedor (idProduto, idFornecedor) VALUES
    (1, 1),
    (2, 1),
    (3, 2),
    (4, 1),
    (5, 1);

INSERT INTO produto_estoque (idProduto, idEstoque, quantidade) VALUES
    (1, 1, 50),
    (2, 1, 120),
    (3, 2, 80),
    (4, 1, 30),
    (5, 2, 45);

INSERT INTO produto_vendedor (idProduto, idVendedor) VALUES
    (1, 1),
    (2, 1),
    (3, 2),
    (4, 1),
    (5, 2);

-- ------------------------------------------------------------
-- 4. Consultas SQL (DQL)
-- ------------------------------------------------------------

-- 1) Quantos pedidos foram feitos por cada cliente?
-- Recuperação com SELECT, COUNT, GROUP BY e ORDER BY.
SELECT c.nome AS cliente, COUNT(p.idPedido) AS total_pedidos
FROM cliente c
LEFT JOIN pedido p ON p.idCliente = c.idCliente
GROUP BY c.idCliente, c.nome
ORDER BY total_pedidos DESC;

-- 2) Algum vendedor também é fornecedor?
-- Junção entre vendedor e fornecedor pelo CNPJ.
SELECT v.razaoSocial AS vendedor, f.razaoSocial AS fornecedor
FROM vendedor v
INNER JOIN fornecedor f ON f.cnpj = v.cnpj;

-- 3) Relação de produtos, fornecedores e estoques.
-- Junções entre produto, fornecedor e estoque.
SELECT pr.descricao AS produto, f.razaoSocial AS fornecedor,
       e.local AS estoque, pe.quantidade AS quantidade_estoque
FROM produto pr
INNER JOIN produto_fornecedor pf ON pf.idProduto = pr.idProduto
INNER JOIN fornecedor f ON f.idFornecedor = pf.idFornecedor
INNER JOIN produto_estoque pe ON pe.idProduto = pr.idProduto
INNER JOIN estoque e ON e.idEstoque = pe.idEstoque
ORDER BY pr.descricao, f.razaoSocial;

-- 4) Relação de nomes dos fornecedores e nomes dos produtos.
-- Junção entre fornecedor e produto.
SELECT f.razaoSocial AS fornecedor, pr.descricao AS produto
FROM fornecedor f
INNER JOIN produto_fornecedor pf ON pf.idFornecedor = f.idFornecedor
INNER JOIN produto pr ON pr.idProduto = pf.idProduto
ORDER BY f.razaoSocial, pr.descricao;

-- 5) Pedidos confirmados: recuperação simples com SELECT e filtro WHERE.
SELECT idPedido, descricao, status, frete
FROM pedido
WHERE status = 'Confirmado'
ORDER BY dataPedido;

-- 6) Qual o valor total de cada pedido?
-- Atributo derivado (quantidade * valor) com SUM, GROUP BY e ORDER BY.
SELECT p.idPedido, c.nome AS cliente,
       SUM(pp.quantidade * pr.valor) AS valor_total_produtos,
       p.frete AS frete,
       SUM(pp.quantidade * pr.valor) + p.frete AS valor_total_pedido
FROM pedido p
INNER JOIN cliente c ON c.idCliente = p.idCliente
INNER JOIN pedido_produto pp ON pp.idPedido = p.idPedido
INNER JOIN produto pr ON pr.idProduto = pp.idProduto
GROUP BY p.idPedido, c.nome, p.frete
ORDER BY valor_total_pedido DESC;

-- 7) Quais clientes fizeram mais de um pedido?
-- Condição de filtro aos grupos com HAVING.
SELECT c.nome AS cliente, COUNT(p.idPedido) AS total_pedidos
FROM cliente c
INNER JOIN pedido p ON p.idCliente = c.idCliente
GROUP BY c.idCliente, c.nome
HAVING COUNT(p.idPedido) > 1;

-- 8) Qual a situação da entrega dos pedidos?
-- Junção entre pedido, entrega e cliente.
SELECT p.idPedido, c.nome AS cliente, e.status AS status_entrega,
       e.codigoRastreio AS codigo_rastreio
FROM pedido p
INNER JOIN cliente c ON c.idCliente = p.idCliente
LEFT JOIN entrega e ON e.idPedido = p.idPedido
ORDER BY p.idPedido;
