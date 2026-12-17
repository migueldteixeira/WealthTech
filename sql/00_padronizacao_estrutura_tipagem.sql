-- ===================================================================
-- SCRIPT COMPLETO DE PADRONIZAÇÃO (EXECUÇÃO LIMPA)
-- Tabela Alvo: Dim_Clientes
-- ===================================================================

-- 1. Desativa checagem de dependências para evitar travamentos de Views
PRAGMA foreign_keys = OFF;

-- 2. ETAPA 1: Cria a tabela temporária com a estrutura e tipos corretos
CREATE TABLE Dim_Clientes_nova (
    id_cliente                    INTEGER PRIMARY KEY,
    nome_cliente                  TEXT,
    tipo_pessoa                   TEXT,
    dt_nascimento                 DATE,
    dt_abertura_conta             DATE,
    uf_cliente                    TEXT,
    segmento_cliente              TEXT,
    perfil_risco                  TEXT,
    perfil_comportamental         TEXT,
    canal_origem                  TEXT,
    dt_ultimo_suitability         DATE,
    dt_ultimo_contato_assessor    DATE,
    idade_cliente                 INTEGER,
    patrimonio_base_geracao       REAL,
    codigo_assessor               INTEGER,
    suitability_vencido           TEXT,
    conta_zerada                  TEXT,
    termo_cvm179_assinado         TEXT,
    open_finance_ativo            TEXT
);

-- 3. ETAPA 2: Copia os dados da tabela original para a temporária convertendo os tipos
INSERT INTO Dim_Clientes_nova 
SELECT 
    CAST(id_cliente AS INTEGER),
    nome_cliente,
    tipo_pessoa,
    DATE(dt_nascimento),
    DATE(dt_abertura_conta),
    uf_cliente,
    segmento_cliente,
    perfil_risco,
    perfil_comportamental,
    canal_origem,
    DATE(dt_ultimo_suitability),
    DATE(dt_ultimo_contato_assessor),
    CAST(idade_cliente AS INTEGER),
    CAST(REPLACE(patrimonio_base_geracao, ',', '.') AS REAL),
    CAST(codigo_assessor AS INTEGER),
    suitability_vencido,
    conta_zerada,
    termo_cvm179_assinado,
    open_finance_ativo
FROM Dim_Clientes;

-- 4. ETAPA 3: Remove a tabela antiga com tipos incorretos
DROP TABLE Dim_Clientes;

-- 5. ETAPA 4: Recria a tabela oficial no formato correto
CREATE TABLE Dim_Clientes (
    id_cliente                    INTEGER PRIMARY KEY,
    nome_cliente                  TEXT,
    tipo_pessoa                   TEXT,
    dt_nascimento                 DATE,
    dt_abertura_conta             DATE,
    uf_cliente                    TEXT,
    segmento_cliente              TEXT,
    perfil_risco                  TEXT,
    perfil_comportamental         TEXT,
    canal_origem                  TEXT,
    dt_ultimo_suitability         DATE,
    dt_ultimo_contato_assessor    DATE,
    idade_cliente                 INTEGER,
    patrimonio_base_geracao       REAL,
    codigo_assessor               INTEGER,
    suitability_vencido           TEXT,
    conta_zerada                  TEXT,
    termo_cvm179_assinado         TEXT,
    open_finance_ativo            TEXT
);

-- 6. ETAPA 5: Move os dados convertidos para a nova tabela oficial
INSERT INTO Dim_Clientes 
SELECT * FROM Dim_Clientes_nova;

-- 7. ETAPA 6: Limpa a tabela temporária
DROP TABLE Dim_Clientes_nova;

-- 8. Reativa checagem de dependências
PRAGMA foreign_keys = ON;


-- ===================================================================
-- SCRIPT DE PADRONIZAÇÃO DE ESTRUTURA E TIPAGEM (SQLite / DBeaver)
-- Tabela Alvo: Dim_Produtos
-- ===================================================================

-- 1. Desativa a checagem de dependências temporariamente
PRAGMA foreign_keys = OFF;

