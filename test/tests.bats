#!/usr/bin/env bats
#
# The production image, through test/compose.yaml (PostgreSQL + the image). Run with
# `make test-image` (the image already built or pulled, named by STICKERS_IMAGE) or
# `make test` (build first). The CI runs it on the image a release pushed, before any tag.

COMPOSE="docker compose -f ${BATS_TEST_DIRNAME}/compose.yaml"

port() { ${COMPOSE} port app 9000 | sed 's/.*://'; }
status() { curl -s -o /dev/null -w '%{http_code}' --max-time 20 "http://127.0.0.1:$(port)$1"; }

# Waits until container $1 is healthy, at most $2 seconds.
wait_healthy() {
	local i
	for i in $(seq 1 "$2"); do
		[ "$(docker inspect -f '{{.State.Health.Status}}' "$1" 2>/dev/null)" = healthy ] && return 0
		sleep 1
	done
	docker logs "$1" >&2 2>&1 | tail -40
	return 1
}

# Starts the image like the app service, with extra docker run options, and echoes its port.
run_variant() {
	local -r name=$1
	shift
	local -r network=$(docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}' "$(${COMPOSE} ps -q database)")
	docker rm -f "${name}" >/dev/null 2>&1 || true
	docker run -d --name "${name}" --network "${network}" -p 127.0.0.1::9000 \
		-e APP_SECRET=test-secret-not-for-production -e DEFAULT_URI=http://localhost:9000 -e MAILER_DSN=null://null -e REDIS_URL=redis://redis:6379 -e NGINX_SOFT_THROTTLE_ENABLED=false \
		-e DATABASE_URL="postgresql://stickers:stickers@database:5432/stickers?serverVersion=16&charset=utf8" \
		"$@" "${STICKERS_IMAGE:-zebby76/stickers-manager:snapshot}" >/dev/null
	wait_healthy "${name}" 90
	docker port "${name}" 9000/tcp | head -1 | sed 's/.*://'
}

setup_file() {
	${COMPOSE} up -d --wait app
	wait_healthy "$(${COMPOSE} ps -q app)" 90
}

teardown_file() {
	docker rm -f stickers-test-ro stickers-test-uid >/dev/null 2>&1 || true
	${COMPOSE} down -v >/dev/null 2>&1
}

@test "the boot ran the database migrations" {
	run ${COMPOSE} exec -T database psql -U stickers -d stickers -tAc 'SELECT count(*) FROM doctrine_migration_versions'
	[ "${status}" -eq 0 ]
	[ "${output}" -gt 0 ]
}

@test "the login page is served" {
	[ "$(status /login)" = 200 ]
}

@test "an anonymous visit of the dashboard is sent to the login page" {
	run curl -s -o /dev/null -w '%{http_code} %{redirect_url}' --max-time 20 "http://127.0.0.1:$(port)/"
	[[ "${output}" =~ ^302\ .*/login$ ]]
}

@test "the assets the login page links are served" {
	local asset
	asset=$(curl -s --max-time 20 "http://127.0.0.1:$(port)/login" | grep -oE '/assets/[^"]+\.(css|js)' | head -1)
	[ -n "${asset}" ]
	[ "$(status "${asset}")" = 200 ]
}

@test "the application files outside public/ are not served" {
	for path in /.env /composer.json /config/packages/security.yaml /var/log/prod.log /src/Kernel.php; do
		[ "$(status "${path}")" = 404 ] || { echo "${path} answered $(status "${path}")"; return 1; }
	done
}

@test "the code and the templates are not writable by the runtime user or group 0" {
	run ${COMPOSE} exec -T app sh -c 'find /app/src/stickers /opt/config -path /app/src/stickers/var -prune -o \( -perm -g+w -o -user "$(id -u)" \) ! -type l -print | head -5'
	[ "${status}" -eq 0 ]
	[ -z "${output}" ] || { echo "writable: ${output}"; return 1; }
}

@test "a read-only container with the documented base-php mounts serves the login page" {
	local p
	p=$(run_variant stickers-test-ro --read-only \
		--tmpfs /opt/etc --tmpfs /opt/sbin:rw,exec --tmpfs /app/var --tmpfs /app/tmp)
	[ "$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 "http://127.0.0.1:${p}/login")" = 200 ]
}

@test "an arbitrary uid in group 0 serves the login page" {
	local p
	p=$(run_variant stickers-test-uid --user 12345:0)
	[ "$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 "http://127.0.0.1:${p}/login")" = 200 ]
}
