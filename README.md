# WealthTech — Data Analytics & Business Intelligence

**Inteligência de negócios aplicada ao Wealth Management: da geração dos dados à tomada de decisão.**

O WealthTech é um projeto autoral de portfólio que simula a operação de uma instituição de Wealth Management. Integra gestão patrimonial, desempenho financeiro e comercial, experiência do cliente (Customer Experience — CX) e estratégias de crescimento e retenção.

Minha experiência como assessor de investimentos orientou a definição dos problemas, indicadores e regras de negócio. O projeto consolida os conhecimentos adquiridos no curso de Data Analytics do Google e os aplica a desafios do mercado financeiro, combinando Python, SQL e Power BI em uma solução analítica de ponta a ponta.

**[Acessar Dashboard Interativo no Power BI (Online)](https://app.powerbi.com/view?r=eyJrIjoiMzViMTY3N2EtMmM5MC00ZGUyLWE1NWYtZDI5Zjk2Nzc2NDg1IiwidCI6IjNiNGM5MjkyLTUzOTUtNGM3Yi04ZGZhLWM2NTcxY2NiM2QwNyJ9)**

[![Página inicial do WealthTech — clique para abrir o dashboard interativo](images/00_inicio.png)](https://app.powerbi.com/view?r=eyJrIjoiMzViMTY3N2EtMmM5MC00ZGUyLWE1NWYtZDI5Zjk2Nzc2NDg1IiwidCI6IjNiNGM5MjkyLTUzOTUtNGM3Yi04ZGZhLWM2NTcxY2NiM2QwNyJ9)

## O que o projeto busca resolver

| Desafio de negócio | Solução analítica |
| --- | --- |
| Monitorar a saúde financeira e comercial da operação | DRE gerencial, evolução do AUM, receitas, margens, ROA, captação líquida (NNM) e desempenho por assessor. |
| Identificar oportunidades de cross-sell e sinais de risco de evasão (churn) | CRM estratégico com gatilhos ponderados, scores de crescimento e retenção e alertas críticos. |
| Acompanhar a experiência do cliente e a qualidade do atendimento | NPS, cobertura das pesquisas, evolução da satisfação e análise por segmento e assessor. |
| Melhorar a adequação das carteiras | Análise de alocação, rentabilidade, concentração e desvios em relação às carteiras de Research. |
| Apoiar o atendimento personalizado | Cliente 360º com dados patrimoniais, comerciais, NPS e Open Finance. |
| Avaliar oportunidades de expansão da receita | Simulação de conversão do modelo de remuneração Rebate para Fee-Based. |

## Dimensão do projeto

| Base analítica simulada | Arquitetura |
| --- | --- |
| 5.000 clientes e 21 assessores/mesas | 14 tabelas físicas em SQLite |
| 130 produtos e 40.303 posições de custódia | 16 views SQL |
| R$ 6,12 bilhões em patrimônio custodiado (set/2026) | 8 dashboards analíticos, além da página inicial |
| R$ 5,95 bilhões em AUM gerencial de fechamento (dez/2026) | 36 entradas no catálogo de CRM: gatilhos, bônus e alertas |

## Arquitetura e tecnologias

```mermaid
flowchart TD
    A[Dados sintéticos] --> C[Python: geração, integração e auditorias]
    B[Mercado: Yahoo Finance, CVM e BCB] --> C
    C --> D[SQLite: armazenamento]
    D --> E[SQL: modelagem e regras de negócio]
    E --> F[Power BI: modelo semântico, DAX e dashboards]
```

| Pilar | Aplicação | Documentação |
| --- | --- | --- |
| **Python** | Simulação estatística, extração de séries de mercado, tratamento, persistência e qualidade dos dados. | [Pipeline Python](python/README_Python.md) |
| **SQL** | Modelagem relacional, agregações, conciliação financeira e regras de negócio, com SQLite e DBeaver. | [Modelagem SQL](sql/README_SQL.md) |
| **Power BI** | Modelo semântico, medidas DAX, visualização interativa e suporte à decisão. | [Business Intelligence](powerbi/README_PowerBI.md) |

## Destaque: CRM estratégico e inteligência de relacionamento

Um dos principais diferenciais do WealthTech é a transformação de sinais cadastrais, patrimoniais e de relacionamento em prioridades de atuação comercial. Cinco módulos SQL — relacionamento, compliance, Research, custódia e risco de evasão — alimentam dois scores explicáveis:

- **Ataque:** oportunidades de captação, expansão do relacionamento, cross-sell (oferta de produtos complementares) e crescimento de receitas.
- **Defesa:** sinais de insatisfação, esvaziamento patrimonial e risco de perda do relacionamento.
- **Alertas críticos:** camada independente de atenção, que pode coexistir com qualquer quadrante.

![Matriz de priorização do CRM — scores médios e volume de clientes por quadrante](images/05a_matriz_priorizacao.png)

Na base simulada, 1.429 clientes estão no quadrante de Crescimento, 874 em Retenção, 189 em Prioridade Dupla e 2.508 em Acompanhamento. Além disso, 1.860 apresentam pelo menos um alerta crítico. A Central de Ação organiza a fila por assessor e evidencia os motivos que sustentam cada prioridade, conectando inteligência analítica à rotina de atendimento.

![Dashboard CRM Central de Ação — fila de clientes priorizados e radar por assessor](images/06_crm_central_acao.png)

Embora construído com dados fictícios, o modelo foi concebido para ser adaptável a bases reais, com recálculo periódico dos indicadores e revisão dos critérios e pesos conforme a estratégia da instituição. Uma implantação corporativa exigiria validação das regras, integração aos sistemas de origem e adequação aos requisitos de governança, privacidade e compliance. Os scores são heurísticos de priorização, não probabilidades preditivas de churn ou de conversão.

[Conheça os critérios, pontuações e bônus do CRM](sql/01_matriz_gatilhos_crm.md) · [Veja o dashboard CRM Estratégico](images/05_crm_estrategico.png).

## Resultados e decisões de negócio

### Gestão executiva e financeira

![Dashboard Executivo e Financeiro](images/02_executivo.png)

No cenário simulado, a receita bruta de 2026 alcança R$ 36,45 milhões (+15,19% em relação a 2025), enquanto o ROA comercial anualizado passa de 0,70% para 0,67%. Essa combinação permite discutir a eficiência da monetização do patrimônio, para além do crescimento da operação.

### NPS e experiência do cliente (Customer Experience)

![Dashboard NPS e Experiência do Cliente](images/09_nps.png)

O painel de Net Promoter Score (NPS) monitora a satisfação, a evolução das avaliações e a qualidade do atendimento por segmento e assessor, apoiando estratégias de Customer Experience (CX).

Entre 2025 e 2026, foram registradas 2.482 avaliações de 2.019 clientes, com NPS geral de **39,81 pontos** e cobertura de 40,38% da base. A integração desses indicadores ao CRM apoia iniciativas de Customer Success, relacionamento proativo, identificação de sinais de churn e priorização de ações de retenção, sem representar resultados efetivamente observados em uma operação real.

### Estratégia Fee-Based

![Dashboard Potencial de Receita Fee-Based](images/10_fee_based.png)

A análise identifica 1.262 clientes elegíveis à migração do modelo de remuneração, segundo os critérios fictícios do projeto. A conversão hipotética de 50% do AUM elegível, mantidas as premissas de patrimônio e taxas, indica um incremento anual estimado de R$ 6,60 milhões em receita patrimonial. O cenário apoia a avaliação de oportunidades por segmento e assessor; não representa receita realizada nem previsão de adesão.

## Competências demonstradas

- **Negócio:** Wealth Management, investimentos, indicadores financeiros, gestão comercial, segmentação, CRM, Customer Experience (CX), NPS e análise de oportunidades de crescimento e retenção.
- **Dados:** Python (Pandas, NumPy), extração de dados de mercado, simulação estatística, SQL (CTEs, JOINs, funções de janela), modelagem relacional e validação de dados.
- **Business Intelligence:** Power Query, DAX, modelagem semântica, análise de indicadores, visualização e comunicação de resultados para diferentes níveis de decisão.

## Como explorar o projeto

A documentação dos três pilares apresenta as metodologias, os códigos e as regras de negócio. Para navegar pelos dashboards ao vivo, acesse o **[Relatório Power BI (público)](https://app.powerbi.com/view?r=eyJrIjoiMzViMTY3N2EtMmM5MC00ZGUyLWE1NWYtZDI5Zjk2Nzc2NDg1IiwidCI6IjNiNGM5MjkyLTUzOTUtNGM3Yi04ZGZhLWM2NTcxY2NiM2QwNyJ9)** ou consulte a [documentação técnica do Power BI](powerbi/01_documentacao_powerbi.md).

Por boas práticas e para não redistribuir bases brutas de cotações, o banco SQLite oficial (`wealthtech_db.sqlite`) e o arquivo `.pbix` não ficam versionados neste repositório, sendo mantidos apenas localmente. Caso deseje reproduzir a camada de dados, execute o notebook Python em um ambiente isolado e siga as orientações dos READMEs técnicos — novas execuções podem produzir pequenas variações nos indicadores.


## Premissas e transparência

Clientes, carteiras, receitas e demais dados operacionais são sintéticos, complementados por referências históricas de mercado. A custódia patrimonial e o AUM gerencial são construídos por metodologias distintas e não constituem uma reconciliação histórica com o NNM. Os resultados ilustram possibilidades de aplicação analítica, não o desempenho de uma instituição real.

Este é um projeto educacional e demonstrativo independente, sem fins comerciais e sem vínculo, afiliação ou endosso das fontes de dados consultadas. As referências históricas de mercado utilizadas na simulação — renda variável e índices via `yfinance`, cotas de fundos via API da CVM e séries de CDI e IPCA via API do Banco Central (SGS) — foram obtidas exclusivamente para fins acadêmicos e processamento analítico; as bases brutas não são redistribuídas neste repositório.

O desenvolvimento contou com apoio de IA generativa, inclusive na escrita e revisão de código, no estudo das metodologias e na documentação. Minha experiência no mercado financeiro orientou as regras de negócio, a interpretação dos resultados e sua validação iterativa.
