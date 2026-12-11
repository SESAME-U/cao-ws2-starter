.PHONY: help check bootstrap init init-local image-rg image images fmt validate plan apply output state test hammer kill-one destroy destroy-images destroy-state clean

TF = terraform -chdir=infra
# The azurerm provider reads the subscription from this variable.
AZ_SUB = export ARM_SUBSCRIPTION_ID=$$(az account show --query id -o tsv) &&
OWNER = $(shell sed -n 's/^owner[[:space:]]*=[[:space:]]*"\(.*\)"/\1/p' infra/terraform.tfvars 2>/dev/null)
LOCATION ?= westeurope
V ?= 1

help:
	@echo "make check           verify the toolbox (terraform, packer, ansible, az)"
	@echo "make bootstrap       reuse or create your state storage, write infra/backend.hcl"
	@echo "make init            terraform init with the remote backend"
	@echo "make init-local      terraform init without backend (tests-only path)"
	@echo "make image V=1       build the web image with Packer (about 10 to 15 minutes)"
	@echo "make images          list your images"
	@echo "make fmt             format the Terraform and Packer code"
	@echo "make validate        terraform validate"
	@echo "make plan / apply    as usual"
	@echo "make output          show the outputs"
	@echo "make test            run the autograder tests (no Azure needed)"
	@echo "make hammer          ask the load balancer which instance answers, twice a second"
	@echo "make kill-one        delete one instance of the scale set (the pass test)"
	@echo "make destroy         delete the workshop infrastructure (keeps images and state)"
	@echo "make destroy-images  delete rg-cao-images-<owner> and every image in it"
	@echo "make destroy-state   delete the state storage (end of chapter 1 only)"

check:
	@bash scripts/check.sh

bootstrap:
	@bash scripts/bootstrap-state.sh

init:
	@test -f infra/backend.hcl || { echo "No infra/backend.hcl: run make bootstrap first (tests-only path: make init-local)"; exit 1; }
	$(TF) init -backend-config=backend.hcl $(ARGS)

init-local:
	$(TF) init -backend=false

owner-set:
	@test -n "$(OWNER)" || { echo "Set owner in infra/terraform.tfvars first."; exit 1; }

image-rg: owner-set
	az group create --name rg-cao-images-$(OWNER) --location $(LOCATION) \
	  --tags course=cao purpose=images owner=$(OWNER) -o none

image: image-rg
	cd packer && packer init . && packer build -var owner=$(OWNER) -var location=$(LOCATION) -var image_version=$(V) .

images: owner-set
	az image list --resource-group rg-cao-images-$(OWNER) --query "[].{name:name, created:tags.image_version}" -o table

fmt:
	terraform fmt -recursive infra
	packer fmt packer

validate:
	$(TF) validate -no-tests

plan:
	@$(AZ_SUB) $(TF) plan $(ARGS)

apply:
	@$(AZ_SUB) $(TF) apply $(ARGS)

output:
	$(TF) output $(ARGS)

state:
	$(TF) state list

test:
	$(TF) test $(ARGS)

hammer:
	@bash scripts/hammer.sh

kill-one: owner-set
	@vmss=$$($(TF) output -raw scale_set_name); rg=rg-cao-ws2-$(OWNER); \
	id=$$(az vmss list-instances -g $$rg -n $$vmss --query "[0].instanceId" -o tsv); \
	echo "Deleting instance $$id of $$vmss"; \
	az vmss delete-instances -g $$rg -n $$vmss --instance-ids $$id

destroy:
	@$(AZ_SUB) $(TF) destroy $(ARGS)

destroy-images: owner-set
	az group delete --name rg-cao-images-$(OWNER) --yes

destroy-state: owner-set
	@echo "This deletes rg-cao-tfstate-$(OWNER) and every state file in it."; \
	read -r -p "Type the resource group name to confirm: " answer; \
	test "$$answer" = "rg-cao-tfstate-$(OWNER)" && az group delete --name "$$answer" --yes && rm -f infra/backend.hcl

clean:
	rm -rf infra/.terraform packer/.packer.d
