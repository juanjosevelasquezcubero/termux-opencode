#!/data/data/com.termux/files/usr/bin/bash
# status.sh — mostra se está rodando, a URL e as últimas linhas do log.
# Só lê, não muda nada.

BASE="$HOME/.local/share/opencode-termux"
LOG="$BASE/logs/opencode-web.log"
PID="$BASE/opencode-web.pid"

echo "== Status do OpenCode =="
# Checa o PID: o processo ainda existe?
if [ -f "$PID" ] && kill -0 "$(cat "$PID")" 2>/dev/null; then
  echo "Rodando (PID $(cat "$PID"))."
else
  echo "Parado."
fi

# Checa a porta: o serviço responde?
if curl -s -o /dev/null http://127.0.0.1:4096/ 2>/dev/null; then
  echo "Porta 4096: respondendo."
else
  echo "Porta 4096: sem resposta."
fi

# Mostra a URL do túnel, se houver uma no log.
if [ -f "$LOG" ]; then
  echo "URL do túnel (se houver):"
  grep -o "https://[^ ]*trycloudflare.com[^ ]*" "$LOG" | tail -1 || echo "  nenhuma URL no log."
  echo ""
  echo "Últimas 15 linhas do log:"
  tail -15 "$LOG"
else
  echo "Sem log ainda. Rode: opencode-termux iniciar"
fi
