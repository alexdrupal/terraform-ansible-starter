FROM debian:stable-slim

RUN apt-get update && apt-get upgrade -y
RUN apt-get install -y curl unzip gnupg wget python3 python3-pip lsb-release

RUN wget -O- https://awscli.amazonaws.com/v2/install.sh | bash -s -- --system

RUN apt-get install -y ansible

WORKDIR /ansible
