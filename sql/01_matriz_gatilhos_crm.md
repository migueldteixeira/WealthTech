# WealthTech | CRM — matriz de gatilhos e scores

![Matriz de Gatilhos e Scores de CRM](../images/matriz_gatilhos_crm.png)

## Objetivo

Transformar informações patrimoniais, cadastrais, comerciais e de relacionamento em sinais explicáveis de oportunidade e risco, apoiando a priorização do atendimento. A modelagem é baseada em regras de negócio determinísticas (heurísticas), não em um modelo de machine learning ou em probabilidades de conversão e evasão.

## Arquitetura SQL

| Módulo | Responsabilidade | Script |
| --- | --- | --- |
| Relacionamento | Recência do contato, aniversários, proximidade e elegibilidade Fee-Based | [`vw_stg_crm_relacionamento`](views/vw_stg_crm_relacionamento.sql) |
| Compliance | Suitability, concentração e adequação ao perfil | [`vw_stg_crm_compliance`](views/vw_stg_crm_compliance.sql) |
| Research | Desvios entre carteira atual e recomendada | [`vw_stg_crm_research_rebalanceamento`](views/vw_stg_crm_research_rebalanceamento.sql) |
| Custódia | Liquidez, vencimentos, exposição, saldo e marcação a mercado | [`vw_stg_crm_oportunidades_custodia`](views/vw_stg_crm_oportunidades_custodia.sql) |
| Risco de evasão | Variação patrimonial, fluxo líquido, NPS e Share of Wallet | [`vw_stg_crm_risco_evasao`](views/vw_stg_crm_risco_evasao.sql) |

Os módulos geram flags binárias (0 ou 1). A view [`vw_crm_score_global`](views/vw_crm_score_global.sql) reúne essas flags por cliente, calcula os scores e produz os motivos de abordagem. A view [`vw_crm_detalhamento_gatilhos`](views/vw_crm_detalhamento_gatilhos.sql) apresenta uma linha por cliente, categoria e código de gatilho ativo, com o rótulo e a pontuação de referência.

O catálogo possui **36 entradas por categoria**: 14 fatores de Ataque, 11 fatores de Defesa, cinco bônus e seis alertas críticos. O NPS detrator aparece em duas categorias distintas.

## 1. Score de Ataque — crescimento e oportunidades

| Gatilho | Critério de ativação | Pontos |
| --- | --- | ---: |
| Liquidez ociosa | Saldo em conta superior a R$ 10 mil ou a 5% do patrimônio (patrimônio positivo no critério proporcional) | 20 |
| Vencimento próximo | Posição de renda fixa direta com vencimento entre 1 e 60 dias | 15 |
| Pós-fixado relevante | Posição de pelo menos R$ 20 mil, indexada ao CDI ou à Selic, em renda fixa bancária, Tesouro Direto ou fundo de renda fixa | 15 |
| Oportunidade CVM 179 | Patrimônio de pelo menos R$ 500 mil e termo não assinado (proxy de elegibilidade Fee-Based no projeto) | 10 |
| Arrojado subalocado | Perfil Arrojado com mais de 70% do patrimônio no grupo de renda fixa e caixa | 10 |
| Rebalanceamento conservador | Patrimônio positivo e desvio total de alocação superior a 15% | 5 |
| Sem Open Finance | Indicador de consentimento igual a 0 ou ausente, no universo da view de evasão | 5 |
| NPS promotor | Nota de referência de 9 a 10 | 5 |
| Aniversários | Aniversário do cliente ou da abertura da conta na data-base (dia e mês) | 5 |
| Saldo negativo leve | Saldo em conta negativo, de −R$ 1.000 inclusive até zero exclusive | 5 |
| Ágio MTM | Renda fixa direta PRE ou IPCA com valor de mercado pelo menos 10% acima da curva positiva | 3 |
| Rebalanceamento moderado/arrojado | Patrimônio positivo e desvio superior a 25% (Moderado) ou 35% (Arrojado) | 3 |
| Eficiência fiscal (IR 15%) | Posição elegível com alíquota estimada de 15%, conforme classe, indexador e condição de marcação a mercado¹ | 2 |
| Geolocalização | UF do cliente igual à UF-base do assessor, ambas preenchidas | 2 |

