FROM debian:stable-slim

RUN apt-get update && apt-get upgrade -y

RUN apt-get install -y gnupg wget python3 python3-pip lsb-release && \
  wget -O- https://apt.releases.hashicorp.com/gpg | gpg --dearmor | \
  tee /usr/share/keyrings/hashicorp-archive-keyring.gpg > /dev/null && \
  gpg --no-default-keyring --keyring /usr/share/keyrings/hashicorp-archive-keyring.gpg \
    --fingerprint && \
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | tee /etc/apt/sources.list.d/hashicorp.list && \
  apt-get update && apt-get install -y terraform

RUN apt-get update && apt-get install -y curl unzip groff && wget -O- https://awscli.amazonaws.com/v2/install.sh | bash -s -- --system

WORKDIR /project
