# 📄 Relatório Técnico — Ataque de Força Bruta com Medusa

> ⚠️ Documento produzido em **ambiente de laboratório isolado**, para fins
> **educacionais**. Todos os alvos são máquinas virtuais próprias.

---

## 1. Ambiente de Teste

| Item | Descrição |
|---|---|
| Máquina atacante | Kali Linux (VM) |
| Máquina alvo | VM de laboratório com SSH, FTP e HTTP habilitados |
| Rede | Rede isolada host-only (ex: `192.168.56.0/24`) |
| Ferramenta | Medusa |

---

## 2. Metodologia

1. Levantamento dos serviços expostos na máquina-alvo (ex: `nmap`).
2. Definição de usuário(s) alvo e wordlist (`wordlist/passwords.txt`).
3. Execução dos scripts de força bruta por protocolo.
4. Registro dos resultados e do tempo de execução.
5. Análise das contramedidas aplicáveis.

---

## 3. Execução por Protocolo

### 3.1 SSH

```bash
bash commands/ssh_bruteforce.sh <TARGET_IP> <USER> wordlist/passwords.txt
```

- **Resultado esperado:** identificação de credencial fraca quando presente.
- **Observação:** com `fail2ban` ativo, o IP atacante é bloqueado após N tentativas.

### 3.2 FTP

```bash
bash commands/ftp_bruteforce.sh <TARGET_IP> <USER> wordlist/passwords.txt
```

- **Resultado esperado:** acesso quando há credenciais padrão/fracas.
- **Observação:** FTP em texto claro expõe credenciais; preferir SFTP.

### 3.3 HTTP (painel web)

```bash
bash commands/http_bruteforce.sh <TARGET_IP> <USER> wordlist/passwords.txt /login.php
```

- **Resultado esperado:** descoberta de senha em formulário sem proteção.
- **Observação:** rate limiting, CAPTCHA e MFA mitigam fortemente o vetor.

---

## 4. Evidências

> Substitua esta seção pelos seus próprios prints/logs de laboratório
> (saída do Medusa, logs de `/var/log/auth.log`, bloqueios do `fail2ban`, etc).

---

## 5. Conclusões e Contramedidas

| Vetor | Contramedida principal |
|---|---|
| SSH | Chaves SSH, desabilitar senha, `fail2ban` |
| FTP | SFTP, desabilitar acesso anônimo, limitar tentativas |
| HTTP | Bloqueio por tentativas, CAPTCHA, MFA |
| Geral | Senhas fortes, monitoramento de logs, rate limiting |

A força bruta é eficaz apenas contra autenticações mal configuradas. O
hardening adequado (credenciais fortes + bloqueio de tentativas + monitoramento)
inviabiliza o ataque na prática.
