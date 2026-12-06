#!/data/data/com.termux/files/usr/bin/bash
# backup.sh — salva a config do OpenCode, SEM segredos.
# O backup vai para ~/storage, com a data no nome. Teste restaurar
# numa pasta temporária antes de confiar que funciona.

BASE="$HOME/.local/share/opencode-termux"
PROJETO="$(cd "$(dirname "$0")/.." && pwd)"
DATA="$(date +%F)"
DESTINO="$HOME/storage/backup-opencode-$DATA.tar.gz"

# Cria a pasta de destino se não existir.
mkdir -p "$HOME/storage"

echo "Fazendo backup da config (sem .env)..."
# Compacta só a config e o opencode.json. O .env fica de fora de propósito.
tar -czf "$DESTINO" -C "$HOME" .config/opencode 2>/dev/null || tar -czf "$DESTINO" -C "$PROJETO" .config/opencode
echo "Backup salvo em: $DESTINO"
echo "Para restaurar, copie o arquivo e descompacte numa pasta temporária primeiro."