-- 2. ETAPA 1: Cria a tabela temporária com coberto_fgc como INTEGER e data_vencimento como DATE
CREATE TABLE Dim_Produtos_nova (
    id_produto           INTEGER PRIMARY KEY,
    nome_produto         TEXT,
    classe_ativo         TEXT,
    setor                TEXT,
    emissor              TEXT,
    coberto_fgc          INTEGER,
    nivel_risco          INTEGER,
    indexador            TEXT,
    taxa_emissao         REAL,
    taxa_mercado         REAL,
    preco_referencia     REAL,
    ticker               TEXT,
    data_vencimento      DATE,
    cnpj_fundo           TEXT,
    preco_corte_base     REAL,
    categoria_analise    TEXT,
    fee_rebate_anual     REAL
);

-- 3. ETAPA 2: Copia os dados convertendo coberto_fgc para 1/0 e data_vencimento para ISO
INSERT INTO Dim_Produtos_nova 
SELECT 
    id_produto,
    nome_produto,
    classe_ativo,
    setor,
    emissor,
    coberto_fgc,
    nivel_risco,
    indexador,
    taxa_emissao,
    taxa_mercado,
    preco_referencia,
    ticker,
    DATE(data_vencimento),
    cnpj_fundo,
    preco_corte_base,
    categoria_analise,
    fee_rebate_anual
FROM Dim_Produtos;

-- 4. ETAPA 3: Remove a tabela antiga despadronizada
DROP TABLE Dim_Produtos;

-- 5. ETAPA 4: Recria a tabela oficial no formato correto
CREATE TABLE Dim_Produtos (
    id_produto           INTEGER PRIMARY KEY,
    nome_produto         TEXT,
    classe_ativo         TEXT,
    setor                TEXT,
    emissor              TEXT,
    coberto_fgc          INTEGER,
    nivel_risco          INTEGER,
    indexador            TEXT,
    taxa_emissao         REAL,
    taxa_mercado         REAL,
    preco_referencia     REAL,
    ticker               TEXT,
    data_vencimento      DATE,
    cnpj_fundo           TEXT,
    preco_corte_base     REAL,
    categoria_analise    TEXT,
    fee_rebate_anual     REAL
);

-- 6. ETAPA 5: Transfere os dados limpos para a tabela oficial
INSERT INTO Dim_Produtos 
SELECT * FROM Dim_Produtos_nova;

-- 7. ETAPA 6: Remove a tabela temporária
DROP TABLE Dim_Produtos_nova;

-- 8. Reativa a checagem de dependências
PRAGMA foreign_keys = ON;


-- ===================================================================
-- SCRIPT DE PADRONIZAÇÃO DE ESTRUTURA E TIPAGEM (SQLite / DBeaver)
-- Tabela Alvo: Fato_Benchmarks
-- ===================================================================

-- 1. Desativa a checagem de dependências temporariamente
PRAGMA foreign_keys = OFF;

-- 2. ETAPA 1: Cria a tabela temporária com data_historico como DATE
CREATE TABLE Fato_Benchmarks_nova (
    id_benchmark                 INTEGER PRIMARY KEY,
    data_historico               DATE,
    nome_benchmark               TEXT,
    valor_indice                 REAL,
    rentabilidade_acumulada_pct  REAL
);

-- 3. ETAPA 2: Copia os dados convertendo apenas a data para o padrão ISO
INSERT INTO Fato_Benchmarks_nova 
SELECT 
    id_benchmark,
    DATE(data_historico),
    nome_benchmark,
    valor_indice,
    rentabilidade_acumulada_pct
FROM Fato_Benchmarks;

-- 4. ETAPA 3: Remove a tabela antiga despadronizada
DROP TABLE Fato_Benchmarks;

-- 5. ETAPA 4: Recria a tabela oficial no formato correto
CREATE TABLE Fato_Benchmarks (
    id_benchmark                 INTEGER PRIMARY KEY,
    data_historico               DATE,
    nome_benchmark               TEXT,
    valor_indice                 REAL,
    rentabilidade_acumulada_pct  REAL
);

