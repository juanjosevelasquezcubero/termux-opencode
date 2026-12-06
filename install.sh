#!/data/data/com.termux/files/usr/bin/bash
# install.sh — instalação em 1 comando, faz tudo sozinho.
# Uso: copie e cole UM comando no Termux (veja o README) e espere.
# Pode rodar de novo: ele só completa o que falta, não quebra nada.
# Mensagens curtas em português. No final, mostra SÓ o que precisa de você,
# em um só lugar. Nada de abrir vários apps ou sites no meio.

set -e  # se um passo falhar, para e mostra o erro, em vez de continuar quebrado

# --- 1. Onde estamos: pastas do projeto e pastas que não somem ---
# $PREFIX é a pasta do Termux. Logs e PIDs ficam fora dela, numa pasta
# persistente, para não sumir quando o Termux reinicia.
PROJETO="$(cd "$(dirname "$0")" && pwd)"   # pasta deste projeto
BASE="$HOME/.local/share/opencode-termux"  # pasta persistente (logs, pid, url)
mkdir -p "$BASE/logs"                      # cria a pasta de logs se não existir

echo "== Instalando OpenCode no Termux =="
echo "Tudo automático. Não feche o Termux até o final."

# --- 2. Ferramentas básicas do Termux ---
echo "[1/7] Atualizando o Termux e instalando ferramentas básicas..."
pkg update -y -o Dpkg::Options::="--force-confold" >/dev/null 2>&1 || pkg update -y
pkg install -y git curl wget proot-distro openssh termux-api 2>/dev/null || pkg install -y git curl wget proot-distro openssh
echo "      pronto."

# --- 3. Ubuntu dentro do Termux (proot) ---
# O OpenCode precisa de glibc. O Termux usa bionic, então usamos Ubuntu via proot.
echo "[2/7] Preparando o Ubuntu (só na primeira vez, demora um pouco)..."
if proot-distro list 2>/dev/null | grep -qi "ubuntu.*installed"; then
  echo "      Ubuntu já estava instalado. Pulando."
else
  # Se já estiver instalado e o comando reclamar, não para a instalação.
  proot-distro install ubuntu || echo "      Ubuntu já estava instalado (ou avise se der erro)."
fi
echo "      pronto."

# --- 4. Node.js e OpenCode dentro do Ubuntu ---
echo "[3/7] Instalando Node.js e OpenCode dentro do Ubuntu..."
proot-distro login ubuntu --shared-tmp -- bash -c '
  set -e
  if ! command -v node >/dev/null 2>&1; then
    apt-get update -qq
    apt-get install -y -qq nodejs npm curl ca-certificates
  fi
  if ! command -v opencode >/dev/null 2>&1; then
    npm install -g opencode-ai
  fi
  node -v
  opencode --version
'
echo "      pronto."

# --- 5. Cloudflared (túnel) e Tailscale (acesso privado) ---
# O túnel efêmero do Cloudflare é o plano B. O recomendado é o Tailscale,
# que só deixa entrar os seus aparelhos. Instalamos os dois, você escolhe depois.
echo "[4/7] Instalando túnel (Cloudflare) e acesso privado (Tailscale)..."
if ! command -v cloudflared >/dev/null 2>&1; then
  pkg install -y cloudflared 2>/dev/null || echo "      cloudflared não instalou agora; o iniciar.sh tenta de novo."
fi
if ! command -v tailscale >/dev/null 2>&1; then
  pkg install -y tailscale 2>/dev/null || echo "      tailscale não instalou agora; veja o final desta instalação."
fi
echo "      pronto."

# --- 6. Pastas, proteção e comando do dia a dia ---
echo "[5/7] Criando pastas, proteção e o comando do dia a dia..."
mkdir -p "$HOME/.config/opencode"
# Se já existe uma config antiga, guarda uma cópia antes de ligar com a nossa.
if [ -e "$HOME/.config/opencode" ] && [ ! -L "$HOME/.config/opencode" ]; then
  cp -r "$HOME/.config/opencode" "$BASE/config-backup-$(date +%F)" 2>/dev/null || true
fi
# Liga a config do projeto na config do sistema, sem apagar nada.
ln -sfn "$PROJETO/.config/opencode" "$HOME/.config/opencode"
# O comando curto: depois desta instalação, basta digitar opencode-termux.
mkdir -p "$PREFIX/bin" "$PREFIX/security"
cp "$PROJETO/bin/opencode-termux" "$PREFIX/bin/opencode-termux"
# Os comandos (iniciar, parar, status...) e a verificação moram junto
# do comando curto, senão o opencode-termux não os encontra.
cp "$PROJETO/bin/"*.sh "$PREFIX/bin/"
cp "$PROJETO/security/verificar.sh" "$PREFIX/security/verificar.sh"
chmod +x "$PREFIX/bin/opencode-termux" "$PREFIX/bin/"*.sh "$PREFIX/security/verificar.sh" "$PROJETO/bin/"*.sh "$PROJETO/security/verificar.sh"
echo "      pronto."

# --- 7. Proteção contra vazar segredo ---
echo "[6/7] Ativando a proteção contra vazar segredo..."
# Se o .gitignore não existir no projeto, o instalador não inventa nada:
# ele só avisa. O .gitignore já vem neste projeto, pronto.
if [ ! -f "$PROJETO/.gitignore" ]; then
  echo "      AVISO: .gitignore não encontrado. Não faça commit até resolver."
else
  echo "      .gitignore pronto: .env nunca vai para o GitHub."
fi
# Cria um .env vazio no celular, SÓ no celular, se ainda não existir.
# Ele nunca é copiado para o GitHub por causa do .gitignore.
if [ ! -f "$PROJETO/.env" ]; then
  cp "$PROJETO/.env.example" "$PROJETO/.env"
fi
echo "      pronto."

# --- 8. Teste rápido: tudo instalado? ---
echo "[7/7] Testando se tudo foi instalado..."
proot-distro login ubuntu --shared-tmp -- bash -c 'command -v node && command -v opencode' >/dev/null
# O comando do dia a dia também tem que funcionar, não só existir.
"$PREFIX/bin/opencode-termux" ajuda >/dev/null
echo "      pronto."

# --- Final: SÓ o que precisa de você, em um só lugar ---
# Regra: nada aqui pede para abrir outro app ou site, exceto a chave da IA,
# que só o provedor pode criar. E mesmo ela tem o comando exato de volta.
echo ""
echo "== Pronto! =="
echo "Para ligar, digite no Termux:"
echo "  opencode-termux iniciar"
echo ""
echo "O que ainda precisa de você (só isto, nada mais):"
echo "  1. Colocar a chave da IA, no próprio Termux:"
echo "     opencode"
echo "     Depois digite: /connect nvidia"
echo "     Cole a chave que você criar no site da NVIDIA."
echo "     Por que precisa do site? Só o provedor cria a chave. Depois"
echo "     disso, volte para o Termux e digite: opencode-termux iniciar"
echo "  2. Se quiser endereço fixo e privado, ligue o Tailscale uma vez:"
echo "     tailscale up"
echo "     Depois: opencode-termux iniciar"
echo ""
echo "Se não quiser fazer nada agora, tudo bem: o projeto já está"
echo "instalado. Quando quiser, rode: opencode-termux status"
echo "Para conferir a segurança, rode: opencode-termux verificar"
