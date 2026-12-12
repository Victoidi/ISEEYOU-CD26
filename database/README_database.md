# I SEE YOU — Banco de dados

Scripts T-SQL do banco **`DB_I_SEE_YOU`**, a camada de dados do I SEE YOU (TCC do Técnico em Ciência de Dados 2026 — CEDUP Timbó).

O modelo segue o **DER V14** (disponível em [`docs/diagramas/`](../docs/diagramas/)) e cobre monitoramento emocional, sono, memórias afetivas, eventos, gamificação, comunidade anônima, guardiões, assinaturas e LGPD.

| Item | Valor |
|---|---|
| SGBD | Microsoft SQL Server **2019 ou superior** |
| Banco | `DB_I_SEE_YOU` (collation `Latin1_General_100_CI_AS_SC_UTF8`) |
| Schema | `dbo` |
| Tabelas | 47 (prefixo `TB_SY_`) |
| Carga de teste | ~777 mil linhas fictícias (1.008 usuários) |

> O SQL Server 2019+ é obrigatório por causa da collation UTF-8. O DDL verifica a versão e aborta se ela for menor.

---

## Estrutura

```text
database/
├── ddl/          criação do banco, tabelas, constraints e índices
├── dml/          carga de dados fictícios (4 partes) + validação pós-carga
├── dql/          script consolidado de views de consulta
├── objetos/      script único com TODOS os objetos programáveis
├── functions/    funções escalares (FN_SY_*)
├── views/        views do app e do dashboard (vw_*)
├── procedures/   stored procedures (SP_SY_*)
└── triggers/     triggers de regra de negócio (TR_SY_*)
```

### `ddl/`
- **`script_DDL-iseeyou.sql`** — cria o banco `DB_I_SEE_YOU`, as 47 tabelas, PKs, FKs, UNIQUEs, CHECKs, DEFAULTs e índices em uma única transação. Colunas sensíveis (nome, e-mail, senha, data de nascimento, dados do responsável) usam **Dynamic Data Masking**.

### `dml/`
Carga gerada por `gerador/gerar.py` (seed `20261118`). Cada bloco de tabela é atômico: se falhar, nada dele é gravado e dá para rodar só aquele bloco de novo.

| Arquivo | Cargas | Conteúdo principal |
|---|---|---|
| `script_DML-popula_iseeyou_parte1de4.sql` | 01–23 | Catálogos (planos, humores, gatilhos, missões, mundos, prêmios, áudios), usuários, responsáveis, termos LGPD, dispositivos, log de acesso |
| `script_DML-popula_iseeyou_parte2de4.sql` | 24–26 | Registros de sono e de humor |
| `script_DML-popula_iseeyou_parte3de4.sql` | 27–38 | Estresse e gatilhos, eventos, pontos, missões, conquistas, mundos, memórias, resgates, log de sequência (parte 1) |
| `script_DML-popula_iseeyou_parte4de4.sql` | 39–50 | Log de sequência (parte 2), comunidade (publicações, reações, denúncias, bloqueios), guardiões, assinaturas |

Os arquivos são grandes (5 a 21 MB). Prefira rodar pelo `sqlcmd` em vez de abrir no SSMS.

- **`ZZZ_VALIDACAO.sql`** — validação pós-carga, para rodar depois da parte 4. Confere a quantidade de linhas de cada tabela contra o esperado e as regras de negócio. O resultado esperado é **0 violações** em todas as linhas.

### `functions/`
| Função | Retorno | O que faz |
|---|---|---|
| `FN_SY_IDADE(@dt_nascimento)` | `INT` | Idade em anos completos |
| `FN_SY_EH_MENOR(@id_usuario)` | `BIT` | 1 = menor de idade, 0 = maior, `NULL` = usuário não existe. Depende de `FN_SY_IDADE` |
| `FN_SY_CAL_PERIODO(@dt_inicio, @dt_fim)` | `DECIMAL(10,2)` | Horas entre duas datas (usada para a duração do sono) |
| `FN_SY_SALDO_PONTOS(@usuario)` | `INT` | Saldo de pontos: créditos (`C`) menos débitos (`D`) |

### `views/`
| View | O que entrega | Depende de |
|---|---|---|
| `vw_info_usuario` | Usuário e o mundo mais avançado que ele desbloqueou | — |
| `vw_mundo_usuario` | Mundo atual, pontos acumulados e pontos para o próximo nível | `vw_info_usuario` |
| `vw_missoes_usuario` | Todas as missões por usuário ativo, com status e saldo de pontos | `FN_SY_SALDO_PONTOS` |
| `vw_eventos_usuario` | Agenda de eventos com data, hora e dia da semana | — |
| `vw_estresse_semanal` | Pico diário de estresse, agrupado por semana | — |
| `vw_sono_semanal` | Horas dormidas, despertares e qualidade média por dia | `FN_SY_CAL_PERIODO` |
| `vw_correlacao_sono_estresse` | Pico de estresse × horas dormidas no mesmo dia | `vw_estresse_semanal`, `vw_sono_semanal` |

**Views do dashboard** (alimentam o Power BI em [`docs/dashboards/`](../docs/dashboards/)):

