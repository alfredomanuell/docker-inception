---
description: 42 Inception — mandatory constraints and evaluation risks
alwaysApply: true
---

# Inception (42) — obrigatório

- **VM**: stack pensada para correr na VM da 42; documenta suposições (domínio, `/etc/hosts`).
- **Layout**: ficheiros de config em `srcs/`; `Makefile` na raiz deve construir/levanter tudo via `docker-compose.yml`.
- **Imagens**: um `Dockerfile` por serviço; nome da imagem = nome do serviço; **proibido** `pull` de imagens prontas (exceto base **Alpine ou Debian** penúltima versão estável). **Proibido** tag `latest`.
- **Serviços**: NGINX (TLS 1.2/1.3 apenas) — **única** entrada na infra na **443**; WordPress + **php-fpm** (sem nginx no mesmo container); **MariaDB** sozinha (sem nginx).
- **Volumes**: dois **named volumes** (BD WP + ficheiros WP); **sem bind mounts** para estes; dados no host em `/home/<login>/data/...` (substituir login).
- **Rede**: `network:` explícito no compose; **proibido** `network_mode: host`, `--link`, `links:`.
- **Processo**: sem truques tipo `tail -f`, `sleep infinity`, `while true`, `bash` como processo PID 1 só para manter o container vivo. Preferir daemons correctos / `exec` no entrypoint.
- **Secrets**: **sem passwords em Dockerfiles**; variáveis via `.env`; credenciais fora do git (pasta `secrets/` + `.gitignore`). Recomendado Docker secrets para confidenciais.
- **WordPress**: dois utilizadores na BD; admin **não** pode conter `admin`/`Admin`/`administrator`/etc. no username.
- **Domínio**: `<login>.42.fr` → IP local (`/etc/hosts` na VM).
- **Documentação** (subject): `README.md` (inglês, formato exigido), `USER_DOC.md`, `DEV_DOC.md` na raiz do repo.
- **Bónus**: só conta se a parte obrigatória estiver **perfeita**; cada serviço extra = Dockerfile + container próprio (+ volumes se aplicável).

Antes de propor alterações, cruza com esta lista. Se sugerires código que o avaliador reprova, explica o risco e a alternativa conforme o subject.
