# chaves-publicas

Chaves **públicas** que o CI dos repositórios do grupo-ecom lê sem token. Nada secreto mora aqui.

- `estacao-prova/allowed_signers`: a chave pública da estação (VM 410, `estacao-build`) que assina a prova do teste local
  (`estacao run --prova`, namespace `estacao-prova`, JEF-2808). A fonte é `estacao/prova/allowed_signers` do tynk-infra;
  quando a chave da estação for refeita, as duas mudam juntas.
  URL para o CI: `https://raw.githubusercontent.com/grupo-ecom/chaves-publicas/main/estacao-prova/allowed_signers`
- `estacao-prova/conferir.sh`: a conferência de referência para o portão do PR. Ela é a mesma cópia de
  `estacao/prova/conferir.sh` do tynk-infra, e as duas mudam juntas. Dentro do checkout do repositório:
  `bash conferir.sh <dono/repo> <sha da cabeça do PR> < corpo-do-PR` tira do corpo o bloco `estacao-prova`, baixa a
  chave da URL acima e confere a assinatura, o repo, a árvore (`<sha>^{tree}`), o código 0 e o comando canônico; sai com
  0 ou 1 e uma linha legível.
