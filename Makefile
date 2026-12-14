#!/usr/bin/make

SHELL := bash
.SHELLFLAGS := -euo pipefail -c
.DELETE_ON_ERROR:
MAKEFLAGS += --warn-undefined-variables

.PHONY: build-image doctor help images test-image version

.DEFAULT_GOAL := version

PROJECT_NAME   := pandoc
PANDOC_VERSION := $(shell awk -F= '/^ARG PANDOC_VERSION=/{print $$2; exit}' Dockerfile)
DOCKER         ?= docker

BOLD  := \033[1m
CYAN  := \033[36m
RESET := \033[0m

help: ## Show this help message
	@printf '$(BOLD)Available targets:$(RESET)\n'
	@awk 'BEGIN {FS = ":.*?## "} \
	  /^[a-zA-Z_-]+:.*?## / {printf "  $(CYAN)%-20s$(RESET) %s\n", $$1, $$2}' \
	  $(MAKEFILE_LIST)

build-image: ## Build the Docker image
	@$(DOCKER) buildx build --load \
	  --build-arg PANDOC_VERSION=$(PANDOC_VERSION) \
	  --tag $(PROJECT_NAME):$(PANDOC_VERSION) \
	  --tag $(PROJECT_NAME):latest \
	  .

images: ## List local images for this project
	@$(DOCKER) image ls $(PROJECT_NAME)

doctor: ## Show Docker context, builder, and project images
	@echo "== Docker context =="
	@$(DOCKER) context show
	@echo
	@echo "== Docker contexts =="
	@$(DOCKER) context ls
	@echo
	@echo "== Buildx builders =="
	@$(DOCKER) buildx ls
	@echo
	@echo "== Project images =="
	@$(DOCKER) image ls $(PROJECT_NAME)

test-image: build-image ## Test image by running its default command
	@$(DOCKER) run --rm $(PROJECT_NAME):latest

version: build-image ## Show container version
	@$(DOCKER) run --rm $(PROJECT_NAME):latest
