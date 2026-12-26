<?php
// -----------------------------------------------------------------------------
// Formulário de login VULNERÁVEL de laboratório (sem rate limit, sem CAPTCHA,
// sem MFA) — alvo proposital para o vetor HTTP via Hydra http-post-form.
// Credencial fraca: admin / admin123 (presente em ../wordlist/passwords.txt).
//
// A resposta de FALHA contém a palavra "incorret" — é esse token que o script
// http_bruteforce.sh passa para o Hydra em F=incorret.
// -----------------------------------------------------------------------------
$VALID_USER = 'admin';
$VALID_PASS = 'admin123';
$erro = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $user = $_POST['user'] ?? '';
    $pass = $_POST['pass'] ?? '';
    if (hash_equals($VALID_USER, $user) && hash_equals($VALID_PASS, $pass)) {
        http_response_code(200);
        echo 'Login OK — bem-vindo, ' . htmlspecialchars($user, ENT_QUOTES);
        exit;
    }
    $erro = 'Usuário ou senha incorretos';
}
?>
<!doctype html>
<html lang="pt-br">
<head><meta charset="utf-8"><title>Painel de Login (Lab)</title></head>
<body>
  <h1>Painel Administrativo (laboratório)</h1>
  <?php if ($erro !== ''): ?><p style="color:red"><?= htmlspecialchars($erro, ENT_QUOTES) ?></p><?php endif; ?>
  <form method="post" action="/login.php">
    <label>Usuário: <input type="text" name="user"></label><br>
    <label>Senha:   <input type="password" name="pass"></label><br>
    <button type="submit">Entrar</button>
  </form>
</body>
</html>
