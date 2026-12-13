#!/usr/bin/env bash
# Portão objetivo do gatekeeper: sai com 0 só se tudo passar.
# Uso: scripts/gate.sh [branch base]   (padrão: <develop>)
set -u
BASE="${1:-<develop>}"
fail=0

check() { # check <nome> <comando...>
  echo "== $1"; shift
  "$@" || { echo "FALHOU: $*"; fail=1; }
}

check testes     <comando de testes>
check tipos      <comando de checagem de tipos>
check migrations <comando que falha se houver migration pendente>

# Arquivos tocados desde a base (commitados, alterados e novos), inteiros:
# o que estiver fora do padrão num arquivo tocado também precisa ser corrigido.
echo "== padrões nos arquivos tocados"
mb=$(git merge-base "$BASE" HEAD) || { echo "FALHOU: base $BASE não encontrada"; exit 1; }
PAT='\.(skip|only)\(|@ts-ignore|@ts-nocheck|:[[:space:]]*any\b|\bas any\b|<any>|\bany\[\]'
files=$({ git diff --name-only --diff-filter=d "$mb"; git ls-files --others --exclude-standard; } \
  | grep -E '<extensões do código, ex.: \.(ts|tsx|vue)$>' | sort -u)
if [ -n "$files" ]; then
  hits=$(printf '%s\n' "$files" | tr '\n' '\0' | xargs -0 grep -nE "$PAT")
  [ -n "$hits" ] && { echo "$hits"; echo "FALHOU: skip/only, ts-ignore ou any"; fail=1; }
fi

[ "$fail" = 0 ] && echo "PORTÃO OK" || echo "PORTÃO FALHOU"
exit "$fail"
