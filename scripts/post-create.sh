#!/usr/bin/env bash
# Runs once when the codespace is created. Installs the tools that are not
# available as dev container features. Safe to re-run (idempotent).
set -euo pipefail

# Detect if Alpine or Debian
if command -v apk >/dev/null 2>&1; then
  DISTRO="alpine"
else
  DISTRO="debian"
fi

echo "==> Installing Ansible (user scope, via pipx)"
if ! command -v ansible >/dev/null 2>&1; then
  python3 -m pip install --user --quiet --break-system-packages pipx
  python3 -m pipx ensurepath >/dev/null
  python3 -m pipx install --include-deps ansible >/dev/null
else
  echo "    already installed, skipping"
fi

echo "==> Installing Packer (HashiCorp)"
if ! command -v packer >/dev/null 2>&1; then
  if [ "$DISTRO" = "debian" ]; then
    curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor --yes -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
    echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" \
      | sudo tee /etc/apt/sources.list.d/hashicorp.list >/dev/null
    sudo apt-get update -qq && sudo apt-get install -y -qq packer >/dev/null
  else
    # For Alpine, download directly
    PACKER_VERSION="1.11.2"
    curl -fsSLo /tmp/packer.zip "https://releases.hashicorp.com/packer/${PACKER_VERSION}/packer_${PACKER_VERSION}_linux_amd64.zip"
    cd /tmp && unzip -q packer.zip && sudo -A install -m 0755 packer /usr/local/bin/packer && rm -f packer packer.zip
  fi
else
  echo "    already installed, skipping"
fi

echo "==> Installing lab test tools (pytest, PyYAML, yamllint)"
python3 -m pip install --user --quiet --break-system-packages pytest pyyaml yamllint

echo "==> Creating your lab SSH key (~/.ssh/cao_lab) if missing"
mkdir -p "$HOME/.ssh"
[[ -f "$HOME/.ssh/cao_lab" ]] || ssh-keygen -q -t ed25519 -N "" -f "$HOME/.ssh/cao_lab" -C "cao-lab"

echo "==> Installing kind (Kubernetes in Docker)"
KIND_VERSION="v0.27.0"
if ! command -v kind >/dev/null 2>&1; then
  curl -fsSLo /tmp/kind "https://kind.sigs.k8s.io/dl/${KIND_VERSION}/kind-linux-amd64"
  sudo -A install -m 0755 /tmp/kind /usr/local/bin/kind
  rm -f /tmp/kind
else
  echo "    already installed, skipping"
fi

echo "==> Making course scripts executable"
chmod +x /workspaces/cao-ws2-starter/scripts/*.sh 2>/dev/null || chmod +x scripts/*.sh

echo
echo "Toolbox ready. Run:  make check"
