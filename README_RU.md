# Установка русификации Sub2API

[Главная страница](README.md) · [English](README_EN.md) · [Обратная связь](https://github.com/Omnividente/sub2api/issues)

Эта инструкция устанавливает русскую локализацию **из исходников ветки `russian`**. Она относится к опубликованному снимку на базе Sub2API `0.2.21`; это не инструкция по обновлению существующей новой версии Sub2API до старой базы.

## Какая версия опубликована

- Исходная база: [`530c5e3a`](https://github.com/Omnividente/sub2api/commit/530c5e3a4f9c73ca2b0881191d0ef8e0d82c5484); файл `backend/cmd/server/VERSION` содержит `0.2.21`.
- Исходный русский каталог alt3rmann: [`1c31175f`](https://github.com/Omnividente/sub2api/commit/1c31175fadcda1355fb0a9d1f2a81074b99edb46).
- Доработки Omnividente: семь коммитов до [`8bc47c31`](https://github.com/Omnividente/sub2api/commit/8bc47c319d127be2730f6702f240657d9f82e045).
- Ветка `russian` добавляет к этому коду документацию, конфигурацию сборки и обновления зависимостей безопасности: Go `1.27.4`, DOMPurify `3.5.1`, Gorilla WebSocket `v1.5.4-0.20240701034025-d67f41855da4`. Они устраняют находки [GO-2026-6859](https://pkg.go.dev/vuln/GO-2026-6859), [GO-2026-6278](https://pkg.go.dev/vuln/GO-2026-6278) и [GHSA-hrxw-jjj6-2g2j](https://github.com/cure53/DOMPurify/security/advisories/GHSA-hrxw-jjj6-2g2j). Точный установленный снимок показывает `git rev-parse HEAD`.

В описании PR упоминается отдельная интеграция с `v0.2.26`. Она не входит в эту публикацию. Название промежуточного коммита про синхронизацию сообщений с `v0.2.26` не означает обновления серверной части.

## Требования

Git, Docker Engine или Docker Desktop с Compose v2, доступ к реестрам контейнеров и зависимостей. Используется корневой `Dockerfile` проекта: он сам собирает фронтенд и сервер. Проверить инструменты можно командами `git --version` и `docker compose version`.

Команды ниже рассчитаны на Bash, Linux, macOS или WSL. В Windows PowerShell замените `export SUB2API_RU_COMMIT=...` на `$env:SUB2API_RU_COMMIT = git rev-parse HEAD`; вместо `cp` можно использовать `Copy-Item`.

## Получение исходников

```bash
git clone --branch russian --single-branch https://github.com/Omnividente/sub2api.git sub2api-ru
cd sub2api-ru
cp deploy/.env.example deploy/.env
```

Не используйте для этой русификации `deploy/install.sh`, `deploy/docker-deploy.sh` или одну лишь стандартную команду `docker compose up`: они относятся к официальному upstream и могут установить версию без этих изменений.

## Настройка перед запуском

Откройте `deploy/.env` и задайте свои значения:

| Параметр | Что указать |
| --- | --- |
| `POSTGRES_PASSWORD` | Новый длинный пароль базы данных вместо `change_this_secure_password`. |
| `ADMIN_EMAIL` | Ваш адрес для начального администратора. |
| `ADMIN_PASSWORD` | Новый длинный пароль начального администратора. |
| `JWT_SECRET` | Случайный постоянный секрет. Можно получить отдельным запуском `openssl rand -hex 32`. |
| `TOTP_ENCRYPTION_KEY` | Другой случайный постоянный ключ, также `openssl rand -hex 32`. Сохраните его вместе с резервной копией конфигурации. |
| `REDIS_PASSWORD` | Пароль Redis, если он нужен в вашей конфигурации. |
| `BIND_HOST` | `127.0.0.1` для проверки с этого компьютера или локального reverse proxy; доступ с других машин настройте осознанно. |
| `SERVER_PORT` | `8080`, если порт свободен, либо выбранный вами свободный порт. |
| `TZ` | Часовой пояс сервера, например `Etc/UTC`. Он влияет на статистику и границы суток; язык интерфейса его не меняет. |

Для Linux/macOS ограничьте доступ к файлу: `chmod 600 deploy/.env`. Если у вас уже работает Sub2API, сначала сохраните резервную копию данных и конфигурации. Не подключайте базу от более новой версии к этой сборке без проверки совместимости миграций. Для первого знакомства используйте отдельное окружение с новыми данными.

## Сборка и запуск

Из корня клонированного репозитория:

```bash
export SUB2API_RU_COMMIT="$(git rev-parse HEAD)"
cd deploy

docker compose -f docker-compose.local.yml -f docker-compose.ru.yml config --quiet
docker compose -f docker-compose.local.yml -f docker-compose.ru.yml build sub2api
docker compose -f docker-compose.local.yml -f docker-compose.ru.yml up -d --no-build
```

**Всегда указывайте оба Compose-файла.** Первый описывает приложение, PostgreSQL и Redis. Второй задаёт отдельный Compose-проект `sub2api-ru` и контейнеры `sub2api-ru`, `sub2api-ru-postgres`, `sub2api-ru-redis`, а приложение переключает на локально собранный образ `sub2api-ru:local`, запрещает подмену приложения скачанным образом и задаёт `BUILD_TYPE=source`.

Для установки рядом с существующим Sub2API задайте свободный `SERVER_PORT`, например `9080`, и используйте новый каталог клона с новыми данными. Имена контейнеров отличаются от стандартной установки, но одинаковый порт использовать одновременно нельзя.

Откройте `http://localhost:8080` (или свой порт). На странице входа и первоначальной настройки доступен переключатель **Русский**. Для браузера с русским основным языком он определяется автоматически, если ранее не был сохранён другой выбор.

Проверка состояния и журналов:

```bash
docker compose -f docker-compose.local.yml -f docker-compose.ru.yml ps
docker compose -f docker-compose.local.yml -f docker-compose.ru.yml logs --tail=100 sub2api
```

При стандартных именах контейнеров проверить использованный образ можно командой `docker inspect sub2api-ru --format '{{.Config.Image}}'`: ожидается `sub2api-ru:local`. Встроенная версия сборки — `0.2.21-ru`; исходный коммит передаётся при сборке.

Compose с локальными каталогами хранит данные в `deploy/data`, `deploy/postgres_data` и `deploy/redis_data`. Файлы `.env`, секреты и эти каталоги не следует публиковать.

## Обновление

Обновляйте эту локализацию через её исходники. Сначала сохраните резервную копию базы, каталога данных и `.env`, затем из корня репозитория:

```bash
git status --short
git pull --ff-only origin russian
export SUB2API_RU_COMMIT="$(git rev-parse HEAD)"
cd deploy
docker compose -f docker-compose.local.yml -f docker-compose.ru.yml build sub2api
docker compose -f docker-compose.local.yml -f docker-compose.ru.yml up -d --no-build
```

Если есть собственные изменения в tracked-файлах, сначала разберите их отдельно; `--ff-only` не должен заменяться принудительным сбросом.

Эта сборка помечена как `source`: интерфейс не предлагает применить готовый upstream-бинарник кнопками обновления и отката. Уведомления и ссылки на новые версии оригинального проекта могут оставаться. Серверные административные API обновления/отката не изменены; **не используйте их для обновления русской сборки**, иначе возможна замена её официальным бинарником без локализации.

Переход на новую базовую версию Sub2API требует переноса изменений и повторной проверки. Простая замена образа на `weishaw/sub2api:latest` этого не делает.

## Проверки и обратная связь

[Workflow Russian localization](https://github.com/Omnividente/sub2api/actions/workflows/russian-localization.yml) проверяет существующие тесты каталогов, переключения языка, форматирования и валют, выполняет сборку фронтенда с проверкой типов и отдельную сборку Docker по этой конфигурации. Его текущий результат виден по ссылке; конфигурация CI сама по себе не означает успешного прогона.

При сообщении об ошибке укажите `git rev-parse HEAD`, размер экрана, текст и шаги воспроизведения. [Открыть issue по локализации](https://github.com/Omnividente/sub2api/issues/new?template=russian-localization.yml).

За пределами перевода остаются пользовательские тексты, часть внешних ошибок и виджетов, официальные соглашения и release notes. Подписи редактора email-шаблонов переведены, сами встроенные серверные шаблоны остаются английскими и китайскими. [Терминология](frontend/src/i18n/locales/ru/GLOSSARY.md) · [Авторы](AUTHORS.md) · [Исходная документация](README_UPSTREAM.md).
