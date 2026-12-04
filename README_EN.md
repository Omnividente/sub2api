# Sub2API Russian localization

[Русский](README.md) · [Detailed installation guide (RU)](README_RU.md) · [Upstream documentation](README_UPSTREAM.md)

Community Russian localization of [Sub2API](https://github.com/Wei-Shaw/sub2api), maintained here by [Yuri Kozhekin / Omnividente](https://github.com/Omnividente). It builds on [alt3rmann's Russian locale](https://github.com/Wei-Shaw/sub2api/pull/8838), with [smwbev's work](https://github.com/Wei-Shaw/sub2api/pull/7892) informing plural forms, date formatting and onboarding copy.

## Scope and status

- 9,043 message keys with matching English, Chinese and Russian schemas and preserved interpolation parameters.
- Refined terminology, Russian plural/date/number/currency formatting, translated inline settings and all 13 email-event labels/descriptions.
- Locale selection during sign-in and setup; accessible control names and adjustments for longer labels on smaller screens.
- Existing tests for catalog parity, message compilation, runtime selection and regional formatting.

**Source preview based on Sub2API 0.2.21.** The localization head is [`8bc47c31`](https://github.com/Omnividente/sub2api/commit/8bc47c319d127be2730f6702f240657d9f82e045). The `russian` branch adds documentation, local Docker build configuration, CI, and security dependency updates: Go 1.27.4, DOMPurify 3.5.1 and the Gorilla WebSocket fix at `v1.5.4-0.20240701034025-d67f41855da4`. It is not an official upstream release or a published prebuilt image. The separate v0.2.26 integration mentioned in the review PR is not included here.

Omnividente's changes are under review in [alt3rmann/sub2api #1](https://github.com/alt3rmann/sub2api/pull/1), building on upstream locale PR [#8838](https://github.com/Wei-Shaw/sub2api/pull/8838). The `ru-localization` review branch is kept separate from publication changes.

## Build and run

Requires Git and Docker with Compose v2. Bash commands:

```bash
git clone --branch russian --single-branch https://github.com/Omnividente/sub2api.git sub2api-ru
cd sub2api-ru
cp deploy/.env.example deploy/.env
```

Edit `deploy/.env`: replace the database password, set the initial admin email/password, and provide separate persistent random `JWT_SECRET` and `TOTP_ENCRYPTION_KEY` values (`openssl rand -hex 32` for each). Set `BIND_HOST=127.0.0.1` for local evaluation and choose your server's `TZ` (for example `Etc/UTC`). The sample defaults to `Asia/Shanghai`; UI language does not change the server timezone.

```bash
export SUB2API_RU_COMMIT="$(git rev-parse HEAD)"
cd deploy
docker compose -f docker-compose.local.yml -f docker-compose.ru.yml config --quiet
docker compose -f docker-compose.local.yml -f docker-compose.ru.yml build sub2api
docker compose -f docker-compose.local.yml -f docker-compose.ru.yml up -d --no-build
```

Open `http://localhost:8080` and select **Русский**. In PowerShell, use `$env:SUB2API_RU_COMMIT = git rev-parse HEAD` instead of `export`.

Always use both Compose files. The overlay uses a separate `sub2api-ru` Compose project and distinct names for the application, PostgreSQL and Redis containers. If running alongside an existing installation, use a fresh checkout/data directories and set a free `SERVER_PORT`, such as `9080`. The overlay builds `sub2api-ru:local` from this checkout and marks it as a source build. The standard `weishaw/sub2api:latest` image and upstream install scripts do not include this contribution. Data lives in `deploy/data`, `deploy/postgres_data` and `deploy/redis_data`.

For updates, back up your data and configuration, pull the `russian` branch with `git pull --ff-only origin russian`, refresh `SUB2API_RU_COMMIT`, then rebuild and recreate the application with both Compose files. Do not use the upstream administrative update/rollback API: those endpoints still download upstream binaries. The source-build UI hides the apply controls, but upstream version notices may remain. Do not attach a database from a newer Sub2API version to this older snapshot without checking migration compatibility.

## Limits and feedback

Built-in server email templates remain English/Chinese; their editor labels are localized. User content, legal agreements, release notes, unfamiliar provider errors and some external widgets can remain in their original language. Aliyun CAPTCHA supports English and Chinese.

[CI results](https://github.com/Omnividente/sub2api/actions/workflows/russian-localization.yml) show locale tests, frontend build and the local Docker build. Build success does not verify your server configuration or provider accounts.

[Report a localization issue](https://github.com/Omnividente/sub2api/issues/new?template=russian-localization.yml) with the screen, current text, suggested wording and commit SHA. Please credit [Omnividente/sub2api](https://github.com/Omnividente/sub2api) and the original locale authors when sharing this work.

[Glossary](frontend/src/i18n/locales/ru/GLOSSARY.md) · [Authors](AUTHORS.md) · [LGPL-3.0-or-later](LICENSE)
