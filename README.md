# OpenCode no Termux — simples

Um computador com IA no bolso. OpenCode rodando no seu celular Android, com segurança desde o início.

Feito para: Moto G32 / Android 13, notebook antigo, sem GPU. Tudo leve e grátis.

## O que é

- **Termux:** um terminal Linux no Android, sem root.
- **OpenCode:** um agente de IA que escreve, revisa e explica código com você.
- **Neste projeto:** instalação em 1 comando, comandos curtos em português, logs que não somem, backup da config, e cibersegurança para estudar em laboratório próprio.

## Instalação — 1 comando só, copiar e colar

Não precisa abrir vários apps, sites ou telas. Copie **um comando só**, cole no Termux e espere terminar. O instalador faz tudo sozinho e no final mostra só o que precisa de você, em um só lugar.

```bash
pkg install git -y && git clone https://github.com/juanjosevelasquezcubero/termux-opencode.git && cd termux-opencode && bash install.sh
```

Pronto. Pode rodar `bash install.sh` de novo quando quiser — ele não quebra nada, só completa o que falta.

O único passo que o instalador não pode fazer por você é criar a chave da IA, porque só o provedor cria a chave. No final da instalação ele mostra o comando exato, sem você precisar sair procurando: rode `opencode`, digite `/connect nvidia` e cole a chave. Depois volte com `opencode-termux iniciar`.

## Usar todo dia

```bash
opencode-termux iniciar   # liga o OpenCode Web
opencode-termux status    # vê se está rodando, a URL e o log
opencode-termux parar     # desliga com calma
opencode-termux atualizar # atualiza OpenCode, Node e as ferramentas
opencode-termux backup    # salva a config (sem segredos)
opencode-termux verificar # checa a segurança, só leitura
opencode-termux ajuda     # mostra todos os comandos
```

## Colocar a chave da IA (só no celular, nunca no GitHub)

1. No Termux, rode `opencode` e digite `/connect nvidia`.
2. Cole a chave que você criou no site da NVIDIA.
3. Nunca cole a chave aqui no chat, nem num arquivo `.env` que vai para o GitHub.

A chave fica só no seu celular. Se ela vazar um dia, revogue no site da NVIDIA e crie outra.

## Segurança — leia antes de expor na internet

- Nunca exponha o OpenCode Web com URL pública sem senha.
- Prefira Tailscale (só você e seus aparelhos entram) ou Cloudflare Access.
- Use SSH com chave, não com senha fraca. Deixe o SSH desligado quando não estiver usando.
- Antes de abrir o túnel, rode `opencode-termux verificar` e leia `security/checklist.md`.

## Cibersegurança

A pasta `security/` tem ferramentas leves para estudar pentest no celular, só em sistemas seus ou em laboratórios autorizados. Nunca teste em sistema de outra pessoa sem autorização por escrito. Veja `security/ferramentas-pentest.md`.

## O que tem neste projeto

| Arquivo | Para quê |
|---|---|
| `install.sh` | instala tudo, 1 comando, pode rodar de novo |
| `bin/opencode-termux` | o comando do dia a dia (iniciar, parar, status...) |
| `bin/iniciar.sh`, `bin/parar.sh`, `bin/status.sh` | o que cada comando faz, passo a passo |
| `bin/vigiar.sh` | reinicia sozinho se o serviço cair |
| `bin/backup.sh` | backup da config, sem segredos |
| `security/checklist.md` | o que conferir antes de expor o túnel |
| `security/verificar.sh` | checagem de segurança, só leitura |
| `security/ferramentas-pentest.md` | ferramentas leves para estudar |
| `.config/opencode/skills/seguranca-termux/SKILL.md` | skill que ensina o agente a agir com segurança |

## Problemas comuns

- **Instalação demorou:** a primeira vez leva alguns minutos, é normal. Deixe terminar.
- **Serviço caiu:** rode `opencode-termux status` e veja as últimas linhas do log. Ou ligue o vigia: `bash bin/vigiar.sh`.
- **URL do túnel mudou:** é o túnel efêmero. Use o Tailscale para ter endereço fixo — veja `security/checklist.md`.
- **Android matou o serviço:** o celular não é servidor 24h. Use o Termux para estudar e trabalhar, não para deixar ligado sempre.

## Licença

Uso pessoal e de estudo. Sem promessa de renda.
