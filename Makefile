#!/usr/bin/make -f
# Stickers Manager — dev workflow & packaging.
# All PHP tooling runs in smalswebtech/base-php:8.5-cli-dev via bin/dev (no local PHP).

.DEFAULT_GOAL := help
.PHONY: help build-app build-image bake up down restart ps logs \
	composer install console cc diff migrate fixtures db-reset db-shell shell test test-image

# —— Config ———————————————————————————————————————————————————————————————————
POSTGRES_USER ?= stickers
POSTGRES_PASSWORD ?= stickers
POSTGRES_DB ?= stickers
POSTGRES_PORT ?= 5432
DOCKER_IMAGE_NAME ?= zebby76/stickers-manager

# DSN for host-side tooling (cli-dev runs with --network host → published Postgres).
DSN_LOCAL = postgresql://$(POSTGRES_USER):$(POSTGRES_PASSWORD)@127.0.0.1:$(POSTGRES_PORT)/$(POSTGRES_DB)?serverVersion=16&charset=utf8
DEV      = ./bin/dev
DEV_DB   = DATABASE_URL="$(DSN_LOCAL)" ./bin/dev

help: ## Show this help
	@grep -hE '(^[a-zA-Z0-9_-]+:.*?## .*$$)|(^##)' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}{printf "\033[36m%-16s\033[0m %s\n", $$1, $$2}' | sed -e 's/\[36m##/[33m/'

## —— Packaging ————————————————————————————————————————————————————————————————
# var/cache/prod is gitignored and NOT invalidated by the commands below, so a stale one keeps
# resolving classes that no longer exist (a controller deleted in 1.4.0 kept breaking
# asset-map:compile: 'Class App\Controller\GoogleController does not exist'). Rebuild it clean.
build-app: ## Build vendor + assets (Composer + AssetMapper) for the image
	rm -rf var/cache/prod
	$(DEV) composer install --no-interaction --no-scripts --prefer-dist --optimize-autoloader --ignore-platform-req=ext-opentelemetry
	APP_ENV=prod $(DEV) php bin/console importmap:install
	APP_ENV=prod $(DEV) php bin/console asset-map:compile
	APP_ENV=prod $(DEV) php bin/console pwa:compile

build-image: build-app ## Build prd + dev Docker images locally
	docker build --target prd -t $(DOCKER_IMAGE_NAME):snapshot .
	docker build --target dev -t $(DOCKER_IMAGE_NAME):snapshot-dev .

bake: build-app ## Build via docker buildx bake (multi-arch, see docker-bake.hcl)
	docker buildx bake

## —— Local dev (compose, bind-mount) ——————————————————————————————————————————
up: ## Start the dev stack (postgres + app + adminer)
	docker compose up -d

down: ## Stop the dev stack
	docker compose down

restart: ## Restart the app container
	docker compose restart app

ps: ## Show containers
	docker compose ps

logs: ## Tail app logs
	docker compose logs -f app

## —— Composer / Symfony console ———————————————————————————————————————————————
composer: ## Run composer (ARGS="require ...")
	$(DEV) composer $(ARGS)

install: ## composer install (with dev deps, for local dev)
	$(DEV) composer install

console: ## Run bin/console (ARGS="cache:clear")
	$(DEV_DB) php bin/console $(ARGS)

cc: ## Clear Symfony cache
	$(DEV_DB) php bin/console cache:clear

## —— Doctrine —————————————————————————————————————————————————————————————————
diff: ## Generate a migration from entity changes
	$(DEV_DB) php bin/console make:migration

migrate: ## Run pending migrations
	$(DEV_DB) php bin/console doctrine:migrations:migrate --no-interaction

fixtures: ## Load data fixtures (DROPS data)
	$(DEV_DB) php bin/console doctrine:fixtures:load --no-interaction

db-reset: ## Drop, create, migrate and load fixtures
	$(DEV_DB) php bin/console doctrine:database:drop --force --if-exists
	$(DEV_DB) php bin/console doctrine:database:create
	$(DEV_DB) php bin/console doctrine:migrations:migrate --no-interaction
	$(DEV_DB) php bin/console doctrine:fixtures:load --no-interaction

db-shell: ## psql shell into the database
	docker compose exec database psql -U $(POSTGRES_USER) -d $(POSTGRES_DB)

## —— Shells / tests ———————————————————————————————————————————————————————————
shell: ## Interactive shell in the cli-dev tooling container
	$(DEV) bash

test-image: ## Run the image test suite (test/tests.bats) on zebby76/stickers-manager:snapshot, as built or pulled
	@command -v bats >/dev/null || { echo "bats is required: https://github.com/bats-core/bats-core" >&2; exit 1; }
	@bats test/tests.bats

test: ## Run the test suite (APP_ENV=test)
	APP_ENV=test $(DEV_DB) php bin/phpunit

## —— Release & Tag ————————————————————————————————————————————————————————————
# The release targets are .github/release.mk, the file every image repository I maintain shares
# (base-php holds the reference copy and describes it in docs/release-tooling.md): make
# release-prepare VERSION=x.y.z [RETAG=1], read CHANGELOG.md, then make release or make retag.
# A release is named after the application's own version, and the Composer updates are
# Renovate pull request titles, which changelog-deps.sh (Dockerfile pins) does not cover.
CHANGELOG_DEPS_TITLES = keep

include .github/release.mk
