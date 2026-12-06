#!/data/data/com.termux/files/usr/bin/bash
# parar.sh — desliga o OpenCode com calma.
# Mata o processo pelo PID guardado, espera ele sair, e só força se precisar.

BASE="$HOME/.local/share/opencode-termux"
PID="$BASE/opencode-web.pid"

# Se não há PID, não há nada para desligar.
if [ ! -f "$PID" ]; then
  echo "Já estava parado."
  exit 0
fi

PID_NUM="$(cat "$PID")"
echo "Desligando..."
# Pede para sair com calma.
kill "$PID_NUM" 2>/dev/null || true
# Espera até 10 segundos.
for i in $(seq 1 10); do
  kill -0 "$PID_NUM" 2>/dev/null || break
  sleep 1
done
# Se ainda estiver vivo, força.
kill -9 "$PID_NUM" 2>/dev/null || true
# Limpa o PID e solta a trava de tela.
rm -f "$PID"
termux-wake-unlock 2>/dev/null || true
echo "Parado. Rode: opencode-termux status para confirmar."
