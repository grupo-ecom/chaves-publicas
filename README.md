# chaves-publicas

Chaves **públicas** que o CI dos repositórios do grupo-ecom lê sem token. Nada secreto mora aqui.

- `estacao-prova/allowed_signers`: a chave pública da estação (VM 410, `estacao-build`) que assina a prova do teste local
  (`estacao run --prova`, namespace `estacao-prova`, JEF-2808). A fonte é `estacao/prova/allowed_signers` do tynk-infra;
  quando a chave da estação for refeita, as duas mudam juntas.
  URL para o CI: `https://raw.githubusercontent.com/grupo-ecom/chaves-publicas/main/estacao-prova/allowed_signers`
