# Codestar: common tasks. Run `make` (or `make help`) to list them.
.DEFAULT_GOAL := help
.PHONY: help setup up prod dev down logs ps clean monitoring \
        format lint test build check

COMPOSE      := docker compose
COMPOSE_PROD := $(COMPOSE) -f docker-compose.yml -f docker-compose.prod.yml
COMPOSE_DEV  := $(COMPOSE) -f docker-compose.yml -f docker-compose.dev.yml
COMPOSE_MON  := $(COMPOSE_PROD) -f docker-compose.monitoring.yml

FRONTEND := cd apps/frontend &&
# mvnw is not executable in git (mode 644), so run it through sh.
MVNW     := cd apps/backend && sh ./mvnw -B --no-transfer-progress

# Backend tests run against a throwaway Postgres, like the CI, never the dev database.
# Same image as docker-compose.yml, so the version is only set there.
TEST_DB      := codestar-test-db
TEST_DB_PORT ?= 55432
TEST_DB_IMAGE = $(shell awk '$$1 == "image:" && $$2 ~ /^postgres:/ { print $$2; exit }' docker-compose.yml)

help: ## List the targets
	@awk 'BEGIN { FS = ":.*## " } /^[a-zA-Z_-]+:.*## / { printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

# ── Stack ────────────────────────────────────────────────────

setup: ## Create .env from .env.example if missing
	@test -f .env || (cp .env.example .env && echo ".env created, fill in your secrets before deploying.")

up: setup ## Build and start the app locally (postgres, backend, frontend; no Caddy)
	$(COMPOSE) up --build -d

prod: setup ## Production: same stack as install.sh, with Caddy (needs DOMAIN in .env)
	$(COMPOSE_PROD) up --build -d

dev: setup ## Dev mode: frontend hot-reload, Postgres published on 5432
	$(COMPOSE_DEV) up --build -d

monitoring: ## Production stack + Prometheus/Grafana/Loki (Grafana via SSH tunnel)
	$(COMPOSE_MON) up -d

down: ## Stop all services (Caddy and monitoring included)
	$(COMPOSE) down --remove-orphans

clean: ## Stop all services and DELETE the volumes (database included), after confirmation
	@printf "This deletes every volume, the database included. Type 'yes' to continue: "; \
	  read answer; [ "$$answer" = yes ] || { echo "Aborted."; exit 1; }
	$(COMPOSE) down -v --remove-orphans

logs: ## Stream logs (Ctrl-C to quit)
	$(COMPOSE) logs -f

ps: ## Service status
	$(COMPOSE) ps

# ── Code (what the CI runs) ──────────────────────────────────

format: ## Format the frontend (Prettier) and the Java (Spotless)
	$(FRONTEND) pnpm format
	$(MVNW) spotless:apply

lint: ## Formatting checks, ESLint and type-check
	$(FRONTEND) pnpm format:check
	$(FRONTEND) pnpm lint
	$(FRONTEND) pnpm typecheck
	$(MVNW) spotless:check

test: ## Backend tests + coverage (mvn verify) against a throwaway Postgres
	@docker rm -f $(TEST_DB) >/dev/null 2>&1 || true
	@set -e; \
	  docker run -d --rm --name $(TEST_DB) -p $(TEST_DB_PORT):5432 \
	    -e POSTGRES_USER=codestar -e POSTGRES_PASSWORD=codestar -e POSTGRES_DB=codestardb \
	    $(TEST_DB_IMAGE) >/dev/null; \
	  trap 'docker rm -f $(TEST_DB) >/dev/null 2>&1' EXIT; \
	  echo "Waiting for $(TEST_DB_IMAGE) on port $(TEST_DB_PORT)..."; \
	  until docker exec $(TEST_DB) pg_isready -h 127.0.0.1 -U codestar -d codestardb >/dev/null 2>&1; do sleep 1; done; \
	  export DB_URL=jdbc:postgresql://localhost:$(TEST_DB_PORT)/codestardb DB_USER=codestar DB_PASSWORD=codestar; \
	  $(MVNW) verify

build: ## Build the frontend (next build) and the backend jar (tests skipped)
	$(FRONTEND) pnpm build
	$(MVNW) package -DskipTests

check: lint test build ## Everything the CI checks, before pushing
