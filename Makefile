cat > Makefile << 'EOF'
.PHONY: help init validate fmt fmt-check plan apply destroy output clean

ENV ?= dev

help:
	@echo ""
	@echo "terraform-aws-modules — commands:"
	@echo ""
	@echo "  make init      ENV=dev|prod   terraform init"
	@echo "  make validate                 validate all modules"
	@echo "  make fmt                      format all files"
	@echo "  make fmt-check                check formatting"
	@echo "  make plan      ENV=dev|prod   terraform plan"
	@echo "  make apply     ENV=dev|prod   terraform apply"
	@echo "  make destroy   ENV=dev|prod   terraform destroy"
	@echo "  make output    ENV=dev|prod   show outputs"
	@echo "  make clean                    remove .terraform dirs"
	@echo ""

init:
	cd environments/$(ENV) && terraform init

validate:
	@for mod in modules/*/; do \
		echo "Validating $$mod..."; \
		cd $$mod && terraform init -backend=false -input=false > /dev/null && terraform validate && cd ../..; \
	done
	@echo "All modules valid"

fmt:
	terraform fmt -recursive

fmt-check:
	terraform fmt -check -recursive

plan:
	cd environments/$(ENV) && terraform plan -out=tfplan

apply:
	cd environments/$(ENV) && terraform apply tfplan

destroy:
	cd environments/$(ENV) && terraform destroy -auto-approve

output:
	cd environments/$(ENV) && terraform output

clean:
	find . -name ".terraform" -type d -exec rm -rf {} + 2>/dev/null || true
	find . -name "tfplan" -delete 2>/dev/null || true
	find . -name ".terraform.lock.hcl" -delete 2>/dev/null || true
EOF
