# Segurança — leia antes de expor na internet

Este projeto já nasce com a proteção ligada, mas segurança também depende
de você. Leia nesta ordem:

1. `checklist.md` — o que conferir antes de abrir o túnel (5 minutos).
2. `verificar.sh` — rode `opencode-termux verificar` e corrija o que der FALHA.
3. `ferramentas-pentest.md` — só para estudar, em lab próprio ou autorizado.

## Regras que não mudam

- Segredo nunca vai para o GitHub, nem em repo privado.
- URL pública sem senha é porta aberta. Use Tailscale ou Cloudflare Access.
- SSH só com chave, nunca com senha fraca. Desligue o SSH quando não usar.
- Revogue a chave antiga antes de apagar qualquer arquivo que a continha.
- O celular não é servidor 24h: o Android mata processo em segundo plano.
