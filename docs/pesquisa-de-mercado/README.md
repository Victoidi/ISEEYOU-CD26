# Pesquisa de mercado — I SEE YOU

Pesquisa feita por formulário em setembro de 2026, com **95 respostas**, para validar o interesse no aplicativo e as funcionalidades.

| Arquivo | Conteúdo |
|---|---|
| `Pesquisa-de-Mercado-respostas-anonimizadas.xlsx` | Planilha de respostas do formulário |
| `medallion/raw_pesquisa_iseeyou_anonimizada.csv` | Camada bruta (bronze): respostas como vieram do formulário |
| `medallion/view_pesquisa_iseeyou_fatores_bem_estar.csv` | Camada tratada: fatores que mais afetam o bem-estar (respostas e %) |
| `medallion/view_pesquisa_iseeyou_funcionalidades_bem_estar.csv` | Camada tratada: funcionalidades consideradas mais úteis (respostas e %) |

**Anonimização:** a coluna "Endereço de e-mail" foi removida da planilha e do CSV antes da publicação. As demais respostas não identificam os participantes.

O arquivo Power BI da arquitetura medallion (`medalion_pesquisa_iseeyou.pbix`) não foi incluído porque guarda internamente os dados brutos, com os e-mails.
