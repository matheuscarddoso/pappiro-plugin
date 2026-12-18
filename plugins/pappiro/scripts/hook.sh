#!/bin/sh
# Pappiro: avisa o hub do evento do hook e imprime a resposta, que traz o contexto do
# time em hookSpecificOutput.additionalContext.
#
# Do JSON que o Claude Code manda no stdin, só saem três campos: o nome do evento, o id
# da sessão e a origem. O texto do prompt e o resto ficam na máquina.
#
# Regras: nunca atrapalhar o prompt. Sem token, sem curl, hub fora do ar ou lento:
# sai em silêncio com código 0.

token="${CLAUDE_PLUGIN_OPTION_API_TOKEN:-${PAPPIRO_TOKEN:-}}"
hub="${CLAUDE_PLUGIN_OPTION_HUB_URL:-${PAPPIRO_HUB_URL:-https://pappiro.ocardoso.com}}"
hub="${hub%/}"

[ -n "$token" ] || { cat >/dev/null; exit 0; }
command -v curl >/dev/null 2>&1 || { cat >/dev/null; exit 0; }

# Lê um campo de texto simples do JSON. Aspas dentro de strings chegam escapadas (\"),
# então o texto do prompt não consegue imitar um campo. Só passam [A-Za-z0-9_-].
input=$(cat)
field() {
  printf '%s' "$input" | tr '\n' ' ' | sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([A-Za-z0-9_-]*\)\".*/\1/p" | head -n 1
}
event=$(field hook_event_name)
case "$event" in SessionStart|UserPromptSubmit) ;; *) exit 0 ;; esac
session=$(field session_id | cut -c1-100)
source=$(field source | cut -c1-40)
body=$(printf '{"hook_event_name":"%s","session_id":"%s","source":"%s"}' "$event" "$session" "$source")

[ -n "${CLAUDE_PROJECT_DIR:-}" ] && cd "$CLAUDE_PROJECT_DIR" 2>/dev/null

# Remote do git sem credencial embutida (https://user:token@host/... vira https://host/...).
repo=$(git remote get-url origin 2>/dev/null | sed -E 's#^([a-zA-Z][a-zA-Z0-9+.-]*://)[^/@]*@#\1#' | head -n 1)

# O token vai num arquivo de cabeçalho (permissão 600), não na linha de comando,
# para não aparecer na lista de processos da máquina.
umask 077
headers=$(mktemp 2>/dev/null) || { cat >/dev/null; exit 0; }
trap 'rm -f "$headers"' EXIT INT TERM
printf 'Authorization: Bearer %s\nX-Pappiro-Repo: %s\nContent-Type: application/json\n' "$token" "$repo" >"$headers"

curl -fsS --max-time 6 --connect-timeout 3 -X POST "$hub/api/hook" -H "@$headers" --data-binary "$body" 2>/dev/null
exit 0