-- 6. ETAPA 5: Transfere os dados limpos para a tabela oficial
INSERT INTO Fato_Benchmarks 
SELECT * FROM Fato_Benchmarks_nova;

-- 7. ETAPA 6: Remove a tabela temporária
DROP TABLE Fato_Benchmarks_nova;

-- 8. Reativa a checagem de dependências
PRAGMA foreign_keys = ON;

-- ===================================================================
-- SCRIPT DE PADRONIZAÇÃO DE ESTRUTURA E TIPAGEM (SQLite / DBeaver)
-- Tabela Alvo: Fato_Custodia
-- ===================================================================

-- 1. Desativa a checagem de dependências temporariamente
PRAGMA foreign_keys = OFF;

-- 2. ETAPA 1: Cria a tabela temporária com a estrutura e os tipos corretos
CREATE TABLE Fato_Custodia_nova (
    id_custodia                     INTEGER PRIMARY KEY,
    id_cliente                      INTEGER,
    id_produto                      INTEGER,
    nome_produto                    TEXT,
    classe_ativo                    TEXT,
    data_aplicacao                  DATE,
    data_vencimento                 DATE,
    safra_aplicacao                 INTEGER,
    valor_aplicado_inicial          REAL,
    valor_investido_curva           REAL,
    valor_atual_mercado             REAL,
    valor_liquido_estimado          REAL,
    quantidade_cotas                REAL,
    preco_medio_compra              REAL,
    taxa_contratada                 REAL,
    rentabilidade_percentual        REAL,
    percentual_ativo_na_carteira    REAL,
    lucro_prejuizo_reais            REAL,
    imposto_renda_reais             REAL,
    aliquota_ir_estimada            REAL
);

-- 3. ETAPA 2: Copia os dados convertendo as colunas de data para o formato ISO
INSERT INTO Fato_Custodia_nova 
SELECT 
    id_custodia,
    id_cliente,
    id_produto,
    nome_produto,
    classe_ativo,
    DATE(data_aplicacao),
    DATE(data_vencimento),
    safra_aplicacao,
    valor_aplicado_inicial,
    valor_investido_curva,
    valor_atual_mercado,
    valor_liquido_estimado,
    quantidade_cotas,
    preco_medio_compra,
    taxa_contratada,
    rentabilidade_percentual,
    percentual_ativo_na_carteira,
    lucro_prejuizo_reais,
    imposto_renda_reais,
    aliquota_ir_estimada
FROM Fato_Custodia;

-- 4. ETAPA 3: Remove a tabela antiga despadronizada
DROP TABLE Fato_Custodia;

-- 5. ETAPA 4: Recria a tabela oficial no formato correto
CREATE TABLE Fato_Custodia (
    id_custodia                     INTEGER PRIMARY KEY,
    id_cliente                      INTEGER,
    id_produto                      INTEGER,
    nome_produto                    TEXT,
    classe_ativo                    TEXT,
    data_aplicacao                  DATE,
    data_vencimento                 DATE,
    safra_aplicacao                 INTEGER,
    valor_aplicado_inicial          REAL,
    valor_investido_curva           REAL,
    valor_atual_mercado             REAL,
    valor_liquido_estimado          REAL,
    quantidade_cotas                REAL,
    preco_medio_compra              REAL,
    taxa_contratada                 REAL,
    rentabilidade_percentual        REAL,
    percentual_ativo_na_carteira    REAL,
    lucro_prejuizo_reais            REAL,
    imposto_renda_reais             REAL,
    aliquota_ir_estimada            REAL
);

-- 6. ETAPA 5: Transfere os dados limpos para a tabela oficial
INSERT INTO Fato_Custodia 
SELECT * FROM Fato_Custodia_nova;

-- 7. ETAPA 6: Remove a tabela temporária
DROP TABLE Fato_Custodia_nova;

-- 8. Reativa a checagem de dependências
PRAGMA foreign_keys = ON;

