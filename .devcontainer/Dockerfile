FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        openssh-client python3 python3-pip python3-venv unzip \
    && rm -rf /var/lib/apt/lists/*
