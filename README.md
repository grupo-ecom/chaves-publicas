# chaves-publicas

Chaves **públicas** que o CI dos repositórios do grupo-ecom lê sem token. Nada secreto mora aqui.

- `estacao-prova/allowed_signers`: as chaves públicas das estações que assinam a prova do teste local
  (`estacao run --prova`, namespace `estacao-prova`, JEF-2808), uma linha por estação, todas com o principal
  `estacao-build`: a VM 410 (`estacao-build`, pve2) e, desde 14/12/2026, a VM 420 (`estacao-build-2`, pve3, TYN-6056).
  A fonte é `estacao/prova/allowed_signers` do tynk-infra; quando a chave de uma estação for refeita, as duas mudam juntas.
  URL para o CI: `https://raw.githubusercontent.com/grupo-ecom/chaves-publicas/main/estacao-prova/allowed_signers`
- `estacao-prova/conferir.sh`: a conferência de referência para o portão do PR. Ela é a mesma cópia de
  `estacao/prova/conferir.sh` do tynk-infra, e as duas mudam juntas. Dentro do checkout do repositório:
  `bash conferir.sh <dono/repo> <sha da cabeça do PR> < corpo-do-PR` tira do corpo o bloco `estacao-prova`, baixa a
  chave da URL acima e confere a assinatura, o repo, a árvore (`<sha>^{tree}`), o código 0 e o comando canônico; sai com
  0 ou 1 e uma linha legível.
