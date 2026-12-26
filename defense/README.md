# 🛡️ Hardening e Contramedidas

Artefatos de **defesa** prontos para aplicar contra ataques de força bruta —
o complemento prático das simulações ofensivas documentadas na raiz do projeto.

## Conteúdo

| Caminho | Descrição |
|---|---|
| `fail2ban/jail.local` | Configuração do Fail2ban para banir IPs após N tentativas falhas em SSH, FTP e HTTP. |
| `ufw/setup_ufw.sh` | Script de firewall que restringe SSH/FTP à rede de administração e aplica rate limiting. |

## Como aplicar

### Fail2ban

```bash
sudo apt install fail2ban -y
sudo cp defense/fail2ban/jail.local /etc/fail2ban/jail.local
# ajuste ignoreip, portas e maxretry conforme seu ambiente
sudo systemctl restart fail2ban
sudo fail2ban-client status sshd
```

### UFW (firewall)

```bash
sudo bash defense/ufw/setup_ufw.sh 192.168.56.0/24
```

> ⚠️ Revise as regras antes de aplicar em um servidor remoto: liberar a porta
> de administração errada pode te desconectar da máquina.

## Princípio

A força bruta só é eficaz contra autenticações mal configuradas. A combinação
**credenciais fortes + bloqueio de tentativas (Fail2ban) + firewall com rate
limiting (UFW) + MFA** inviabiliza o ataque na prática.
