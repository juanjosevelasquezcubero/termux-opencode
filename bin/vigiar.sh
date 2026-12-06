#!/data/data/com.termux/files/usr/bin/bash
# vigiar.sh — reinicia o OpenCode sozinho se ele cair.
# Uso: bash bin/vigiar.sh
# Testa a porta 4096 a cada 5 minutos. Se falhar 2 vezes seguidas,
# para e liga de novo, e avisa por ntfy se o tópico estiver configurado.

BASE="$HOME/.local/share/opencode-termux"
PROJETO="$(cd "$(dirname "$0")/.." && pwd)"
FALHAS=0

# Avisa por ntfy, se o tópico estiver no .env. Sem tópico, só escreve no log.
avisar() {
  # Lê o tópico do .env sem mostrar o valor na tela.
  TOPICO="$(grep '^NTFY_TOPIC=' "$PROJETO/.env" 2>/dev/null | cut -d= -f2)"
  if [ -n "$TOPICO" ]; then
    curl -s -d "$1" "https://ntfy.sh/$TOPICO" >/dev/null 2>&1 || true
  fi
  echo "$(date '+%F %T') $1" >> "$BASE/logs/vigia.log"
}

echo "Vigia ligado. Testando a cada 5 minutos. Para parar, feche este terminal."
while true; do
  sleep 300  # espera 5 minutos
  if curl -s --fail http://127.0.0.1:4096/ >/dev/null 2>&1; then
    FALHAS=0  # voltou a responder, zera o contador
  else
    FALHAS=$((FALHAS + 1))
    if [ "$FALHAS" -ge 2 ]; then
      avisar "OpenCode caiu. Reiniciando..."
      bash "$PROJETO/bin/parar.sh" >/dev/null 2>&1 || true
      bash "$PROJETO/bin/iniciar.sh" >/dev/null 2>&1 || true
      avisar "OpenCode reiniciado."
      FALHAS=0
    fi
  fi
done
