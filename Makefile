# Lab yardımcı komutları. `make help` ile listele.
SHELL := /bin/bash
IMAGE ?= gorev-api
TAG ?= dev
CLUSTER ?= devops-lab

.PHONY: help kontrol venv test lint build run scan up down logs cluster cluster-sil load helm-dev

help: ## Komutları listeler
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN{FS=":.*?## "}{printf "  %-12s %s\n", $$1, $$2}'

kontrol: ## Lab araçlarını ve sürümlerini kontrol eder
	@bash scripts/lab-kontrol.sh

venv: ## app/.venv içinde geliştirme ortamını kurar
	cd app && python3 -m venv .venv && .venv/bin/pip install -r requirements-dev.txt

test: ## Birim testleri çalıştırır
	cd app && .venv/bin/python -m pytest -q

lint: ## Kod stilini kontrol eder (ruff)
	cd app && .venv/bin/ruff check src tests

build: ## Docker imajını oluşturur (Ders 4)
	docker build -t $(IMAGE):$(TAG) --build-arg APP_VERSION=$(TAG) app

run: build ## İmajı tek başına (bellek deposuyla) çalıştırır
	docker run --rm -p 8000:8000 $(IMAGE):$(TAG)

scan: build ## İmajı Trivy ile tarar (Ders 5)
	trivy image --severity HIGH,CRITICAL $(IMAGE):$(TAG)

up: ## API + PostgreSQL + Redis'i Compose ile başlatır (Ders 5)
	docker compose -f ders-05-compose-registry/docker-compose.yml up -d --build

down: ## Compose stack'ini durdurur ve volume'ları siler
	docker compose -f ders-05-compose-registry/docker-compose.yml down -v

logs: ## Compose loglarını izler
	docker compose -f ders-05-compose-registry/docker-compose.yml logs -f

cluster: ## kind ile yerel Kubernetes cluster kurar (Ders 6)
	kind create cluster --name $(CLUSTER) --config ders-06-kubernetes-mimari/kind-config.yaml

cluster-sil: ## kind cluster'ını siler
	kind delete cluster --name $(CLUSTER)

load: build ## Yerel imajı kind cluster'ına yükler (registry'siz)
	kind load docker-image $(IMAGE):$(TAG) --name $(CLUSTER)

helm-dev: load ## Helm chart'ını dev değerleriyle kurar (Ders 8)
	helm upgrade --install gorev-api ders-08-helm-ingress/charts/gorev-api \
	  -n gorev --create-namespace -f ders-08-helm-ingress/charts/gorev-api/values-dev.yaml \
	  --set image.repository=$(IMAGE) --set image.tag=$(TAG)
