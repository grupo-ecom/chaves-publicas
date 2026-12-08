#!/bin/bash
# estacao/prova/conferir.sh · a conferência de referência da prova da estação (JEF-2808), para o portão de cada
# repositório. A mesma cópia mora em grupo-ecom/chaves-publicas (estacao-prova/conferir.sh).
#
#   conferir.sh <dono/repo> <sha da cabeça do PR> < corpo-do-PR.md
#
# Roda dentro do checkout do repositório (o git precisa achar o sha). Do corpo do PR, tira o bloco com a info string
# «estacao-prova»: a 1ª linha (mais o fim de linha) é o dados.json, e o resto, a assinatura. Baixa a chave pública de
# ESTACAO_PROVA_CHAVES (padrão: a URL pública abaixo; um caminho local também vale) e confere a assinatura (namespace
# estacao-prova, principal estacao-build), o repo, a árvore (a <sha>^{tree}), o código 0 e o comando canônico. Sai com 0
# ou 1 e uma linha legível.
set -uo pipefail
CHAVES=${ESTACAO_PROVA_CHAVES:-https://raw.githubusercontent.com/grupo-ecom/chaves-publicas/main/estacao-prova/allowed_signers}
CANONICO="bash scripts/ci/prova-local.sh"
falha() { echo "estacao-prova: falhou: $*"; exit 1; }

[ $# -eq 2 ] || { echo "uso: conferir.sh <dono/repo> <sha da cabeça do PR> < corpo-do-PR" >&2; exit 2; }
repo=$1 sha=$2
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT

# o bloco: da linha da cerca «estacao-prova» à cerca seguinte, sem o CR do corpo que vem do GitHub
tr -d '\r' | awk '/^```estacao-prova[[:space:]]*$/ { dentro = 1; next } dentro && /^```[[:space:]]*$/ { exit } dentro { print }' > "$t/bloco"
[ -s "$t/bloco" ] || falha "o corpo do PR não tem o bloco estacao-prova (gere com: estacao run --prova . -- $CANONICO)"
head -n 1 "$t/bloco" > "$t/dados.json"
tail -n +2 "$t/bloco" > "$t/dados.json.sig"
grep -q -- "-----BEGIN SSH SIGNATURE-----" "$t/dados.json.sig" || falha "o bloco não tem a assinatura depois da linha dos dados"

if [[ "$CHAVES" == https://* ]]; then
  curl -fsSL --max-time 20 -o "$t/allowed_signers" "$CHAVES" || falha "não baixei a chave pública ($CHAVES)"
else
  cp "$CHAVES" "$t/allowed_signers" 2>/dev/null || falha "não li a chave pública ($CHAVES)"
fi
ssh-keygen -Y verify -f "$t/allowed_signers" -I estacao-build -n estacao-prova -s "$t/dados.json.sig" < "$t/dados.json" >/dev/null 2>&1 \
  || falha "a assinatura não confere com a chave pública da estação"

arvore=$(git rev-parse --verify --quiet "$sha^{tree}") || falha "o sha $sha não está neste checkout"
python3 -I - "$t/dados.json" "$repo" "$arvore" "$CANONICO" <<'PY' || exit 1
import json, sys
arq, repo, arvore, canonico = sys.argv[1:]
try:
    d = json.load(open(arq, encoding="utf-8"))
except ValueError:
    print("estacao-prova: falhou: os dados não são JSON"); sys.exit(1)
erros = []
if d.get("repo") != repo:
    erros.append(f"o repo é {d.get('repo')!r}, e o PR é de {repo!r}")
if d.get("arvore") != arvore:
    erros.append(f"a árvore assinada ({str(d.get('arvore'))[:12]}) não é a da cabeça do PR ({arvore[:12]}): gere a prova de novo depois do último push")
if type(d.get("codigo")) is not int or d.get("codigo") != 0:
    erros.append(f"o código é {d.get('codigo')!r}, e não 0")
if d.get("comando") != canonico:
    erros.append(f"o comando não é o canônico ({canonico})")
if erros:
    print("estacao-prova: falhou: " + "; ".join(erros)); sys.exit(1)
print(f"estacao-prova: ok: a estação assinou às {d.get('hora')} o teste local da árvore {arvore[:12]} de {repo}")
PY
