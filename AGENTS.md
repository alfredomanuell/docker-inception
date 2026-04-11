# Agent instructions — docker-inception (42)

This repository is the **Inception** system administration project: Docker Compose on a VM, custom-built images (Alpine or Debian base only from registry), NGINX + TLS 443, WordPress (php-fpm), MariaDB, named volumes, internal Docker network.

## How the agent should help

1. **Enforce the subject** (see `.cursor/rules/inception-42.mdc`): no forbidden shortcuts (PID 1 loops, `latest`, prebuilt app images, passwords in Dockerfiles, bind mounts for WP volumes, `host`/`links` networking).
2. **Prefer small, testable steps**: change one service or file group, then suggest `make` / `docker compose` checks the user can run on the VM.
3. **Explain for defense**: every non-trivial choice (TLS, FPM socket vs TCP, secrets vs env, volume paths under `/home/<login>/data`) should be explainable in plain language — the evaluator may ask for a quick modification.
4. **Security**: never suggest committing real passwords, API keys, or production secrets. Use placeholders and `secrets/` + `.gitignore` patterns aligned with the subject.
5. **Documentation**: when touching behaviour visible to users or admins, remind to update `README.md`, `USER_DOC.md`, or `DEV_DOC.md` as required by the subject (English).

## Out of scope for blind automation

- Replacing the learner’s understanding: the subject’s **AI Instructions** require that the student owns and can explain all generated code.
- Peers are the quality gate for environment-specific issues; the agent should flag uncertainty instead of guessing grades or cluster-specific hacks.
