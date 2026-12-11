#!/usr/bin/env bash
# Runs once when the codespace is created. Installs the tools that are not
# available as dev container features. Safe to re-run (idempotent).
set -euo pipefail

# Keep pipx's environments out of the Codespaces shared, root-owned location.
export PIPX_HOME="$HOME/.local/share/pipx"
export PIPX_BIN_DIR="$HOME/.local/bin"
export PIPX_MAN_DIR="$HOME/.local/share/man"
export PATH="$PIPX_BIN_DIR:$PATH"

echo "==> Installing Ansible (user scope, via pipx)"
if ! command -v ansible >/dev/null 2>&1; then
  python3 -m pip install --user --quiet --break-system-packages 'pipx[uv]'
  python3 -m pipx ensurepath >/dev/null
  python3 -m pipx install --backend uv --include-deps ansible >/dev/null
else
  echo "    already installed, skipping"
fi

echo "==> Installing Packer (HashiCorp)"
if ! command -v packer >/dev/null 2>&1; then
  PACKER_VERSION="1.16.3"
  PACKER_TMP_DIR="$(mktemp -d)"
  trap 'rm -rf -- "$PACKER_TMP_DIR"' EXIT
  curl -fsSLo "$PACKER_TMP_DIR/packer.zip" "https://releases.hashicorp.com/packer/${PACKER_VERSION}/packer_${PACKER_VERSION}_linux_amd64.zip"
  unzip -q "$PACKER_TMP_DIR/packer.zip" -d "$PACKER_TMP_DIR"
  sudo -A install -m 0755 "$PACKER_TMP_DIR/packer" /usr/local/bin/packer
  rm -rf -- "$PACKER_TMP_DIR"
  trap - EXIT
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
