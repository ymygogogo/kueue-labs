.PHONY: build test validate integration clean help new
help:
	@echo "make build [LAB=01] [LAYOUT=plain] | validate | test | new ID=06 SLUG=resource-quota | clean"
build:
	bash scripts/build.sh
validate: build
	bash scripts/validate.sh
test: validate
	bash tests/offline.sh
integration: build
	bash tests/integration.sh
new:
	bash scripts/new.sh
clean:
	rm -rf dist