¹ Classes elegíveis: Tesouro Direto, crédito privado, renda fixa bancária, fundos multimercado e fundos de renda fixa. Além disso, exige indexador CDI/SELIC, ou uma das duas classes de fundos citadas, ou indexador IPCA/PRE com valor de mercado maior ou igual ao valor na curva. A regra sinaliza uma oportunidade de análise, não uma recomendação fiscal.

### Bônus de Ataque

| Combinação | Condição simultânea | Pontos adicionais |
| --- | --- | ---: |
| Promotor com potencial de captura | NPS promotor **e** (sem Open Finance **ou** baixo Share of Wallet) | 20 |
| Arrojado com liquidez | Arrojado subalocado **e** liquidez ociosa | 15 |

## 2. Score de Defesa — retenção e riscos

| Gatilho | Critério de ativação | Pontos |
| --- | --- | ---: |
| NPS detrator | Nota de referência de 0 a 6 | 20 |
| Saque expressivo | Fluxo líquido do mês / patrimônio anterior menor ou igual a −5% | 20 |
| Abandono médio | De 121 a 180 dias sem contato | 15 |
| Conta quase zerada | Patrimônio atual de até R$ 1 mil e anterior superior a R$ 5 mil | 15 |
| Conta sem custódia | Nenhuma posição registrada para o cliente | 15 |
| Queda mensal de AUM | Variação patrimonial mensal, arredondada a quatro casas na forma decimal, menor ou igual a −30% | 10 |
| Concentração por classe | Maior classe representa mais de 70% do patrimônio | 10 |
| NPS neutro | Nota de referência de 7 a 8 | 5 |
| Abandono leve | De 61 a 120 dias sem contato | 5 |
| Baixo Share of Wallet | Participação interna inferior a 30% | 5 |
| Deságio MTM | Renda fixa direta PRE ou IPCA com valor de mercado pelo menos 10% abaixo da curva positiva | 5 |

### Bônus de Defesa

| Combinação | Condição simultânea | Pontos adicionais |
| --- | --- | ---: |
| Insatisfeito sacando | NPS detrator **e** saque expressivo | 15 |
| Esvaziamento e abandono | Conta quase zerada **e** (abandono médio **ou** crítico) | 20 |
| Conta devedora e abandono | Saldo negativo crítico **e** (abandono médio **ou** crítico) | 25 |

## 3. Alertas críticos — atenção independente

| Alerta | Critério de ativação |
| --- | --- |
| Abandono crítico | Mais de 180 dias sem contato |
| NPS detrator | Nota de referência de 0 a 6 |
| Suitability vencido | Indicador de vencimento ativo, data ausente ou mais de 730 dias desde a última atualização |
| Desenquadramento conservador | Perfil Conservador com valor positivo no grupo de ativos de risco definido no SQL (inclui multimercados) |
| Exposição FGC | Soma das posições de renda fixa bancária e isenta por cliente e emissor superior a R$ 250 mil |
| Saldo negativo crítico | Saldo em conta inferior a −R$ 1 mil |

Cada alerta ativo acrescenta uma ocorrência à contagem de críticos; não possui pontuação própria nessa categoria. O NPS detrator também contribui com 20 pontos de Defesa; o abandono crítico e o saldo negativo crítico podem compor bônus de Defesa. A presença de alertas críticos não altera automaticamente o quadrante no Power BI.

## 4. Composição dos scores e exemplo

- **Ataque total** = soma das flags de Ataque × seus respectivos pesos + bônus de Ataque ativos.
- **Defesa total** = soma das flags de Defesa × seus respectivos pesos + bônus de Defesa ativos.
- **Alertas críticos** = soma das seis flags críticas, independentemente dos scores.

