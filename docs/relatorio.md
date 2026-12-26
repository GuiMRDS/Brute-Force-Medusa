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
- **⚠️ Limitação do módulo:** o módulo `http` do Medusa com `-m "DIR:/caminho"`
  testa autenticação **HTTP Basic/Digest** protegida por diretório. Ele **não**
  faz brute force em formulários de login via **POST**. Para formulários web
  (campos `usuário`/`senha` enviados por POST) use o parâmetro `FORM` do Medusa
  com os campos e a condição de erro, ou o Hydra (`http-post-form`). Exemplo com
  Hydra:
  ```bash
  hydra -l admin -P wordlist/passwords.txt <TARGET_IP> \
    http-post-form "/login.php:user=^USER^&pass=^PASS^:F=senha incorreta"
  ```

---

## 4. Evidências

> Preencha cada item abaixo com os artefatos do **seu** laboratório. As imagens
> ficam em `evidences/` (pasta ignorada pelo Git — veja `.gitignore`); referencie-as
> aqui no relatório. Documente o ciclo completo **ataque → detecção → mitigação**.

### 4.1 Ataque

- [ ] Saída do Medusa indicando a credencial encontrada (`ACCOUNT FOUND`).
- [ ] Tempo total de execução e número de tentativas até o par válido.

```text
(cole aqui a saída relevante do Medusa)
```

### 4.2 Detecção

- [ ] Trecho de `/var/log/auth.log` (SSH/FTP) mostrando as tentativas falhas.
- [ ] Evento de log do servidor web, no caso do vetor HTTP.

```text
(cole aqui os trechos de log correspondentes)
```

### 4.3 Mitigação

- [ ] Banimento do IP atacante pelo `fail2ban`:
  ```bash
  sudo fail2ban-client status sshd
  ```
- [ ] Nova execução do ataque **após** o hardening, demonstrando o bloqueio.
- [ ] Regras ativas do firewall (`sudo ufw status verbose`).

```text
(cole aqui o status do fail2ban / ufw e a saída do ataque bloqueado)
```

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
