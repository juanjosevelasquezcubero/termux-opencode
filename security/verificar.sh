#!/data/data/com.termux/files/usr/bin/bash
# verificar.sh — checagem de segurança, SÓ leitura. Não muda nada.
# Uso: opencode-termux verificar  (ou: bash security/verificar.sh)
# Saída: PASS (ok), AVISO (melhorar), FALHA (não exponha o túnel), INFO.
# Se houver FALHA, o comando termina com erro (exit 1).

PROJETO="$(cd "$(dirname "$0")/.." && pwd)"
FALHOU=0

# Função curta para imprimir o resultado de cada teste.
dizer() {
  # $1 = PASS, AVISO, FALHA ou INFO. $2 = mensagem.
  echo "[$1] $2"
  if [ "$1" = "FALHA" ]; then FALHOU=1; fi
}

echo "== Verificação de segurança =="

# 1. O .env está sendo rastreado pelo git? Se sim, é FALHA.
if git -C "$PROJETO" ls-files --error-unmatch .env >/dev/null 2>&1; then
  dizer "FALHA" ".env está no git. Tire ele e coloque no .gitignore."
else
  dizer "PASS" ".env não está no git."
fi

# 2. O .gitignore protege o .env?
if grep -q '^\.env$' "$PROJETO/.gitignore" 2>/dev/null; then
  dizer "PASS" ".gitignore protege o .env."
else
  dizer "FALHA" ".gitignore não protege o .env."
fi

# 3. O .env.example tem alguma chave preenchida? Não pode ter.
if grep -q 'NVIDIA_API_KEY=.\+' "$PROJETO/.env.example" 2>/dev/null; then
  dizer "FALHA" ".env.example tem chave preenchida. Deixe vazio."
else
  dizer "PASS" ".env.example sem chave preenchida."
fi

# 4. O OpenCode Web pede senha? 401/403 = pede. 200 sem senha = FALHA.
CODIGO="$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:4096/ 2>/dev/null || echo "000")"
if [ "$CODIGO" = "401" ] || [ "$CODIGO" = "403" ]; then
  dizer "PASS" "OpenCode Web pede senha (HTTP $CODIGO)."
elif [ "$CODIGO" = "200" ]; then
  dizer "FALHA" "OpenCode Web abre sem senha (HTTP 200). Coloque senha antes de expor."
elif [ "$CODIGO" = "000" ]; then
  dizer "INFO" "OpenCode parado. Ligue com: opencode-termux iniciar"
else
  dizer "INFO" "OpenCode respondeu HTTP $CODIGO. Confira manualmente."
fi

# 5. SSH aceita senha? Se aceitar, é AVISO: prefira chave.
if [ -f "$PREFIX/etc/ssh/sshd_config" ] && grep -q '^PasswordAuthentication yes' "$PREFIX/etc/ssh/sshd_config" 2>/dev/null; then
  dizer "AVISO" "SSH aceita senha. Prefira chave em ~/.ssh/authorized_keys."
else
  dizer "PASS" "SSH não está com senha ligada (ou não configurado)."
fi

echo ""
if [ "$FALHOU" = "1" ]; then
  echo "Tem FALHA. Não exponha o túnel até corrigir. Veja security/checklist.md"
  exit 1
else
  echo "Sem FALHA. Continue conferindo o checklist antes de expor."
fi
