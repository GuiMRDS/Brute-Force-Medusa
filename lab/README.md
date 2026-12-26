# 🧪 Alvo de Laboratório (Docker)

Ambiente **alvo** vulnerável por design para rodar as simulações de ponta a
ponta na sua própria máquina — sem precisar de VM separada nem tocar em
sistemas de terceiros.

> ⚠️ **Vulnerável de propósito.** Credenciais fracas, sem rate limiting.
> Rode **apenas localmente** e **nunca** exponha estes containers à internet.

## Credenciais plantadas (todas já estão na [`wordlist`](../wordlist/passwords.txt))

| Serviço | Porta (host) | Usuário | Senha |
|---|---|---|---|
| SSH | `2222` | `root` | `toor` |
| FTP | `21` | `admin` | `admin123` |
| HTTP (formulário) | `8080` | `admin` | `admin123` |

## Subir o alvo

```bash
cd lab
docker compose up -d --build
docker compose ps        # confirme os 3 containers no ar
```

## Rodar os ataques (a partir da raiz do repositório)

Com o alvo local, use `127.0.0.1` como IP e as portas publicadas acima:

```bash
cd ..   # voltar para a raiz (onde está wordlist/)

# SSH  (Medusa) — porta 2222
bash commands/ssh_bruteforce.sh 127.0.0.1 root wordlist/passwords.txt 2222

# FTP  (Medusa) — porta 21
bash commands/ftp_bruteforce.sh 127.0.0.1 admin wordlist/passwords.txt 21

# HTTP (Hydra, formulário POST) — porta 8080
bash commands/http_bruteforce.sh 127.0.0.1 admin wordlist/passwords.txt /login.php 8080
```

Cada ferramenta deve parar no primeiro par válido (`-f`) e exibir a credencial
encontrada. Capture essa saída para [`../evidences/`](../evidences/) e registre
no [relatório](../docs/relatorio.md).

## Derrubar o alvo

```bash
cd lab
docker compose down
```

## Observação

Este é o lado **alvo**. O lado **defesa** (`../defense/`) — Fail2ban e UFW —
pressupõe um host Linux real com `systemd`/`iptables`; para demonstrar o
bloqueio, aplique-o num host/VM Linux e repita o ataque, em vez de dentro
destes containers mínimos.
