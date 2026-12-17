# WealthTech — Padronização de estrutura e tipagem SQL

**Pilar SQL | Preparação do banco de dados SQLite | Ambiente: DBeaver**

## 1. Objetivo

Registrar a etapa de adequação da estrutura das tabelas geradas pelo pipeline Python, preparando a base para a construção das views analíticas e o consumo no Power BI.

A padronização define explicitamente os tipos declarados das colunas, estabelece chaves primárias e uniformiza datas e determinados campos numéricos. O procedimento foi estruturado como uma reconstrução de tabelas, preservando os nomes oficiais e buscando manter os registros e as regras de negócio já definidos na geração dos dados.

**Escopo:** seis tabelas, sendo duas dimensões e quatro fatos. Não se trata de uma nova geração de dados, de uma auditoria financeira ou de uma alteração nas views.

**Arquivo de referência:** `00_padronizacao_estrutura_tipagem.sql` (cópia do script fornecido, sem alteração das instruções SQL).

## 2. Posição no fluxo do projeto

```text
Pipeline Python → Banco SQLite gerado → Padronização SQL
    → Validações e profiling → Views analíticas → Power BI
```

O Python gera e persiste os dados. A etapa SQL explicita a estrutura relacional das tabelas selecionadas. A camada de views utiliza essa base para construir indicadores e regras analíticas de Wealth Management.

Para uma nova construção do banco, a sequência recomendada é realizar a padronização antes da criação das views. A execução do pipeline com `if_exists="replace"` pode sobrescrever a estrutura padronizada.

## 3. Tabelas contempladas

| Tabela | Granularidade | Chave primária declarada | Registros de referência¹ |
| --- | --- | --- | ---: |
| `Dim_Clientes` | Um cliente | `id_cliente` | 5.000 |
| `Dim_Produtos` | Um produto | `id_produto` | 130 |
| `Fato_Benchmarks` | Um benchmark em uma data | `id_benchmark` | 516 |
| `Fato_Custodia` | Uma posição de custódia | `id_custodia` | 40.303 |
| `Fato_Historico_Precos` | Um produto em uma data de referência | `id_historico_preco` | 9.722 |
| `Fato_NPS` | Uma resposta à pesquisa | `id_avaliacao` | 2.482 |

¹ Volumes do pipeline Python validado anteriormente, utilizados como referência; não constituem uma nova medição pós-padronização. As demais tabelas do projeto não são reconstruídas pelo script recebido. As granularidades são conceituais: o script impõe a chave primária individual, mas não restrições de unicidade para todas as combinações de negócio.

## 4. Metodologia de reconstrução das tabelas

O procedimento se repete para cada uma das seis tabelas. Em vez de alterar diretamente o tipo de uma coluna, cria-se uma estrutura intermediária, transfere-se o conteúdo com as conversões previstas e reconstrói-se a tabela oficial.

| Etapa | Instrução | Finalidade |
| --- | --- | --- |
| 1 | `PRAGMA foreign_keys = OFF` | Desabilitar temporariamente a fiscalização de chaves estrangeiras na conexão, quando aplicável. |
| 2 | `CREATE TABLE ..._nova` | Criar uma tabela intermediária com estrutura declarada e chave primária. |
| 3 | `INSERT INTO ..._nova SELECT ...` | Copiar os registros e aplicar as conversões necessárias. |
| 4 | `DROP TABLE ...` | Remover a tabela original após a cópia. |
| 5 | `CREATE TABLE ...` | Recriar a tabela oficial com a estrutura padronizada. |
| 6 | `INSERT INTO ... SELECT * FROM ..._nova` | Transferir os registros da estrutura intermediária para a oficial. |
| 7 | `DROP TABLE ..._nova` | Remover a estrutura intermediária. |
| 8 | `PRAGMA foreign_keys = ON` | Solicitar a reativação da fiscalização de chaves estrangeiras na conexão. |

**Observação:** embora o script chame as tabelas `_nova` de temporárias, elas são tabelas comuns do banco, criadas com `CREATE TABLE`, e não com `CREATE TEMP TABLE`. Devem ser removidas ao final do procedimento.

### Exemplo completo — Fato_Benchmarks

O exemplo abaixo reproduz o padrão de reconstrução usado no script original, omitindo somente seus comentários de organização:

