# 📎 Evidências de Laboratório

Esta pasta guarda a **prova empírica** do ciclo _ataque → detecção → mitigação_,
capturada no seu ambiente isolado. Diferente dos testes automatizados (que só
validam a montagem dos comandos), aqui ficam as saídas reais de um ataque
executado contra o alvo de [`lab/`](../lab/) ou contra uma VM sua.

> 🔒 Cole **apenas** material de laboratório próprio. Nada de IPs, hosts ou
> credenciais de sistemas reais. Logs crus (`*.log`, `*.pcap`) são ignorados
> pelo Git de propósito — cole os **trechos relevantes** em arquivos `.txt`/`.md`
> ou anexe prints `.png`.

## Checklist de captura

Com o alvo no ar (`cd lab && docker compose up -d --build`), rode o ataque e
salve cada item aqui, depois referencie-os em
[`../docs/relatorio.md`](../docs/relatorio.md#4-evidências).

### 1. Ataque (credencial encontrada)

```bash
# SSH — salve a saída que mostra "ACCOUNT FOUND"
bash commands/ssh_bruteforce.sh 127.0.0.1 root wordlist/passwords.txt 2222 \
  | tee evidences/ssh_attack.txt
```

- [x] `ssh_attack.txt` — saída do Medusa com o par válido.
- [x] `ftp_attack.txt` — idem para FTP.
- [x] `http_attack.txt` — saída do Hydra com a senha do formulário.

### 2. Detecção (logs do serviço)

- [ ] `ssh_auth_log.txt` — trecho de `/var/log/auth.log` com as tentativas falhas
      (num host Linux com SSH real; os containers mínimos do `lab/` não têm
      `fail2ban`/`systemd`).

### 3. Mitigação (hardening bloqueando o ataque)

- [ ] `fail2ban_status.txt` — saída de `sudo fail2ban-client status sshd`
      mostrando o IP atacante banido.
- [ ] `ufw_status.txt` — `sudo ufw status verbose`.
- [ ] `attack_blocked.txt` — nova execução do ataque **após** o hardening,
      demonstrando o bloqueio.

## Nomeie e descreva

Ao commitar, acrescente abaixo uma linha por evidência (o quê, quando, em que
alvo), para quem for ler o repositório entender o contexto de cada arquivo.

| Arquivo | O que mostra | Data |
|---|---|---|
| `ssh_attack.txt` | Medusa encontra `root:toor` no SSH do lab (porta 2222) — `ACCOUNT FOUND [SUCCESS]` | 2026-12-26 |
| `ftp_attack.txt` | Medusa encontra `admin:admin123` no FTP do lab (porta 21) — `ACCOUNT FOUND [SUCCESS]` | 2026-12-26 |
| `http_attack.txt` | Hydra encontra `admin:admin123` no formulário POST (porta 8080) — `valid pair found` | 2026-12-26 |

> ✅ **Fase de ataque capturada** contra o alvo de [`lab/`](../lab/) (Medusa v2.3 / Hydra v9.6).
> As fases de **detecção** e **mitigação** (seções 2 e 3 acima) exigem um host Linux
> real com `systemd`/`fail2ban` — os containers mínimos do lab não os possuem — e
> seguem como próximo passo.