| View | O que entrega |
|---|---|
| `vw_dash_humor_diario` | Por usuário e dia: registros, intensidade média/máxima e humor predominante |
| `vw_dash_humor_distribuicao_mensal` | Frequência e % de cada humor no mês |
| `vw_dash_humor_mapa_calor` | Mapa de calor do humor (dia da semana × período do dia), janela móvel recente |
| `vw_dash_gatilho_mensal` | Ocorrências de cada gatilho de estresse no mês, nível médio e ranking |
| `vw_dash_bem_estar_diario` | Visão diária consolidada de humor, estresse e sono |
| `vw_dash_resumo_semanal` | KPIs da semana e variação em relação à semana anterior |
| `vw_dash_pontos_extrato_mensal` | Créditos por origem, débitos e saldo acumulado mês a mês |
| `vw_dash_gamificacao_resumo` | Progresso geral de gamificação por usuário ativo |
| `vw_dash_agenda_semanal` | Eventos por semana: total, concluídos, % de conclusão e vencidos |
| `vw_dash_comunidade_autor` | Publicações ativas do autor por mês e reações recebidas |

As views convertem datas de UTC para o horário de Brasília (`DATEADD(HOUR, -3, ...)`).

### `dql/`
- **`script_DQL-consulta_iseeyou.sql`** — script consolidado com 15 views (7 do app + 8 do dashboard).

### `objetos/`
- **`script_objetos_iseeyou.sql`** — script único com **todos** os objetos programáveis na ordem certa: 4 funções, 17 views (7 do app + 10 do dashboard), 3 procedures e 3 triggers. Usa `CREATE OR ALTER`, então pode ser executado de novo sem erro. É o jeito mais simples de criar tudo depois da carga.

### `procedures/`
| Procedure | O que faz |
|---|---|
| `SP_SY_CONVITE_CRIAR` | Cria um convite de guardião pendente para um usuário ativo |
| `SP_SY_INICIAR_MISSAO` | Inicia uma missão para o usuário, se ainda não foi iniciada |
| `SP_SY_DESBLOQUEAR_USUARIO` | Encerra um bloqueio preenchendo `dt_fim`, sem apagar o histórico |

### `triggers/`
| Trigger | Tabela | O que faz |
|---|---|---|
| `TR_SY_USUARIO_INICIALIZA` | `TB_SY_USUARIO` | Cria a sequência zerada do novo usuário |
| `TR_SY_USUARIO_SOFT_DELETE` | `TB_SY_USUARIO` | Troca o `DELETE` por exclusão lógica (`dt_exclusao`) |
| `TR_SY_SEQUENCIA_LOG_STATUS` | `TB_SY_SEQUENCIA` | Grava o valor anterior e o novo da sequência no log |

---

## Ordem de execução

1. `ddl/script_DDL-iseeyou.sql`
2. `dml/` partes **1 → 2 → 3 → 4**, nessa ordem
3. `dml/ZZZ_VALIDACAO.sql` (opcional, confere a carga)
4. **Objetos:** rode `objetos/script_objetos_iseeyou.sql` **ou**, arquivo por arquivo:
   1. `functions/`: `FN_SY_IDADE` → `FN_SY_EH_MENOR` → `FN_SY_CAL_PERIODO` → `FN_SY_SALDO_PONTOS`
   2. `views/`: `vw_info_usuario` antes de `vw_mundo_usuario`; `vw_estresse_semanal` e `vw_sono_semanal` antes de `vw_correlacao_sono_estresse`; as demais em qualquer ordem
   3. `procedures/`
   4. `triggers/` (**sempre depois da carga**)

Exemplo com `sqlcmd`:

```bash
sqlcmd -S localhost -E -i ddl/script_DDL-iseeyou.sql
sqlcmd -S localhost -E -i dml/script_DML-popula_iseeyou_parte1de4.sql
# ... partes 2, 3 e 4
sqlcmd -S localhost -E -i dml/ZZZ_VALIDACAO.sql
sqlcmd -S localhost -E -i objetos/script_objetos_iseeyou.sql
```

> **Por que os triggers ficam por último:** a carga já insere as sequências dos usuários. Com `TR_SY_USUARIO_INICIALIZA` ativo, cada usuário ganharia uma segunda sequência e a carga quebraria na constraint UNIQUE.

---

## Convenção de nomes

| Objeto | Padrão |
|---|---|
| Tabela | `TB_SY_NOME` (associativas: `TB_SY_A_...`) |
| Primary key | `PK_NOME_TABELA` |
| Foreign key | `FK_TABELA_ORIGEM_TABELA_DESTINO` (associativas: `PF_...`) |
| Unique / Check / Default | `UN_...` / `CK_...` / `DF_...` |
| Índice não único | `IX_TABELA_COLUNA(S)` |
| Função / Procedure / Trigger / View | `FN_SY_` / `SP_SY_` / `TR_SY_` / `vw_` |

Todas as FKs usam `NO ACTION`.

---

## Pontos de atenção

- O índice `IX_MOVIMENTACAO_PONTOS_USUARIO` (criado junto com `FN_SY_SALDO_PONTOS`) se sobrepõe em parte ao `IX_MOVIMENTACAO_PONTOS_ID_USUARIO_DT_REGISTRO`, que já existe no DDL. Ele foi mantido porque cobre o cálculo do saldo sem ir à tabela, mas pode ser removido se o espaço for problema.
- A conversão de fuso usa `-3` horas fixas (Brasília, sem horário de verão).
- O script `dql/` tem 15 views; as views `vw_dash_agenda_semanal` e `vw_dash_comunidade_autor` estão só em `views/` e em `objetos/`.

---

## Dados e LGPD

- Toda a carga é **fictícia**, gerada por script. Não suba dados reais de usuários para este repositório.
- O DDL aplica máscara dinâmica nas colunas sensíveis. Um usuário sem permissão `UNMASK` vê os dados mascarados.
- As análises das views mostram associações (por exemplo, sono × estresse), não relações de causa e efeito, e **não são diagnóstico**.
