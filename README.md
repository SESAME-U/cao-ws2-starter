# Cloud Automation and Orchestration - Workshop 2

SESAME University, Computer Engineering, ING5. Week 7: a highly available infrastructure.

Build a web tier that survives the loss of a server:

- a **Packer** image of Ubuntu 24.04 with nginx, configured by an **Ansible** role while the image is built;
- a **Virtual Machine Scale Set** of three instances from that image, spread over **three availability zones**;
- an **Azure Load Balancer** (Standard) with an HTTP **health probe**, in front of the scale set;
- **Terraform** state in your Azure Storage account from Lab 4.

Pass test: delete an instance while you keep asking the site, and the site stays up.

Individual work. About two hours in class; you can finish until the start of the week 8 session.

## Start

1. Open this repository in a Codespace, wait for `Toolbox ready`, run `make check` (it now lists Packer).
2. `az login --use-device-code`, copy `infra/terraform.tfvars.example` to `infra/terraform.tfvars`, set `owner`.
3. `make image` first: it takes 10 to 15 minutes, work on Terraform meanwhile.
4. `make bootstrap`, then `make init`.
5. Follow the Workshop 2 handout.

The toolbox uses a smaller custom Ubuntu image to reduce build disk usage. Unlike
the default Codespaces image, its container counts toward Codespaces storage.
Docker runs inside the dev container, with its own images and containers.

## What you write

| Path | What |
| --- | --- |
| `packer/web.pkr.hcl` | the `azure-arm` source and the build (Ansible, then deprovision) |
| `ansible/` | given: the playbook and the `web` role baked into the image |
| `infra/network.tf` | given: resource group, network, firewall with a dynamic block |
| `infra/variables.tf` | given, except `instances` and its validation |
| `infra/image.tf` | the data source that reads your image |
| `infra/lb.tf` | public IP, load balancer, backend pool, probe, rule |
| `infra/vmss.tf` | the scale set |
| `infra/outputs.tf` | four outputs |
| `SUBMISSION.md` | answers |

## Grading

Autograded part, 16 points, on every push:

| Check | Points |
| --- | --- |
| `terraform fmt`: the code is formatted | 1 |
| `terraform validate`: the configuration is valid | 1 |
| Packer template and Ansible playbook: `packer fmt`, `packer validate -syntax-only`, required steps (`scripts/check-packer.sh`) | 2 |
| Load balancer, probe and rule (`tests/lb.tftest.hcl`) | 3 |
| Scale set: image, zones, backend pool, rolling upgrades, `instances` validation (`tests/vmss.tftest.hcl`) | 5 |
| Outputs (`tests/outputs.tftest.hcl`) | 2 |
| `SUBMISSION.md` complete | 2 |

Instructor part, 4 points: the pass test shown live, `make hammer` running while an instance is deleted (2), and you explain two lines of your code chosen by the instructor (2). Total 20.

The tests never touch Azure: they mock the azurerm provider. Run them yourself with `make test`.

**Before you leave:** `make destroy`, then stop your Codespace. Keep your images and your state storage until the end of chapter 1.
