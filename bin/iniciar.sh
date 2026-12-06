#!/data/data/com.termux/files/usr/bin/bash
# iniciar.sh — liga o OpenCode Web no celular.
# O que faz: trava a tela acesa, sobe o OpenCode na porta 4096 (só no celular)
# e abre o acesso privado. Não expõe nada sem senha.

# Pasta persistente: logs, PID e URL ficam aqui, não somem ao reiniciar.
BASE="$HOME/.local/share/opencode-termux"
mkdir -p "$BASE/logs"
LOG="$BASE/logs/opencode-web.log"
PID="$BASE/opencode-web.pid"

# Se já estiver rodando, avisa e não liga de novo.
if [ -f "$PID" ] && kill -0 "$(cat "$PID")" 2>/dev/null; then
  echo "Já está rodando. Rode: opencode-termux status"
  exit 0
fi

# Trava a tela acesa para o Android não matar o serviço no meio.
termux-wake-lock 2>/dev/null || true

echo "Ligando o OpenCode..."
# Sobe o OpenCode dentro do Ubuntu, em segundo plano, guardando o log.
proot-distro login ubuntu --shared-tmp -- bash -c 'opencode web --port 4096 --hostname 127.0.0.1' >>"$LOG" 2>&1 &
echo $! > "$PID"

# Espera até 20 segundos o serviço responder.
for i in $(seq 1 20); do
  if curl -s -o /dev/null http://127.0.0.1:4096/ 2>/dev/null; then
    break
  fi
  sleep 1
done

# Acesso privado primeiro: Tailscale só deixa entrar os seus aparelhos.
if command -v tailscale >/dev/null 2>&1 && tailscale status >/dev/null 2>&1; then
  tailscale serve --bg 4096 2>/dev/null || true
  echo "Pronto. Acesso privado pelo Tailscale."
  echo "Rode: opencode-termux status"
  exit 0
fi

# Plano B: túnel do Cloudflare. A URL muda toda vez e é pública,
# por isso SÓ use com senha no OpenCode Web. Veja security/checklist.md.
echo "Tailscale não estava ligado. Subindo o túnel do Cloudflare..."
echo "ATENÇÃO: esta URL é pública. Use só com senha. Veja security/checklist.md"
if ! command -v cloudflared >/dev/null 2>&1; then
  echo "cloudflared não encontrado. Rode bash install.sh de novo."
  exit 1
fi
cloudflared tunnel --url http://127.0.0.1:4096 >>"$LOG" 2>&1 &
echo "Pronto. A URL está no log. Rode: opencode-termux status"
