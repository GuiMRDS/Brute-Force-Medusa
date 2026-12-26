#!/usr/bin/env bash
#
# run_tests.sh
# -----------------------------------------------------------------------------
# Suíte de testes automatizados para os scripts de commands/.
#
# Os testes NÃO executam nenhum ataque real: um "mock" do Medusa é colocado no
# PATH apenas para registrar os argumentos que cada script montaria. Assim
# validamos a lógica (guardas de erro + construção do comando) de forma segura,
# sem tocar em nenhum host.
#
# Uso:  bash tests/run_tests.sh
# Saída: relatório PASS/FAIL e código de saída 0 (ok) ou 1 (falha).
# -----------------------------------------------------------------------------
set -uo pipefail

# Raiz do repositório (um nível acima de tests/).
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"

PASS=0
FAIL=0
GREEN=$'\033[0;32m'; RED=$'\033[0;31m'; DIM=$'\033[2m'; NC=$'\033[0m'

ok()   { PASS=$((PASS+1)); echo "  ${GREEN}✓${NC} $1"; }
nok()  { FAIL=$((FAIL+1)); echo "  ${RED}✗${NC} $1"; }

# --- Mock do Medusa ----------------------------------------------------------
# Cria um diretório temporário com um "medusa" falso que apenas ecoa seus args.
MOCKDIR="$(mktemp -d)"
trap 'rm -rf "${MOCKDIR}"' EXIT
cat > "${MOCKDIR}/medusa" <<'MOCK'
#!/usr/bin/env bash
echo "MEDUSA_CALLED $*"
exit 0
MOCK
chmod +x "${MOCKDIR}/medusa"

# O vetor HTTP usa Hydra (http-post-form); mock análogo.
cat > "${MOCKDIR}/hydra" <<'MOCK'
#!/usr/bin/env bash
echo "HYDRA_CALLED $*"
exit 0
MOCK
chmod +x "${MOCKDIR}/hydra"

run_with_mock() { PATH="${MOCKDIR}:${PATH}" bash "$@" 2>&1; }
run_no_mock()   { PATH="/usr/bin:/bin" bash "$@" 2>&1; }

echo
echo "== 1. Checagem de sintaxe (bash -n) =="
for s in commands/ssh_bruteforce.sh commands/ftp_bruteforce.sh \
         commands/http_bruteforce.sh defense/ufw/setup_ufw.sh tests/run_tests.sh; do
    if bash -n "$s" 2>/dev/null; then ok "sintaxe válida: $s"; else nok "erro de sintaxe: $s"; fi
done

echo
echo "== 2. Construção do comando (mock do Medusa) =="

out="$(run_with_mock commands/ssh_bruteforce.sh 10.0.0.5 root wordlist/passwords.txt 22)"
echo "${out}" | grep -q -- "-M ssh"            && ok "SSH usa módulo ssh"           || nok "SSH: módulo ausente"
echo "${out}" | grep -q -- "-h 10.0.0.5"       && ok "SSH passa host informado"     || nok "SSH: host incorreto"
echo "${out}" | grep -q -- "-n 22"             && ok "SSH passa porta informada"    || nok "SSH: porta incorreta"
echo "${out}" | grep -q -- "-f"                && ok "SSH usa -f (para no 1º hit)"  || nok "SSH: -f ausente"

out="$(run_with_mock commands/ftp_bruteforce.sh 10.0.0.5 admin wordlist/passwords.txt 21)"
echo "${out}" | grep -q -- "-M ftp"            && ok "FTP usa módulo ftp"           || nok "FTP: módulo ausente"
echo "${out}" | grep -q -- "-n 21"             && ok "FTP passa porta 21"           || nok "FTP: porta incorreta"

out="$(run_with_mock commands/http_bruteforce.sh 10.0.0.5 admin wordlist/passwords.txt /login.php 80)"
echo "${out}" | grep -q -- "http-post-form"                      && ok "HTTP usa Hydra http-post-form"   || nok "HTTP: http-post-form ausente"
echo "${out}" | grep -q -- "/login.php:user=^USER^&pass=^PASS^"  && ok "HTTP monta o form (path + campos)" || nok "HTTP: form incorreto"
echo "${out}" | grep -q -- "-l admin"                            && ok "HTTP passa usuário com -l"       || nok "HTTP: usuário incorreto"

echo
echo "== 3. Guardas de erro =="

# 3a. Medusa ausente → deve sair != 0 com mensagem.
out="$(run_no_mock commands/ssh_bruteforce.sh 10.0.0.5 root wordlist/passwords.txt)"; rc=$?
{ [ $rc -ne 0 ] && echo "${out}" | grep -qi "medusa"; } \
    && ok "sem medusa: falha controlada" || nok "sem medusa: não tratou"

# 3a-bis. Hydra ausente (vetor HTTP) → deve sair != 0 com mensagem.
out="$(run_no_mock commands/http_bruteforce.sh 10.0.0.5 admin wordlist/passwords.txt)"; rc=$?
{ [ $rc -ne 0 ] && echo "${out}" | grep -qi "hydra"; } \
    && ok "sem hydra: falha controlada" || nok "sem hydra: não tratou"

# 3b. Wordlist inexistente (com mock) → deve sair != 0 com mensagem.
out="$(run_with_mock commands/ssh_bruteforce.sh 10.0.0.5 root /caminho/inexistente.txt)"; rc=$?
{ [ $rc -ne 0 ] && echo "${out}" | grep -qi "wordlist"; } \
    && ok "wordlist ausente: falha controlada" || nok "wordlist ausente: não tratou"

echo
echo "== 4. Integridade dos artefatos =="
[ -f wordlist/passwords.txt ] && [ -s wordlist/passwords.txt ] \
    && ok "wordlist existe e não está vazia ($(wc -l < wordlist/passwords.txt) linhas)" \
    || nok "wordlist ausente ou vazia"
[ -f defense/fail2ban/jail.local ] && grep -q "\[sshd\]" defense/fail2ban/jail.local \
    && ok "jail.local tem a seção [sshd]" || nok "jail.local inválido"
[ -f LICENSE ] && grep -qi "MIT License" LICENSE \
    && ok "LICENSE MIT presente" || nok "LICENSE ausente"

echo
echo "-----------------------------------------------"
echo "Resultado: ${GREEN}${PASS} passaram${NC}, ${RED}${FAIL} falharam${NC}."
echo "-----------------------------------------------"
[ "${FAIL}" -eq 0 ]