```sql
PRAGMA foreign_keys = OFF;

CREATE TABLE Fato_Benchmarks_nova (
    id_benchmark                INTEGER PRIMARY KEY,
    data_historico              DATE,
    nome_benchmark              TEXT,
    valor_indice                REAL,
    rentabilidade_acumulada_pct REAL
);

INSERT INTO Fato_Benchmarks_nova
SELECT id_benchmark, DATE(data_historico), nome_benchmark,
       valor_indice, rentabilidade_acumulada_pct
FROM Fato_Benchmarks;

DROP TABLE Fato_Benchmarks;

CREATE TABLE Fato_Benchmarks (
    id_benchmark                INTEGER PRIMARY KEY,
    data_historico              DATE,
    nome_benchmark              TEXT,
    valor_indice                REAL,
    rentabilidade_acumulada_pct REAL
);

INSERT INTO Fato_Benchmarks
SELECT * FROM Fato_Benchmarks_nova;

DROP TABLE Fato_Benchmarks_nova;
PRAGMA foreign_keys = ON;
```

A dupla reconstrução (intermediária e oficial) mantém o nome original da tabela sem empregar `ALTER TABLE ... RENAME TO`. O `SELECT *` funciona neste script porque as duas estruturas possuem as mesmas colunas, na mesma ordem. A correspondência posicional precisa ser preservada.

## 5. Detalhamento por tabela

### 5.1. Dim_Clientes

**Finalidade:** padronizar o cadastro para os relacionamentos analíticos, segmentação, patrimônio de referência e avaliações de relacionamento.

| Campo(s) | Tipo declarado | Tratamento no SELECT |
| --- | --- | --- |
| `id_cliente` | `INTEGER PRIMARY KEY` | `CAST(id_cliente AS INTEGER)` |
| `idade_cliente`, `codigo_assessor` | `INTEGER` | `CAST(... AS INTEGER)` |
| `dt_nascimento`, `dt_abertura_conta`, `dt_ultimo_suitability`, `dt_ultimo_contato_assessor` | `DATE` | `DATE(...)` |
| `patrimonio_base_geracao` | `REAL` | `CAST(REPLACE(patrimonio_base_geracao, ',', '.') AS REAL)` |
| `nome_cliente`, `tipo_pessoa`, `uf_cliente`, `segmento_cliente`, `perfil_risco`, `perfil_comportamental`, `canal_origem` | `TEXT` | Cópia direta |
| `suitability_vencido`, `conta_zerada`, `termo_cvm179_assinado`, `open_finance_ativo` | `TEXT` | Cópia direta |

**Conceito aplicado:** a expressão `REPLACE` troca a vírgula pelo ponto decimal antes da conversão para `REAL`. Por exemplo, o texto `'1500,50'` torna-se `'1500.50'`, convertido em 1500,5. Não é uma rotina completa de limpeza de moeda ou separadores de milhares.

**Atenção:** os quatro indicadores cadastrais foram declarados como `TEXT`, e não como `INTEGER` ou booleanos. O script não converte esses campos explicitamente em 0/1. Consultas posteriores devem respeitar a representação armazenada e a semântica do indicador. Não se presume equivalência jurídica entre o termo CVM 179 e um contrato de remuneração Fee-Based; esse uso é uma premissa sintética do projeto.

### 5.2. Dim_Produtos

**Finalidade:** estruturar o catálogo utilizado na custódia e nas análises de risco, rentabilidade, FGC e receitas.

| Campo(s) | Tipo declarado | Tratamento no SELECT |
| --- | --- | --- |
| `id_produto` | `INTEGER PRIMARY KEY` | Cópia direta |
| `coberto_fgc`, `nivel_risco` | `INTEGER` | Cópia direta; afinidade inteira na tabela de destino |
| `taxa_emissao`, `taxa_mercado`, `preco_referencia`, `preco_corte_base`, `fee_rebate_anual` | `REAL` | Cópia direta |
| `data_vencimento` | `DATE` | `DATE(data_vencimento)` |
| `nome_produto`, `classe_ativo`, `setor`, `emissor`, `indexador`, `ticker`, `cnpj_fundo`, `categoria_analise` | `TEXT` | Cópia direta |

O campo `coberto_fgc` recebe declaração `INTEGER`. Se os dados de origem já contiverem 0/1 ou textos numéricos compatíveis, a afinidade permite armazená-los como inteiros. O script não inclui `CASE`, `CAST` explícito ou `CHECK` que garanta o domínio 0/1. O CNPJ permanece textual, evitando que o tratamento como número descarte zeros iniciais já existentes.

### 5.3. Fato_Benchmarks

**Finalidade:** padronizar as séries de referência para comparações de desempenho.

| Campo(s) | Tipo declarado | Tratamento no SELECT |
| --- | --- | --- |
| `id_benchmark` | `INTEGER PRIMARY KEY` | Cópia direta |
| `data_historico` | `DATE` | `DATE(data_historico)` |
| `nome_benchmark` | `TEXT` | Cópia direta |
| `valor_indice`, `rentabilidade_acumulada_pct` | `REAL` | Cópia direta |

