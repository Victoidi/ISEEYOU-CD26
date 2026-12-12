# I SEE YOU

Repositório do **I SEE YOU**, solução de monitoramento de bem-estar emocional desenvolvida como Trabalho de Conclusão de Curso do **Curso Técnico em Ciência de Dados 2026** (CEDUP Timbó).

Aqui ficam a documentação acadêmica, a modelagem e o dicionário de dados, os scripts do banco, a pesquisa de mercado e os dashboards da solução.

**Equipe:** Heitor, Janaína, Ketlyn e Víctor.

---

## Estrutura

```text
ISEEYOU-CD26/
├── database/                     banco de dados DB_I_SEE_YOU (SQL Server 2019+)
│   ├── ddl/                      criação do banco, 47 tabelas, constraints e índices
│   ├── dml/                      carga fictícia (4 partes) + validação pós-carga
│   ├── dql/                      script consolidado de views
│   ├── objetos/                  script único com todas as funções, views, procedures e triggers
│   ├── functions/ views/ procedures/ triggers/
│   └── README_database.md        detalhes de cada objeto e ordem de execução
└── docs/
    ├── academico/                documentação acadêmica oficial (.docx)
    ├── diagramas/                DER V14 (versão definitiva) e histórico V10 → V13
    ├── dicionario-de-dados/      dicionário de dados de todas as tabelas (.xlsx)
    ├── pesquisa-de-mercado/      respostas da pesquisa (anonimizadas) e camadas da arquitetura medallion
    └── dashboards/               dashboard de insights em Power BI (.pbix) e exportação em PDF
```

## Por onde começar

| Quero... | Abra |
|---|---|
| Entender o projeto | [`docs/academico/`](docs/academico/) |
| Ver o modelo de dados | [`docs/diagramas/DER_modelo_dados_I-See-You.pdf`](docs/diagramas/DER_modelo_dados_I-See-You.pdf) e o [dicionário de dados](docs/dicionario-de-dados/) |
| Subir o banco | [`database/README_database.md`](database/README_database.md) |
| Ver os insights | [`docs/dashboards/insights_DQL-solucao.pdf`](docs/dashboards/insights_DQL-solucao.pdf) |
| Ver a pesquisa de mercado | [`docs/pesquisa-de-mercado/`](docs/pesquisa-de-mercado/) |

## Subir o banco (resumo)

```bash
sqlcmd -S localhost -E -i database/ddl/script_DDL-iseeyou.sql
sqlcmd -S localhost -E -i database/dml/script_DML-popula_iseeyou_parte1de4.sql
# ... partes 2, 3 e 4
sqlcmd -S localhost -E -i database/dml/ZZZ_VALIDACAO.sql
sqlcmd -S localhost -E -i database/objetos/script_objetos_iseeyou.sql
```

Requer **SQL Server 2019 ou superior** (collation UTF-8).

## Dados e LGPD

- A carga do banco é **inteiramente fictícia** (~777 mil linhas, 1.008 usuários), gerada por script.
- As respostas da pesquisa de mercado foram publicadas **sem a coluna de e-mail** dos participantes.
- As análises mostram associações (por exemplo, sono × estresse), **não diagnóstico**.
