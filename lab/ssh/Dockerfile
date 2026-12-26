# Alvo SSH vulnerável de laboratório: login por senha habilitado e uma
# credencial fraca proposital (root:toor). SOMENTE para treino isolado.
FROM debian:12-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends openssh-server \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /run/sshd \
    && echo 'root:toor' | chpasswd \
    && sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config \
    && sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config

EXPOSE 22

# -D: não vira daemon (fica em primeiro plano)   -e: loga em stderr
CMD ["/usr/sbin/sshd", "-D", "-e"]