A data é a única coluna com transformação explícita na seleção. Os índices e rentabilidades não são recalculados.

### 5.4. Fato_Custodia

**Finalidade:** estruturar as posições dos clientes para consolidação patrimonial e análises de rentabilidade, tributação estimada e marcação a mercado.

| Campo(s) | Tipo declarado | Tratamento no SELECT |
| --- | --- | --- |
| `id_custodia` | `INTEGER PRIMARY KEY` | Cópia direta |
| `id_cliente`, `id_produto`, `safra_aplicacao` | `INTEGER` | Cópia direta |
| `nome_produto`, `classe_ativo` | `TEXT` | Cópia direta |
| `data_aplicacao`, `data_vencimento` | `DATE` | `DATE(...)` |
| `valor_aplicado_inicial`, `valor_investido_curva`, `valor_atual_mercado`, `valor_liquido_estimado` | `REAL` | Cópia direta |
| `quantidade_cotas`, `preco_medio_compra`, `taxa_contratada`, `rentabilidade_percentual`, `percentual_ativo_na_carteira` | `REAL` | Cópia direta |
| `lucro_prejuizo_reais`, `imposto_renda_reais`, `aliquota_ir_estimada` | `REAL` | Cópia direta |

A reconstrução não recalcula os valores de custódia, a rentabilidade, o imposto de renda ou a marcação a mercado. Também não corrige limitações de geração dos campos de quantidade e preço médio para renda fixa direta. O tratamento explícito concentra-se nas datas.

### 5.5. Fato_Historico_Precos

**Finalidade:** padronizar a referência temporal das cotações utilizadas na construção e validação das posições.

| Campo(s) | Tipo declarado | Tratamento no SELECT |
| --- | --- | --- |
| `id_historico_preco` | `INTEGER PRIMARY KEY` | Cópia direta |
| `id_produto` | `INTEGER` | Cópia direta |
| `data_historico` | `DATE` | `DATE(data_historico)` |
| `preco_fechamento` | `REAL` | Cópia direta |
| `tipo_precificacao` | `TEXT` | Cópia direta |

A normalização facilita os filtros por período e o relacionamento por produto e data. Não há preenchimento de cotações ausentes, alteração de periodicidade ou deduplicação de produto/data neste script.

### 5.6. Fato_NPS

**Finalidade:** estruturar as pesquisas de satisfação para a análise de notas, classificações e evolução temporal do NPS.

| Campo(s) | Tipo declarado | Tratamento no SELECT |
| --- | --- | --- |
| `id_avaliacao` | `INTEGER PRIMARY KEY` | `CAST(id_avaliacao AS INTEGER)` |
| `id_cliente`, `codigo_assessor`, `nota_nps` | `INTEGER` | `CAST(... AS INTEGER)` |
| `data_pesquisa` | `DATE` | `DATE(data_pesquisa)` |
| `classificacao`, `comentario_cliente` | `TEXT` | Cópia direta |

O script não recalcula o NPS ou altera a classificação das respostas. Também não impõe `CHECK` para restringir as notas ao intervalo de 0 a 10.

## 6. Conceitos SQL aplicados

### DDL e DML

- **DDL (Data Definition Language):** `CREATE TABLE` e `DROP TABLE` definem ou alteram a estrutura do banco.
- **DML (Data Manipulation Language):** `INSERT INTO ... SELECT ...` transfere os registros entre tabelas sem exigir inserções individuais.
- **PRAGMA:** instruções específicas do SQLite para configurar ou inspecionar o funcionamento do banco/conexão.

### Tipos declarados e afinidade no SQLite

| Declaração | Finalidade no projeto |
| --- | --- |
| `INTEGER` | IDs, notas, idade, safra e flags numéricas. |
| `INTEGER PRIMARY KEY` | Identificação única da linha; neste formato é alias do `rowid` nas tabelas comuns do SQLite. |
| `REAL` | Valores financeiros, taxas, preços e proporções. |
| `TEXT` | Nomes, categorias, identificadores textuais e indicadores cadastrais definidos dessa maneira. |
| `DATE` | Convenção de declaração temporal, com afinidade NUMERIC no SQLite; não é um tipo de armazenamento nativo de data. |

O SQLite utiliza tipagem dinâmica. Os tipos declarados orientam a afinidade das colunas, mas em tabelas comuns não garantem, por si só, que todos os registros possuam exatamente o tipo pretendido. `REAL` também não constitui um tipo decimal de precisão fixa para contabilidade.

