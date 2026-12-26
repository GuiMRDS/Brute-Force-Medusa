# 🔑 Brute-Force-Medusa — Ataque de Força Bruta com Medusa e Kali Linux

[![tests](https://github.com/GuiMRDS/Brute-Force-Medusa/actions/workflows/tests.yml/badge.svg)](https://github.com/GuiMRDS/Brute-Force-Medusa/actions/workflows/tests.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

> ⚠️ **Aviso Legal:** Este projeto foi desenvolvido **exclusivamente para fins educacionais**, em ambiente controlado e isolado. Nenhum código, comando ou técnica aqui descrita deve ser utilizada contra sistemas reais sem autorização explícita. O objetivo é compreender como ataques de força bruta funcionam para **fortalecer a segurança de sistemas e autenticações**.

Projeto de **Cibersegurança** focado na simulação de ataques de força bruta contra serviços de autenticação (**SSH, FTP e HTTP**), utilizando **Kali Linux** e a ferramenta **Medusa**. O projeto também documenta as principais **contramedidas e boas práticas** de defesa contra esse tipo de ataque.

---

## 🎯 Objetivo

Demonstrar na prática como ataques de força bruta exploram senhas fracas em serviços de autenticação amplamente utilizados, e como administradores de sistemas podem detectar, bloquear e prevenir esse tipo de ataque.

---

## 🗂️ Estrutura do Projeto

```
Brute-Force-Medusa/
├── commands/
│   ├── ssh_bruteforce.sh         # Ataque via SSH (Medusa)
│   ├── ftp_bruteforce.sh         # Ataque via FTP (Medusa)
│   └── http_bruteforce.sh        # Ataque a formulário HTTP POST (Hydra)
├── lab/                          # Alvo vulnerável em Docker (SSH/FTP/HTTP)
│   ├── docker-compose.yml        # Sobe os 3 serviços com credenciais fracas
│   ├── ssh/Dockerfile            # Alvo SSH (login por senha habilitado)
│   ├── web/login.php             # Formulário de login vulnerável
│   └── README.md                 # Guia do ambiente-alvo
├── wordlist/
│   └── passwords.txt             # Wordlist de senhas utilizada nos testes
├── defense/
│   ├── fail2ban/jail.local       # Configuração do Fail2ban (SSH, FTP, HTTP)
│   ├── ufw/setup_ufw.sh          # Script de hardening de firewall com UFW
│   └── README.md                 # Guia das contramedidas prontas para aplicar
├── docs/
│   └── relatorio.md              # Relatório técnico com evidências e análise
├── tests/
│   ├── run_tests.sh              # Suíte de testes automatizados (sem ataque real)
│   └── README.md                 # Documentação e saída dos testes
├── LICENSE                       # Licença MIT
└── README.md
```

---

## ⚔️ Protocolos Abordados

### 🔴 SSH — Secure Shell

Simulação de ataque de força bruta contra o serviço de acesso remoto SSH, um dos alvos mais comuns em servidores expostos na internet.

```bash
medusa -h <TARGET_IP> -u <USER> -P wordlist/passwords.txt -M ssh
```

---

### 🔴 FTP — File Transfer Protocol

Simulação de ataque contra serviços FTP, frequentemente expostos com credenciais padrão ou fracas.

```bash
medusa -h <TARGET_IP> -u <USER> -P wordlist/passwords.txt -M ftp
```

---

### 🔴 HTTP — Formulário de Login (Painel Web)

Simulação de ataque de força bruta contra **formulários de login via POST** em
painéis web, explorando autenticações sem proteção contra múltiplas tentativas.
Aqui a ferramenta é o **Hydra** (`http-post-form`), não o Medusa — veja a nota
abaixo.

```bash
hydra -l <USER> -P wordlist/passwords.txt <TARGET_IP> \
  http-post-form "/login.php:user=^USER^&pass=^PASS^:F=incorret"
```

> ⚠️ **Por que Hydra e não Medusa aqui?** O módulo `http` do Medusa (`-m DIR:`)
> testa autenticação **HTTP Basic/Digest** protegida por diretório — **não**
> formulários de login via POST. Para formulário web (campos `user`/`pass`
> enviados por POST), a ferramenta adequada é o Hydra com `http-post-form`,
> onde `F=` define o texto que marca uma tentativa de falha. SSH e FTP seguem
> com Medusa. Detalhamento em
> [`docs/relatorio.md`](docs/relatorio.md#33-http-formulário-de-login).

---

## 🛡️ Defesa e Mitigação

Para cada serviço testado, o projeto documenta as principais contramedidas:

| Vetor de Ataque | Contramedidas Recomendadas |
|---|---|
| SSH | Desabilitar login por senha, usar chaves SSH, alterar porta padrão, configurar `fail2ban` |
| FTP | Desabilitar FTP anônimo, usar SFTP, limitar tentativas de login |
| HTTP | Implementar bloqueio por tentativas, CAPTCHA, autenticação multifator (MFA) |
| Geral | Senhas longas e complexas, monitoramento de logs, alertas de acesso, rate limiting |

### Ferramentas de defesa citadas

- **Fail2ban** — bloqueia IPs após N tentativas falhas
- **UFW / iptables** — firewall para restringir acesso por IP e porta
- **Autenticação multifator (MFA)** — segunda camada de verificação
- **Monitoramento de logs** — `/var/log/auth.log` para SSH e FTP

> 📁 Configurações prontas para aplicar estão em [`defense/`](defense/) —
> `jail.local` do Fail2ban e script de hardening com UFW.

---

## 🛠️ Tecnologias e Ferramentas

| Ferramenta | Uso |
|---|---|
| Kali Linux | Sistema operacional para testes de segurança |
| Medusa | Força bruta de SSH e FTP |
| Hydra | Força bruta de formulários de login HTTP (POST) |
| Docker / Docker Compose | Sobe o alvo vulnerável de laboratório ([`lab/`](lab/)) |
| SSH / FTP / HTTP | Protocolos alvo dos testes |
| Wordlist | Lista de senhas para os ataques simulados |
| Git / GitHub | Versionamento e documentação |

---

## 🚀 Como Reproduzir (Ambiente Controlado)

### Pré-requisitos

- Kali Linux (físico ou em VM) ou outra distro Linux
- Ferramentas de ataque:
```bash
sudo apt update && sudo apt install medusa hydra -y
```
- **Docker + Docker Compose** (para subir o alvo de laboratório incluído em [`lab/`](lab/))

### Reproduzindo de ponta a ponta

O repositório já inclui o **alvo vulnerável** em [`lab/`](lab/) — não é preciso
montar uma VM alvo à mão. O ciclo completo fica a um comando de distância:

```bash
# Clone o repositório
git clone https://github.com/GuiMRDS/Brute-Force-Medusa.git
cd Brute-Force-Medusa

# 1) Suba o alvo vulnerável (SSH/FTP/HTTP com credenciais fracas)
cd lab && docker compose up -d --build && cd ..

# 2) Dispare um ataque (exemplo SSH na porta 2222 do alvo local)
bash commands/ssh_bruteforce.sh 127.0.0.1 root wordlist/passwords.txt 2222
```

As credenciais plantadas e os comandos de FTP e HTTP estão em
[`lab/README.md`](lab/README.md).

> 🔒 **Obrigatório:** Use exclusivamente em redes e máquinas próprias ou no alvo
> de laboratório incluído. Nunca execute contra sistemas de terceiros.

---

## 🧪 Testes

O projeto inclui uma suíte de testes que valida os scripts **sem executar
nenhum ataque real** (usa um *mock* do Medusa para verificar a construção do
comando e as guardas de erro):

```bash
bash tests/run_tests.sh
```

Detalhes e a saída da execução em [`tests/README.md`](tests/README.md).

---

## 📚 Conceitos Abordados

> Este repositório documenta e **automatiza o método**. Os itens abaixo são o
> conhecimento que o projeto sustenta por meio dos scripts, da configuração de
> defesa e do relatório — não alegam resultados de um ataque específico. As
> observações empíricas (saída da ferramenta, logs, banimento do Fail2ban) são
> capturadas ao rodar o laboratório e registradas em
> [`evidences/`](evidences/) e no [relatório](docs/relatorio.md).

- Como ataques de força bruta exploram autenticações sem proteção
- Por que SSH, FTP e HTTP são alvos comuns e como cada protocolo expõe credenciais fracas
- Como montar e automatizar comandos de força bruta com **Medusa** (SSH/FTP) e **Hydra** (formulários HTTP via POST)
- O papel da wordlist na viabilidade do ataque
- Configuração de ferramentas de defesa como **Fail2ban** e firewall (**UFW**)
- Boas práticas de hardening de serviços de autenticação

---

## 👨‍💻 Autor

**Guilherme Marinho**

[![LinkedIn](https://img.shields.io/badge/LinkedIn-guilherme--marinho04-blue?style=flat&logo=linkedin)](https://www.linkedin.com/in/guilherme-marinho04/)
[![GitHub](https://img.shields.io/badge/GitHub-GuiMRDS-black?style=flat&logo=github)](https://github.com/GuiMRDS)
[![Email](https://img.shields.io/badge/Email-guimars22%40gmail.com-red?style=flat&logo=gmail)](mailto:guimars22@gmail.com)

---

## 📄 Licença

Este projeto foi desenvolvido para fins educacionais. O uso das técnicas aqui descritas contra sistemas sem autorização é crime previsto na **Lei nº 12.737/2012 (Lei Carolina Dieckmann)** e no **Marco Civil da Internet**. Use com responsabilidade.