-- ===================================================================
-- SCRIPT DE PADRONIZAÇÃO DE ESTRUTURA E TIPAGEM (SQLite / DBeaver)
-- Tabela Alvo: Fato_Historico_Precos
-- ===================================================================

-- 1. Desativa a checagem de dependências temporariamente
PRAGMA foreign_keys = OFF;

-- 2. ETAPA 1: Cria a tabela temporária com a estrutura e tipos corretos
CREATE TABLE Fato_Historico_Precos_nova (
    id_historico_preco    INTEGER PRIMARY KEY,
    id_produto            INTEGER,
    data_historico        DATE,
    preco_fechamento      REAL,
    tipo_precificacao     TEXT
);

-- 3. ETAPA 2: Copia os dados aplicando a conversão DATE na data_historico
INSERT INTO Fato_Historico_Precos_nova 
SELECT 
    id_historico_preco,
    id_produto,
    DATE(data_historico),
    preco_fechamento,
    tipo_precificacao
FROM Fato_Historico_Precos;

-- 4. ETAPA 3: Remove a tabela antiga despadronizada
DROP TABLE Fato_Historico_Precos;

-- 5. ETAPA 4: Recria a tabela oficial no formato correto
CREATE TABLE Fato_Historico_Precos (
    id_historico_preco    INTEGER PRIMARY KEY,
    id_produto            INTEGER,
    data_historico        DATE,
    preco_fechamento      REAL,
    tipo_precificacao     TEXT
);

-- 6. ETAPA 5: Transfere os dados limpos para a tabela oficial
INSERT INTO Fato_Historico_Precos 
SELECT * FROM Fato_Historico_Precos_nova;

-- 7. ETAPA 6: Remove a tabela temporária
DROP TABLE Fato_Historico_Precos_nova;

-- 8. Reativa a checagem de dependências
PRAGMA foreign_keys = ON;

-- ===================================================================
-- SCRIPT DE PADRONIZAÇÃO DE ESTRUTURA E TIPAGEM (SQLite / DBeaver)
-- Tabela Alvo: Fato_NPS
-- ===================================================================

-- 1. Desativa a checagem de dependências temporariamente
PRAGMA foreign_keys = OFF;

-- 2. ETAPA 1: Cria a tabela temporária com data_pesquisa como DATE e nota_nps/IDs como INTEGER
CREATE TABLE Fato_NPS_nova (
    id_avaliacao          INTEGER PRIMARY KEY,
    id_cliente            INTEGER,
    codigo_assessor       INTEGER,
    data_pesquisa         DATE,
    nota_nps              INTEGER,
    classificacao         TEXT,
    comentario_cliente    TEXT
);

-- 3. ETAPA 2: Copia os dados convertendo a data para ISO e garantindo os tipos numéricos
INSERT INTO Fato_NPS_nova 
SELECT 
    CAST(id_avaliacao AS INTEGER),
    CAST(id_cliente AS INTEGER),
    CAST(codigo_assessor AS INTEGER),
    DATE(data_pesquisa),
    CAST(nota_nps AS INTEGER),
    classificacao,
    comentario_cliente
FROM Fato_NPS;

-- 4. ETAPA 3: Remove a tabela antiga despadronizada
DROP TABLE Fato_NPS;

-- 5. ETAPA 4: Recria a tabela oficial no formato correto
CREATE TABLE Fato_NPS (
    id_avaliacao          INTEGER PRIMARY KEY,
    id_cliente            INTEGER,
    codigo_assessor       INTEGER,
    data_pesquisa         DATE,
    nota_nps              INTEGER,
    classificacao         TEXT,
    comentario_cliente    TEXT
);

-- 6. ETAPA 5: Transfere os dados limpos para a tabela oficial
INSERT INTO Fato_NPS 
SELECT * FROM Fato_NPS_nova;

-- 7. ETAPA 6: Remove a tabela temporária
DROP TABLE Fato_NPS_nova;

-- 8. Reativa a checagem de dependências
PRAGMA foreign_keys = ON;