A função `DATE()` retorna uma data textual no formato ISO `AAAA-MM-DD` quando a entrada é reconhecida. Exemplo: `DATE('2026-09-30 14:30:00')` retorna `'2026-09-30'`. Entradas incompatíveis podem retornar `NULL`; o script não possui tratamento explícito para esse caso.

`CAST` realiza conversões explícitas de tipo. No SQLite, textos numéricos malformados podem ser convertidos em zero ou em um valor parcial, em vez de gerar erro. Por isso, conversão não equivale a validação.

### Chaves primárias, relacionamentos e views

Cada tabela reconstruída recebe uma chave primária inteira. Essa restrição impede IDs duplicados, mas não equivale à implementação de todas as chaves estrangeiras e regras de negócio.

`PRAGMA foreign_keys = OFF` não desativa a validação das views. Controla a fiscalização de chaves estrangeiras na conexão; a mudança não tem efeito se for solicitada dentro de uma transação ativa. O script não declara cláusulas `FOREIGN KEY` nas seis novas estruturas. Reativar o PRAGMA não cria essas restrições nem verifica automaticamente a validade dos relacionamentos já existentes.

A manutenção do nome oficial das tabelas favorece a compatibilidade com as views dependentes, mas a remoção e recriação das tabelas não garante a preservação de índices, triggers ou restrições não reproduzidas no DDL. Views devem ser testadas após a migração, caso já existam.

## 7. Orientações de execução e validação

O script contém `DROP TABLE` e não inclui `BEGIN`/`COMMIT`, rollback explícito ou verificações automáticas entre a cópia e a exclusão da tabela de origem. Portanto, não deve ser executado diretamente sobre a única cópia oficial do banco.

Em uma eventual reconstrução, recomenda-se:

1. Preservar um backup consistente do banco de origem.
2. Executar em uma cópia de trabalho, preferencialmente antes da criação das views, verificando o modo de transação do DBeaver e se não há tabelas `_nova` remanescentes.
3. Conferir a volumetria e os tipos antes e depois das conversões, bem como os totais financeiros relevantes e os nulos introduzidos.
4. Verificar as chaves e os relacionamentos e confirmar o funcionamento das views antes do consumo pelo Power BI.

### Consultas simples de conferência (opcionais)

As consultas abaixo são sugestões de verificação, não fazem parte do script histórico e não foram executadas nesta documentação.

```sql
-- Estrutura declarada e indicação de chave primária
PRAGMA table_info(Dim_Clientes);

-- Tipo efetivamente armazenado nas flags de Open Finance
SELECT typeof(open_finance_ativo) AS tipo_armazenado,
       open_finance_ativo, COUNT(*) AS registros
FROM Dim_Clientes
GROUP BY typeof(open_finance_ativo), open_finance_ativo;

-- Verificar a representação do indicador FGC
SELECT typeof(coberto_fgc) AS tipo_armazenado,
       coberto_fgc, COUNT(*) AS registros
FROM Dim_Produtos
GROUP BY typeof(coberto_fgc), coberto_fgc;

-- Comparar contagem e patrimônio com os valores anteriores à migração
SELECT COUNT(*) AS posicoes,
       ROUND(SUM(valor_atual_mercado), 2) AS patrimonio
FROM Fato_Custodia;

-- Conferir se ficaram tabelas intermediárias
SELECT name FROM sqlite_master
WHERE type = 'table' AND name LIKE '%\_nova' ESCAPE '\';

-- Verificação de integridade estrutural do banco
PRAGMA integrity_check;
```

O `integrity_check` verifica a estrutura do banco, mas não substitui a auditoria de negócio ou a validação de chaves estrangeiras. As contagens também não bastam para confirmar que os valores foram integralmente preservados.

## 8. Resultado pretendido e contribuição para o projeto

A padronização estabelece uma estrutura SQL explícita para seis tabelas do WealthTech, uniformizando datas e tipos declarados, com chaves primárias identificadas. Essa etapa aproxima a base gerada em Python da camada relacional utilizada nas views e no Power BI, facilitando a documentação do modelo e a consistência das consultas.

Ela demonstra conceitos de DDL, DML, conversão de tipos, afinidade do SQLite, estruturação de chaves e migração de dados. As validações analíticas e financeiras permanecem nas auditorias e nos scripts de profiling do projeto.

**Registro da revisão:** documentação produzida a partir do script original fornecido. Nenhum comando de reconstrução foi reexecutado, nenhuma tabela foi alterada e nenhum resultado pós-migração foi inferido como validado. As recomendações acima são explicativas e não representam alterações na implementação histórica.
