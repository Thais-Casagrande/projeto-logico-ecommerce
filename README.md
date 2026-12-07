# Projeto Lógico de Banco de Dados — E-commerce

Desafio de projeto do bootcamp **Database Experience** (DIO): replicar a modelagem do projeto lógico de banco de dados para o cenário de e-commerce, com a criação do script SQL para o esquema do banco de dados, a persistência de dados para testes e a elaboração de consultas SQL.

## Contexto do projeto lógico

O projeto aplica o mapeamento do esquema conceitual (ER/EER) para o modelo relacional, com atenção às definições de chave primária e chave estrangeira e às constraints do esquema. Os relacionamentos do modelo EER foram mapeados para tabelas, incluindo as entidades associativas dos relacionamentos N:M.

## Refinamentos aplicados (conforme o desafio)

- **Cliente PJ e PF** — Uma conta pode ser PJ ou PF, mas não pode ter as duas informações. Modelado como especialização disjunta: a tabela `cliente` guarda os dados comuns, e as tabelas `cliente_pf` (CPF) e `cliente_pj` (CNPJ) guardam os dados específicos de cada tipo.
- **Pagamento** — O cliente pode ter cadastrado mais de uma forma de pagamento. A tabela `pagamento` registra as formas de pagamento de cada cliente, e o pedido é pago com uma delas.
- **Entrega** — Possui status e código de rastreio. A tabela `entrega` registra a entrega de cada pedido, com status, código de rastreio e endereço.

## Esquema lógico (tabelas)

| Tabela | Atributos principais | Descrição |
| --- | --- | --- |
| cliente | idCliente (PK), nome, endereco | Cliente da plataforma. |
| cliente_pf | idCliente (PK, FK), cpf (UK) | Cliente pessoa física. |
| cliente_pj | idCliente (PK, FK), cnpj (UK) | Cliente pessoa jurídica. |
| pedido | idPedido (PK), idCliente (FK), idPagamento (FK), status, descricao, frete, dataPedido | Pedido feito por um cliente. |
| pagamento | idPagamento (PK), idCliente (FK), tipo, status | Forma de pagamento cadastrada pelo cliente. |
| entrega | idEntrega (PK), idPedido (FK), status, codigoRastreio, endereco | Entrega de um pedido. |
| produto | idProduto (PK), categoria, descricao, valor | Produto vendido na plataforma. |
| fornecedor | idFornecedor (PK), razaoSocial, cnpj (UK) | Fornecedor de produtos. |
| estoque | idEstoque (PK), local | Estoque onde os produtos são armazenados. |
| vendedor | idVendedor (PK), razaoSocial, cnpj (UK) | Vendedor terceirizado da plataforma. |
| pedido_produto | idPedido (FK), idProduto (FK), quantidade | Itens de um pedido (associativa N:M). |
| produto_fornecedor | idProduto (FK), idFornecedor (FK) | Produtos de cada fornecedor (associativa N:M). |
| produto_estoque | idProduto (FK), idEstoque (FK), quantidade | Produtos em cada estoque (associativa N:M). |
| produto_vendedor | idProduto (FK), idVendedor (FK) | Produtos de cada vendedor (associativa N:M). |

## Arquivos

- `ecommerce.sql` — Script SQL completo: criação do banco de dados e das tabelas (DDL com chaves primárias, estrangeiras e constraints), inserção de dados para testes (DML) e consultas SQL (DQL).

## Consultas SQL (perguntas respondidas)

As consultas do arquivo `ecommerce.sql` respondem às seguintes perguntas e cobrem os tópicos exigidos pelo desafio:

1. **Quantos pedidos foram feitos por cada cliente?** — `SELECT` com `COUNT`, `GROUP BY` e `ORDER BY`.
2. **Algum vendedor também é fornecedor?** — `JOIN` entre vendedor e fornecedor pelo CNPJ.
3. **Relação de produtos, fornecedores e estoques** — `JOIN` entre produto, fornecedor e estoque.
4. **Relação de nomes dos fornecedores e nomes dos produtos** — `JOIN` entre fornecedor e produto.
5. **Pedidos com status específico** — Recuperação simples com `SELECT` e filtro com `WHERE`.
6. **Qual o valor total de cada pedido?** — Atributo derivado (`quantidade * valor`) com `SUM`, `GROUP BY` e `ORDER BY`.
7. **Quais clientes fizeram mais de um pedido?** — Condição de filtro aos grupos com `HAVING`.
8. **Qual a situação da entrega dos pedidos?** — `JOIN` entre pedido, entrega e cliente.

## Ferramentas

- MySQL (script compatível com MySQL 8).
- Modelo construído a partir das aulas do bootcamp (MySQL Workbench).