Os pesos são critérios heurísticos de priorização definidos no projeto, considerando relevância e possibilidade de atuação. Os bônus reforçam a coexistência de condições; não substituem os pontos individuais.

Exemplo ilustrativo, supondo que não existam outros gatilhos ativos:

| Categoria | Gatilho | Pontos |
| --- | --- | ---: |
| Ataque | Liquidez ociosa | 20 |
| Ataque | Vencimento próximo | 15 |
| Ataque | Sem Open Finance | 5 |
| **Ataque total** | | **40** |
| Defesa | NPS detrator | 20 |
| Defesa | Saque expressivo | 20 |
| Defesa | Bônus: insatisfeito sacando | 15 |
| **Defesa total** | | **55** |

O cliente pertence ao quadrante Prioridade Dupla e apresenta um alerta crítico (NPS detrator). O assessor pode analisar os motivos específicos, em vez de depender apenas do valor numérico do score.

## 5. Aplicação no Power BI

| Quadrante | Ataque | Defesa | Clientes (snapshot oficial) | Finalidade |
| --- | --- | --- | ---: | --- |
| Acompanhamento | < 40 | < 20 | 2.508 | Monitoramento de rotina |
| Crescimento | ≥ 40 | < 20 | 1.429 | Explorar oportunidades |
| Retenção | < 40 | ≥ 20 | 874 | Priorizar sinais de risco |
| Prioridade Dupla | ≥ 40 | ≥ 20 | 189 | Combinar retenção e oportunidades |

Os limites 40 e 20 pertencem à classificação implementada no Power BI. A camada SQL fornece os scores originais e os motivos de abordagem. Na base analítica oficial, 1.860 clientes possuem ao menos um alerta crítico, totalizando 2.185 ocorrências; os scores médios são 30,87 (Ataque) e 11,43 (Defesa).

A visualização por gatilho utiliza clientes distintos. Não se deve somar o AUM de diferentes gatilhos para obter o AUM total, pois o mesmo cliente pode aparecer em diversas categorias.

## 6. Premissas e manutenção

- Data-base patrimonial e cadastral de referência: 30/09/2026. A view de evasão usa a última posição histórica disponível por cliente; sem histórico, as flags desse módulo são tratadas como zero na consolidação. O NPS de referência é a maior nota disponível, não necessariamente a última, e pode incluir respostas posteriores à data-base.
- O Share of Wallet ausente recebe 100% na view de evasão como fallback técnico; isso não demonstra inexistência de patrimônio externo. A variação de AUM é estimada a partir do histórico das posições abertas; o fluxo de NNM foi simulado separadamente.
- Os scores são aditivos e podem superar 100. Não são probabilidades, nem possuem validação preditiva. Os critérios de suitability, FGC, IR e CVM 179 são aproximações de negócio para a simulação, não testes regulatórios completos.
- A regra FGC do CRM agrupa as duas classes citadas por emissor; não verifica todas as condições reais de cobertura. A regra de Fee-Based utiliza o termo como proxy sintética, não como equivalência legal.
- O catálogo de gatilhos usa os pesos como metadados; a origem do cálculo é `vw_crm_score_global`. Qualquer alteração futura de pesos precisaria ser refletida em ambas as views e validada. Nenhuma alteração foi realizada nesta documentação.

[Voltar ao README SQL](README_SQL.md)

## 7. Aplicabilidade em ambientes reais

Embora desenvolvido sobre uma base de dados sintéticos,
o modelo de CRM foi estruturado a partir de regras de
negócio aplicáveis ao mercado financeiro. Sua arquitetura
permite adaptação a bases de dados reais, atualização
periódica dos indicadores e recalibração dos gatilhos,
pesos e critérios de priorização conforme a estratégia
da instituição.

A implementação em produção exigiria integração com
sistemas corporativos, validação das regras, governança
dos dados e adequação aos requisitos regulatórios e
de privacidade.
