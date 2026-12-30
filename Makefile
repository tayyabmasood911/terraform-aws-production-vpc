.PHONY: fmt fmt-check validate test docs clean

fmt:
	terraform fmt -recursive

fmt-check:
	terraform fmt -check -recursive

validate:
	terraform init -backend=false
	terraform validate
	cd examples/complete && terraform init -backend=false && terraform validate

test:
	pytest -v

docs:
	@command -v terraform-docs >/dev/null 2>&1 || { echo "terraform-docs is not installed"; exit 1; }
	terraform-docs markdown table --output-file README.md --output-mode inject .

clean:
	find . -type d -name ".terraform" -prune -exec rm -rf {} +
	find . -type f -name "*.pyc" -delete
	find . -type d -name "__pycache__" -prune -exec rm -rf {} +
	find . -type d -name ".pytest_cache" -prune -exec rm -rf {} +
