# Checklist de segurança — antes de expor o túnel

Marque tudo antes de abrir o acesso. Se um item falhar, não exponha.

- [ ] `.env` não está no GitHub. Rode `opencode-termux verificar` e veja se dá PASS.
- [ ] `.gitignore` existe e protege o `.env`.
- [ ] A chave da IA está só no celular, via `/connect nvidia`. Nunca no repo, nunca no chat.
- [ ] O OpenCode Web pede senha quando aberto. Teste: abra a URL numa aba anônima. Se abrir direto sem pedir nada, NÃO compartilhe a URL.
- [ ] Acesso escolhido: Tailscale (recomendado, só seus aparelhos) ou Cloudflare Access. O túnel efêmero do Cloudflare é só plano B, e a URL muda toda vez.
- [ ] Não compartilhe a URL do túnel com ninguém. Quem tem a URL, tem a porta.
- [ ] Tópico do ntfy trocado por um nome aleatório só seu, não o padrão.
- [ ] SSH só com chave. Senha fraca ou reutilizada vira entrada. Desligue o SSH quando não estiver usando. A porta 8022 nunca é exposta na internet.
- [ ] Backup da config feito esta semana (sem `.env`). Rode `opencode-termux backup`.
- [ ] Rotina semanal de 5 minutos: `opencode-termux verificar`, `opencode-termux status`, `opencode-termux backup`.
