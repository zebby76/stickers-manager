<!-- markdownlint-configure-file { "MD024": { "siblings_only": true } } -->
<!-- Keep a Changelog repeats "### Added" and "### Fixed" under every version, which MD024 flags by
     default. siblings_only narrows it to duplicates under the SAME parent, which is the case that
     actually signals a mistake. -->

# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.10.9]

Twig 3.32.1, which fixes four security advisories. The base image does not change.

### Changed

- update Composer dependencies (#40, #44): OpenTelemetry SDK 1.21 and OTLP exporter 1.8, PWA bundle
  1.6.2, reset-password bundle 1.27, PHPUnit 13.5.6.

### Security

- **Twig 3.32.1**, up from 3.31.1: CVE-2026-156285, CVE-2026-156286, CVE-2026-156287 and
  CVE-2026-156288 (#44).

## [1.10.8]

PHP 8.5.14 in the base-php image and Guzzle 8.8.1, two security updates. The new base also lets
nginx start on a Raspberry Pi 5 (16 KiB memory pages) without `PHP_METRICS_ENABLED=false`.

### Changed

- **base-php images updated** to their latest published digests.

### Fixed

- `deps`: base-php 8.5.14 and Guzzle 8.8.1 (security) (#43).

## [1.10.7]

Symfony 8.2.2, ux-turbo 3.9.1 and Guzzle 8.8.0, which fix the security advisories of December 2026.

### Fixed

- `deps`: Symfony 8.2.2 (security) (#42).

## [1.10.6]

nginx 1.30.9 in the base-php image, which fixes six CVEs. The application is unchanged.

### Changed

- **base-php images updated** to their latest published digests.

## [1.10.5]

### Changed

- update Composer dependencies (#34): OpenTelemetry SDK 1.19 and OTLP exporter 1.7, PWA bundle 1.6,
  PHPUnit 13.5.
- Renovate 45 and its GitHub Action v48, tooling only (#35, #36).

## [1.10.4]

### Changed

- update base-php image (#29).
- pin dependencies (#30).
- update composer (#31).
- **base-php images updated** to their latest published digests.

### Fixed

- **The image honours the base-php contract** (#32): the code and the templates belong to
  root and are read-only (they were the runtime user's and writable by group 0), and
  Symfony writes its cache, logs and share directory under `/app/var/stickers` instead of
  the code tree, so the container runs with a read-only root file system. A new image
  test suite (`test/tests.bats`) gates every release.

## [1.10.3] - 2026-11-27

### Security
- **26 Symfony and Twig advisories.** `composer audit` flagged them after 1.10.2; Symfony
  8.1.12 and Twig 3.31.1 clear them all. Among the 17 Symfony ones: login redirects and
  generated URLs that could reach another host (CVE-2026-134790, CVE-2026-133746,
  CVE-2026-133754), `access_control` rules granted by the unanimous strategy when only one
  of their attributes matched (CVE-2026-133753), Mailer's `require_tls` bypassable by a man
  in the middle (CVE-2026-133751, CVE-2026-133755), HttpClient credential and proxy leaks,
  and the Serializer not enforcing `#[Ignore]` on a discriminated class. The 9 Twig ones are
  sandbox bypasses and a missing autoescaping (CVE-2026-133771).
- **Rebuilt on base-php 8.5.13**: PHP 8.5.13, a security release (17 advisories), Composer
  2.11.3 (GHSA-374h-4mh9-7rpm), and zlib 1.4 (CVE-2026-4738). The dev stack moves to
  `base-php:8.5.13-nginx-dev` too.

### Changed
- **The base-php images are pinned by digest.** Renovate opens a pull request when one is
  republished.
- **Renovate replaces Dependabot** for the Composer and GitHub Actions updates; its weekly
  groups now get the whole Monday, as this repository's scheduled run starts hours late.
- `docker/dockerfile` 1.29.

## [1.10.2] - 2026-11-07

### Security
- **18 Symfony advisories, 11 packages.** `composer audit` flagged them after 1.10.1;
  Symfony 8.1.11 clears them all. They include bypasses of path- and method-based
  access control (CVE-2026-118514, CVE-2026-118516), client-chosen hosts in generated
  URLs, spoofable trusted proxies, Serializer local-file reads (CVE-2026-118515), an
  SSRF filter bypass in the `Ip` constraint, YAML parse-time denial of service, and
  programmatic logins skipping `checkPostAuth()`.
- **Rebuilt on the current base-php 8.5.12**, picking up cURL 8.23.0
  (CVE-2026-92392). 1.10.1 already shipped PHP 8.5.12, the PHP2Shell fix
  (CVE-2026-109618, CVE-2026-109619).
- **The dev stack no longer runs a PHP2Shell-vulnerable PHP.** `compose.yaml` pinned
  `base-php:8.5.10-nginx-dev`, older than the fix; it now pins 8.5.12.

### Changed
- Dependencies refreshed within their current ranges: Symfony UX Turbo / Stimulus 3.7,
  OpenTelemetry SDK 1.16 and OTLP exporter 1.5, PHPUnit 13.4.6.

## [1.10.1] - 2026-11-01

### Security
- **Email header injection via MIME parameter names (CVE-2026-45070).**
  `symfony/mime` 8.1.7 did not reject non-token characters in MIME parameter names,
  letting crafted input smuggle extra headers into an outgoing email (the app sends
  password-reset and registration mails). Upgraded to 8.1.10, which fixes it.
- **PHPUnit shared-temp-dir code execution (CVE-2026-119193).** Dev-only: another
  local user could get code run through PHPT coverage files in a shared temporary
  directory. PHPUnit 13.4.5 fixes it; the production image never ships PHPUnit.

### Changed
- Dependencies refreshed within their current ranges: Symfony 8.1.10, Doctrine ORM
  3.7.6, DoctrineBundle 3.3.4, reset-password-bundle 1.26.1, Flex 2.12, Guzzle 8.3.1,
  and the `idb` JS module 8.0.4.

## [1.10.0] - 2026-10-25

### Security
- **ReDoS through the `Cache-Control` request header (CVE-2026-108082).**
  `symfony/http-foundation` 8.1.6 split that header with a regular expression an attacker could make
  backtrack catastrophically, so any anonymous request — the public share page
  included — could pin a PHP worker. Upgraded to 8.1.9, which fixes it.

### Changed
- Dependencies refreshed within their current ranges: Symfony 8.1.9, Doctrine ORM
  3.7.5, Symfony UX Turbo / Stimulus 3.6, Monolog bundle 4.1, Twig 3.30,
  OpenTelemetry auto-instrumentation 1.7, PHPUnit 13.4. Guzzle (used by the Authelia
  OIDC client) moves to 8.x, which `league/oauth2-client` 2.9.1 now supports; the
  Authelia return leg is now covered by an automated test (see below).
- **The Authelia SSO return leg is tested.** `AutheliaLoginTest` drives
  `/connect/authelia` → `/connect/authelia/check` through the real OAuth2 client and
  Guzzle stack against a fake Authelia: state check, PKCE code exchange, userinfo,
  account creation / linking by email / reuse by subject, and failures sent back to
  `/login`.

### Fixed
- **A banner that could not be read would have stopped the container.** Since base-php
  runs entrypoint hooks as child processes under `bash -e -o pipefail`, the setup
  hook's `print-banner` (which fails on an unreadable path) was an unguarded failure
  that aborted the boot. It is now guarded; the hook's header comment describes the
  current contract.

## [1.9.4] - 2026-09-09

### Changed
- New startup banner in the container logs.

### Fixed
- **A published image could end up unsigned and unscanned.** The release workflow read
  the pushed manifest's digest with a single `imagetools inspect` right after pushing
  it; when the registry had not caught up yet it answered with nothing, and the empty
  value flowed on as a bare `name@` reference. Cosign then failed on an opaque parse
  error — after the image was already public — so it stayed unsigned and the Trivy job
  was skipped. The digest is now retried, validated against `sha256:<64 hex>`, and the
  step fails outright rather than handing an empty reference downstream.

## [1.9.3] - 2026-09-08

### Fixed
- **The published `-dev` image leaked warnings into its responses too.** 1.9.2 enabled
  the `opentelemetry` extension for the dev *stack* (compose) and silenced the tooling,
  but missed the `dev` stage of the Dockerfile — which is built and published as
  `:<version>-dev` by the bake matrix, and only `prd` carried the flag. That image
  served every response prefixed with the autoload warning, ahead of the doctype, and
  every JS module it served was invalid as a result. The `dev` stage now sets
  `PHP_OPENTELEMETRY_ENABLED=true` like `prd` does.

## [1.9.2] - 2026-09-08

### Fixed
- **The app runs on the upgraded base image again.** Its entrypoint no longer exports
  helpers into the environment of the setup scripts it runs, so
  `10-stickers-setup.sh` sources them itself. The read-only runtime also needs the
  whole of `/app/var` on tmpfs now, not just `/app/var/run`.
- **Warnings no longer leak into responses.** The `opentelemetry` extension ships in
  the image but is gated behind `PHP_OPENTELEMETRY_ENABLED`, which the dev stack never
  set. The auto-instrumentation package therefore warned at autoload, and the dev
  image prints warnings to STDOUT — landing *inside* every response body, ahead of the
  doctype, and breaking every served JS module. The dev stack now enables the
  extension, as the built image already did.
- **The tooling stopped warning on every command.** `bin/dev` and the CI job run in a
  container where that extension is not enabled, so they now declare
  `OTEL_PHP_DISABLED_INSTRUMENTATIONS=all`: nothing to trace from a CLI, and the
  package returns quietly instead of warning.
- **A failed release commit can no longer be mistaken for an empty one.** `make
  release` swallowed every error from `git commit -S` behind « No changes to commit »,
  so a GPG signing failure looked like a clean no-op and the release went on to tag a
  tree with no release commit in it. Only an empty working tree may skip the commit
  now; anything else stops the release.

### Changed
- **Dependencies refreshed** — 74 packages, Symfony to 8.1.6, doctrine/orm 3.7.0,
  doctrine/collections 3.1.0, ux-turbo and stimulus-bundle 3.4.0, PHPUnit 13.3.2,
  opentelemetry 1.15.0, guzzle 7.15.5, and idb-keyval 6.3.0 in the importmap. Three of
  those are major bumps of transitive packages (`doctrine/collections`,
  `google/protobuf`, `sebastian/diff`), so the suite, the Doctrine mapping, the asset
  build and the Turbo Stream endpoints were all exercised rather than trusted to
  SemVer. The dev stack is pinned to `base-php:8.5.10-nginx-dev`.

## [1.9.1] - 2026-08-29

### Changed
- **The printed sheet's left column is now just a flag.** Spelling the section out
  there was redundant — the sticker codes already carry the team (`BEL1`, `USA2`…) —
  and it cost 26mm of every row. The column is now one flag wide, scaled to the height
  of the row it labels, and solved in two passes so a dense sheet does not reserve 9mm
  to centre a 4mm flag in it. Sections that are not countries (a club, « Palmarès »,
  « Divers ») fall back to a Bootstrap Icons glyph rather than an empty box, so every
  row still carries a mark. On screen the section name and its owned/total count are
  kept, since there is width to spare there.

  The reclaimed width goes straight into the grid: on a 48×20 album with three-letter
  codes the cells widen from 7.44mm to 8.5mm and the numbers print at 5.22pt instead of
  4.57pt — 14% larger, still on a single A4 page.
- The country-name → ISO code map moved out of the Twig extension into
  `App\Service\TeamFlag`, so the sheet can reason about flags without going through
  Twig. `country_code()` keeps working unchanged, and `team_icon()` joins it.

## [1.9.0] - 2026-08-29

### Added
- **Fiche d'album à imprimer** — a paper checklist for one album, reachable from the
  album page (« Fiche à imprimer », route `/albums/{slug}/print`). Every number of the
  album is laid out as a dense grid, one block per team/section: collected stickers are
  ticked, duplicates carry how many copies are spare, and missing ones stay blank so
  they can be ticked with a pen at a swap meet. The grid stays readable in black and
  white (missing cells are dashed, not just pale).

  **The sheet always fits a single A4 page.** `App\Service\SheetLayout` solves the print
  geometry per album: it walks every column count in two arrangements (section label
  above its grid, or in a narrow left column) and keeps whichever prints the largest
  numbers. Cell width and height are solved independently, since on a dense album it is
  the page height that binds; below a legibility floor the mark moves beside the number
  instead of under it, to spend the whole cell height on one line. The height model is
  calibrated against headless Chromium over albums of 23 to 960 stickers — a standard
  48×20 album prints at ~6pt. An album too large to fit legibly says so on screen rather
  than silently spilling onto a second page.

### Changed
- **Dependencies refreshed** — doctrine/orm 3.6.8 and Symfony 8.1.1→8.1.4 across
  console, framework-bundle, http-client, twig-bridge, twig-bundle, asset-mapper,
  web-profiler-bundle and finder; `actions/checkout` moved to v7 in the workflows. All
  patch-level within the same minor, verified against the full suite before merging.

### Security
- **The published image was rebuilt on a refreshed base image**, clearing 352 of the
  356 vulnerabilities Trivy reported against it (OpenSSL 3.5.7→3.5.8, plus the
  postgresql-client and python3 packages inherited from the base). All of them came
  from the base image — this repository's Dockerfile installs no packages of its own.
  The four that remain are Go modules compiled into `gomplate`, the base image's
  start-up templating tool, which only ever runs on this repository's own config
  templates.

## [1.8.0] - 2026-08-22

### Added
- **Correlated access logs** — nginx and php-fpm now both log in logfmt and share a
  request ID (`rid`), so a single request can be followed across the two. nginx reports
  the total time and the php-fpm share separately (`dur_s` / `up_dur_s`), and tags each
  request with a traffic class (client, probe, metrics) so health checks can be filtered
  out downstream. Client IP and ray ID are read from Cloudflare (`CF-Connecting-IP`,
  `CF-Ray`).

### Changed
- **Release tooling** — `make release VERSION=x.y.z` now cuts a release (guards on branch
  and existing tags, signed commit, signed tag, push), with `retag`, `tag-restore`,
  `notes` and `build-version` for the usual follow-ups. Pushing the tag still drives the
  image build and the GitHub Release. Brings this repository in line with the other ones.

### Fixed
- **Dev and production no longer log differently** — the php-fpm log format was only set
  where the app is deployed, so the correlation above could not be observed, nor tested,
  locally. The dev stack now uses the same format.
- **A stale Symfony cache could break the asset build** — `var/cache/prod` is not
  invalidated by `make build-app`, so an outdated one kept resolving a controller removed
  in 1.4.0 and `asset-map:compile` aborted. It is now purged before the assets are built.

### Security
- **Guzzle updated to 7.15.3** — clears six advisories, one of them high
  (`CVE-2026-69246`, a noncanonical host bypassing host-based checks). Guzzle is pulled
  in by the OIDC login client, so it sits on the authentication path. doctrine-bundle and
  pwa-bundle were updated alongside it, which also removes the remaining Symfony 8.1
  deprecation notices raised while compiling assets.

## [1.7.1] - 2026-06-30

### Changed
- **Framed checklist sections** — on an album page each team / country / section
  (groups, knockout, palmarès…) is now wrapped in its own bordered card with a tinted
  header strip, so the sections stand out from one another at a glance. Completed
  sections get a mint frame. The live per-section Turbo Stream updates still work.
- **Public share page: clearer & printable** — added a quick legend (doublon to swap
  vs. missing sticker) and a "Imprimer la liste" button. A print style sheet drops the
  navbar, footer, buttons and forms, keeps the colours, and avoids splitting a card
  across pages — handy for taking a paper want/swap list to a meet.

## [1.7.0] - 2026-06-23

### Added
- **Admin trades panel** (`/admin/trades`, ROLE_ADMIN) — an overview of every trade
  proposal on the site with status filter pills (and per-status counts), participants,
  give/receive counts and dates, plus moderation actions (cancel an open proposal,
  delete one). Linked from the admin menu.
- **Per-album trade radar** — each album page now shows a "Radar d'échange" panel
  ranking other collectors by how many stickers you're still missing here they hold
  as spares, with their reputation, a sample of the numbers, and a one-click
  pre-filled "Proposer un échange" link. Computed in two batched queries (no N+1).
- **"Pack opening" bulk entry** — on an album's checklist you can now type a whole
  batch of sticker numbers (space/comma separated, with numeric ranges like
  `103-108`, and repeats counting as extra copies) and add them all in one go. Each
  affected sticker, the album progress and the touched team headers update live via a
  single Turbo Stream, with a recap of how many were added and any unknown numbers.

### Changed
- **Échanges page is now a real management area** — your incoming and outgoing
  proposals are merged into one "Mes échanges" list (direction marked, with
  give/receive counts and dates) that you can filter by status (pending, accepted,
  completed…) with per-status counts.

### Fixed
- **Checklist spacing** — the owned-counter and decrement badges overhang each cell,
  and with the tight grid gutter they overlapped neighbouring stickers; the grid now
  has more breathing room and the badges sit slightly tighter.

## [1.6.0] - 2026-06-23

### Changed
- **Refined "16-bit editorial" visual theme** — same pixel/retro spirit (Press Start
  2P / VT323 fonts, flags, dot-grid background), but lighter and more precise: thin
  1px cool grey-blue borders instead of heavy 3px ink, gently rounded corners, soft
  diffuse shadows, a powder-blue field, and a desaturated palette (amber instead of
  bright gold, plus a mint accent). The header is cleaner with the active tab
  underlined, and the **"Mes doublons"** page is now a responsive auto-fit grid of
  cards (flag + code + amber "X en trop" action). Theming stays centralised on the
  existing Bootstrap variables — no new build tooling.

## [1.5.1] - 2026-06-23

### Security
- **Bumped `guzzlehttp/guzzle` (7.11.0 → 7.12.3) and `guzzlehttp/psr7`
  (2.11.0 → 2.12.3)** to clear three moderate Dependabot advisories (dot-only cookie
  domains matching all hosts, silent HTTPS-proxy downgrade to cleartext, and CRLF
  injection in HTTP start-line serialization). These are transitive dependencies of
  `league/oauth2-client` (the Authelia OIDC flow); only `composer.lock` changed.

## [1.5.0] - 2026-06-23

### Added
- **Per-team progress on the album checklist** — each team/section header now shows
  how many stickers you own out of the total, the number still missing
  ("X manq.") and a thin completion bar, so you can see at a glance which teams are
  nearly done. The team header updates live (Turbo Stream) when you add/remove a
  sticker, alongside the album totals.
- **Achievement badges (trophies)** — a "Trophées" section on your profile shows
  earned and still-locked achievements (with progress) derived from your collection
  and trades: first album followed, 100 stickers owned, album completed, 3 albums
  completed, a full team collected, 50 duplicates, first trade and 10 trades. Earned
  badges also appear on your public share page. Computed on the fly, no extra storage.
- **Trade reputation** — a small chip shows how many trades a collector has
  completed, with a "Fiable" (reliable trader) check above 5 completed trades. It
  appears next to candidate partners on the Échanges page (fetched in one query, no
  N+1), on the proposal page, on your profile and on the public share page — so you
  can see at a glance who is an active, trustworthy trader.
- **Enriched public wishlist** — the public share page (`/u/{token}`) now has a
  "Propose-moi un échange" button that deep-links straight into the trade flow with
  the owner, where the give/receive lists are already computed and pre-checked. Each
  team section also shows a count of missing/duplicate stickers. The page stays
  cacheable and works for anonymous visitors (they are sent through login first).

## [1.4.0] - 2026-06-11

### Changed
- **Replaced Google SSO with the self-hosted Authelia SSO** (OIDC, `auth.zebbox.net`).
  The login page now offers a "zebbox SSO" button instead of Google; accounts created
  through Authelia are **auto-approved** (identities are already curated in Authelia).
  `form_login` (email + password) and the moderated `/register` flow are unchanged.
  - App config: generic OIDC client (`OIDC_ISSUER`/`OIDC_CLIENT_ID`/`OIDC_CLIENT_SECRET`),
    `App\Security\AutheliaAuthenticator`, `/connect/authelia[/check]`.
  - DB: `user.google_id` → `user.authelia_id` (migration `Version20260611120000`).
  - Requires registering a confidential OIDC client in Authelia (redirect
    `https://<host>/connect/authelia/check`, scopes `openid profile email groups`,
    `userinfo_signed_response_alg: none`).

## [1.3.4] - 2026-06-07

### Fixed
- **PWA service worker failed to register** (the page-side `workbox-window` 404'd
  because Workbox was loaded from the CDN but the helper resolved it locally), so the
  app wasn't actually installable. Host Workbox + workbox-window + idb locally
  (`use_cdn: false`), compiled by `pwa:compile`.

## [1.3.3] - 2026-06-07

### Fixed
- **Login (and form submissions) appeared to require a manual refresh.** Behind the
  Cloudflare Tunnel the app saw the request as HTTP and generated `http://` redirects;
  Turbo's `fetch` to that URL was blocked as mixed content on the HTTPS page, so the
  page never updated. The app now trusts the reverse proxy and the forwarded scheme
  (`trusted_proxies` + `trusted_headers`), and Traefik forwards `X-Forwarded-Proto:
  https` for the public host — so redirects are https and Turbo works. (This was the
  real cause; the 1.3.1/1.3.2 service-worker fixes were unrelated red herrings.)

## [1.3.2] - 2026-06-07

### Fixed
- Serve the PWA **service worker and manifest with `Cache-Control: no-cache`** so a
  CDN/browser can't pin an outdated service worker (Cloudflare was edge-caching
  `/sw.js` for hours, which kept the 1.3.1 fix from reaching clients). The manifest
  is now also served with the correct `application/manifest+json` MIME type.

## [1.3.1] - 2026-06-07

### Fixed
- **PWA service worker served stale HTML**, so a login (or a wrong-password error)
  only appeared after a manual refresh. Navigations now use **NetworkFirst** instead
  of StaleWhileRevalidate — pages are fetched fresh when online and only fall back to
  cache when offline. The worker also activates immediately (`skip_waiting`) and drops
  its old caches.

## [1.3.0] - 2026-06-07

### Added
- **Installable PWA**: web app manifest, a Workbox-based service worker (offline
  shell + asset/image caching), app icons (8 sizes + maskable) and Apple touch
  icons. The app can be added to the home screen on Android/iOS and stays usable
  offline for already-visited pages.

### Changed
- **Touch-friendly checklist**: owned stickers now show a − button to remove a
  copy, so decrement works on phones/tablets (there is no right-click on touch).
  Tap still adds +1; on desktop left-click +1 / right-click −1 are unchanged.

## [1.2.0] - 2026-06-07

### Changed
- **HTTP sessions and the application cache (Doctrine result cache) now live in
  Valkey** (Redis-compatible, BSD-licensed) in production, instead of PostgreSQL
  and the in-container filesystem. Sessions survive restarts and the cache stays
  **warm across scale-to-zero cold starts**, while offloading session churn from
  the database. Dev/test keep file-based sessions and a filesystem cache.

### Removed
- The `sessions` PostgreSQL table (superseded by Valkey) — dropped via migration.

## [1.1.0] - 2026-06-07

### Added
- **Password reset** — self-service "forgot password" flow with an e-mailed,
  single-use, expiring link (`symfonycasts/reset-password-bundle`). Account
  existence is never revealed.
- **Version footer** — the running version is shown on every page (sourced from
  the deployed image tag in production).

### Changed
- **HTTP sessions are now stored in PostgreSQL** (`PdoSessionHandler`) so they
  survive container restarts — important on the read-only, tmpfs-backed runtime
  and behind scale-to-zero.

## [1.0.0] - 2026-06-06

First public release.

### Added
- **Collections** — follow albums, mark stickers as owned, track quantities.
- **Duplicates** — copies beyond the first are swappable doubles.
- **Statistics** — completion progress and a packs-needed estimate
  (coupon-collector formula).
- **Swaps** — trade proposals (give / receive) with a
  `pending → accepted → completed` flow.
- **Public share page** — tokenized, cacheable page listing a collector's
  missing stickers and duplicates (`/u/{token}`), no login required.
- **Accounts & roles** — moderated sign-up, admin user management, optional
  Google SSO.
- **Checklist UX** — Turbo Streams (left-click +1 / right-click −1) with an
  animated counter; client-side search & filters.
- **Album import** — JSON (full album) or CSV (stickers), web (`/albums/import`)
  and CLI (`app:album:import`).
- **Pixel / retro UI** theme with DiceBear pixel-art avatars.

### Packaging & operations
- Runs on the `smalswebtech/base-php` image (PHP 8.5, nginx + php-fpm,
  read-only root filesystem).
- FastCGI micro-cache, rate limiting and security headers wired in the vhost.
- Prometheus metrics and OpenTelemetry tracing (auto-instrumented).
- Multi-arch image (linux/amd64 + linux/arm64), **cosign**-signed and
  **Trivy**-scanned.

### CI/CD
- GitHub Actions: lint + PHPUnit, `docker buildx bake` (native per-arch build →
  push by digest → manifest merge), cosign signing, Trivy scan, automated
  GitHub Release, scheduled run cleanup, grouped Dependabot updates.
