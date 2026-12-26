# 🧪 Testes Automatizados

Suíte que valida os scripts de `commands/` **sem executar nenhum ataque real**.
Um *mock* do Medusa é colocado no `PATH` apenas para registrar os argumentos que
cada script montaria — assim verificamos a lógica de forma segura e reprodutível.

## Como rodar

```bash
bash tests/run_tests.sh
```

Código de saída `0` = tudo passou; `1` = houve falha (útil para CI).

## O que é verificado

| Grupo | Verificação |
|---|---|
| **1. Sintaxe** | `bash -n` em todos os scripts (`.sh`). |
| **2. Construção do comando** | SSH/FTP (Medusa): módulo (`-M`), host (`-h`), porta (`-n`), `-f`. HTTP (Hydra): `http-post-form`, path + campos `user`/`pass` e usuário (`-l`). |
| **3. Guardas de erro** | Falha controlada quando o Medusa/Hydra não estão instalados e quando a wordlist não existe. |
| **4. Integridade** | Wordlist não vazia, `jail.local` com seção `[sshd]`, `LICENSE` MIT presente. |

## Saída real da última execução

```text
== 1. Checagem de sintaxe (bash -n) ==
  ✓ sintaxe válida: commands/ssh_bruteforce.sh
  ✓ sintaxe válida: commands/ftp_bruteforce.sh
  ✓ sintaxe válida: commands/http_bruteforce.sh
  ✓ sintaxe válida: defense/ufw/setup_ufw.sh
  ✓ sintaxe válida: tests/run_tests.sh

== 2. Construção do comando (mock do Medusa) ==
  ✓ SSH usa módulo ssh
  ✓ SSH passa host informado
  ✓ SSH passa porta informada
  ✓ SSH usa -f (para no 1º hit)
  ✓ FTP usa módulo ftp
  ✓ FTP passa porta 21
  ✓ HTTP usa Hydra http-post-form
  ✓ HTTP monta o form (path + campos)
  ✓ HTTP passa usuário com -l

== 3. Guardas de erro ==
  ✓ sem medusa: falha controlada
  ✓ sem hydra: falha controlada
  ✓ wordlist ausente: falha controlada

== 4. Integridade dos artefatos ==
  ✓ wordlist existe e não está vazia (34 linhas)
  ✓ jail.local tem a seção [sshd]
  ✓ LICENSE MIT presente

-----------------------------------------------
Resultado: 20 passaram, 0 falharam.
-----------------------------------------------
```

> ℹ️ Estes testes validam o **comportamento dos scripts**, não um ataque real.
> As evidências de um ataque de laboratório (saída do Medusa contra uma VM,
> logs de `/var/log/auth.log`, banimento do Fail2ban) devem ser capturadas por
> você no seu ambiente isolado e registradas em [`docs/relatorio.md`](../docs/relatorio.md).
