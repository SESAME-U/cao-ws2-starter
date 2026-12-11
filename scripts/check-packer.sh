#!/usr/bin/env bash
# Autograder helper, Workshop 2: the Packer template and the Ansible playbook
# it runs. Static checks only: nothing is built, Azure is never called.
set -euo pipefail
cd "$(dirname "$0")/.."

tpl="packer/web.pkr.hcl"
fail() { echo "FAIL: $1"; exit 1; }

grep -q '^source "azure-arm"' "$tpl" || fail "no source \"azure-arm\" block in $tpl"
grep -q '^build {' "$tpl"           || fail "no build block in $tpl"

(cd packer && packer init . >/dev/null) || fail "packer init failed"
packer fmt -check packer             || fail "packer fmt -check: run make fmt"
(cd packer && packer validate -syntax-only .) || fail "packer validate -syntax-only failed"

grep -Eq 'use_azure_cli_auth[[:space:]]*=[[:space:]]*true' "$tpl" || fail "authenticate with use_azure_cli_auth = true"
grep -Eq 'managed_image_name[[:space:]]*=[[:space:]]*local\.image_name' "$tpl" || fail "managed_image_name must be local.image_name"
grep -Eq 'managed_image_resource_group_name[[:space:]]*=[[:space:]]*local\.resource_group' "$tpl" || fail "managed_image_resource_group_name must be local.resource_group"
grep -Eq 'image_offer[[:space:]]*=[[:space:]]*"ubuntu-24_04-lts"' "$tpl" || fail "start from ubuntu-24_04-lts"
grep -q 'provisioner "ansible"' "$tpl" || fail "no ansible provisioner"
grep -q 'image.yml' "$tpl"           || fail "the ansible provisioner must run ../ansible/image.yml"
grep -q 'waagent -force -deprovision+user' "$tpl" || fail "no waagent deprovision step"

last=$(grep -o 'provisioner "[a-z-]*"' "$tpl" | tail -1)
[[ "$last" == 'provisioner "shell"' ]] || fail "the deprovision shell provisioner must be the last one"

(cd ansible && ansible-playbook --syntax-check -i localhost, image.yml >/dev/null) || fail "ansible/image.yml syntax"

echo "Packer template and playbook OK."
