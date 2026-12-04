<div align="center">

<img src="assets/logo.svg" alt="Sub2API" width="96" />

# Sub2API на русском

**Русификация интерфейса Sub2API: терминология, русские формы чисел, даты и адаптация длинных надписей.**

[Установка и обновление](README_RU.md) · [English](README_EN.md) · [Сообщить об ошибке перевода](https://github.com/Omnividente/sub2api/issues/new?template=russian-localization.yml) · [Исходная документация](README_UPSTREAM.md)

[![Russian localization checks](https://github.com/Omnividente/sub2api/actions/workflows/russian-localization.yml/badge.svg?branch=russian)](https://github.com/Omnividente/sub2api/actions/workflows/russian-localization.yml)
[![Language](https://img.shields.io/badge/interface-Русский-blue)](frontend/src/i18n/locales/ru)
[![License](https://img.shields.io/badge/license-LGPL--3.0-blue)](LICENSE)

</div>

Это общественная русская локализация [Sub2API](https://github.com/Wei-Shaw/sub2api), шлюза для работы с API моделей. Доработка перевода и интерфейса — **[Юрий Кожекин / Omnividente](https://github.com/Omnividente)**, на основе исходного русского каталога [alt3rmann](https://github.com/alt3rmann). Работа [smwbev](https://github.com/Wei-Shaw/sub2api/pull/7892) послужила ориентиром для склонений, дат и вводных подсказок.

**Статус: версия для сборки из исходников, на базе Sub2API `0.2.21`.** Она ещё не включена в основной проект. Для установки используйте [инструкцию русской версии](README_RU.md): стандартный образ `weishaw/sub2api:latest` не содержит эти изменения.

## Что переведено и доработано

- **9 043 ключа сообщений** с одинаковой структурой в русском, английском и китайском каталогах; параметры подстановки сохранены.
- Вход, первичная настройка, пользовательский кабинет, API-ключи, аккаунты провайдеров, группы, статистика и настройки администратора.
- Русские формы счётчиков, даты, длительности, числа, цены, подписи диаграмм и известные причины ошибок API.
- Названия и описания всех 13 событий редактора email-шаблонов; доступные имена элементов управления.
- Выбор языка на экранах входа и настройки, сохранение выбора, размещение длинных подписей на узких экранах.

Перевод использует единые [правила терминологии](frontend/src/i18n/locales/ru/GLOSSARY.md): пользователь Sub2API отличается от аккаунта провайдера, израсходованная квота — от оставшейся, базовая цена — от суммы списания.

## Как попробовать

Нужны Git и Docker с Compose v2. Сборка выполняется из этого репозитория.

```bash
git clone --branch russian --single-branch https://github.com/Omnividente/sub2api.git sub2api-ru
cd sub2api-ru
cp deploy/.env.example deploy/.env
```

Заполните `deploy/.env` по [инструкции](README_RU.md#настройка-перед-запуском), затем из корня репозитория:

```bash
export SUB2API_RU_COMMIT="$(git rev-parse HEAD)"
cd deploy
docker compose -f docker-compose.local.yml -f docker-compose.ru.yml build sub2api
docker compose -f docker-compose.local.yml -f docker-compose.ru.yml up -d --no-build
```

Откройте `http://localhost:8080` и выберите **Русский**. Данные сохраняются в каталогах `deploy/data`, `deploy/postgres_data` и `deploy/redis_data`. Для обновления этой версии применяется повторная сборка исходников; [подробности и ограничения](README_RU.md#обновление).

## Статус вклада в основной проект

| Работа | Где находится |
| --- | --- |
| Исходный русский каталог alt3rmann | [Wei-Shaw/sub2api #8838](https://github.com/Wei-Shaw/sub2api/pull/8838) |
| Доработки Omnividente | [alt3rmann/sub2api #1](https://github.com/alt3rmann/sub2api/pull/1) |
| Предыдущая работа над русскими формами и форматированием | [Wei-Shaw/sub2api #7892](https://github.com/Wei-Shaw/sub2api/pull/7892) |

Текущая публикация основана на коммите локализации [`8bc47c31`](https://github.com/Omnividente/sub2api/commit/8bc47c319d127be2730f6702f240657d9f82e045). Ветка `russian` добавляет к нему страницу проекта, способ сборки, проверку CI и обновления зависимостей безопасности (Go 1.27.4, DOMPurify 3.5.1, исправление Gorilla WebSocket). Ветка `ru-localization` остаётся источником открытого PR; `main` хранит исходный снимок проекта.

## Что остаётся на исходном языке

Пользовательские тексты, официальные соглашения, release notes, неизвестные ошибки внешних провайдеров и некоторые внешние виджеты могут отображаться на языке источника. Встроенные серверные email-шаблоны существуют на английском и китайском; локализованы подписи их редактора. Aliyun CAPTCHA поддерживает английский и китайский. Наличие 9 043 ключей не означает перевод всех возможных внешних данных.

Проверки каталогов, переключения языка и форматирования, а также сборки фронтенда и Docker доступны в [GitHub Actions](https://github.com/Omnividente/sub2api/actions/workflows/russian-localization.yml). Успешная сборка не заменяет проверку вашей конфигурации сервера и подключений к провайдерам.

## Обратная связь

Нашли неудачный перевод или обрезанную надпись? [Откройте issue](https://github.com/Omnividente/sub2api/issues/new?template=russian-localization.yml) и укажите экран, текущий текст, предлагаемый вариант и версию/коммит. Перед приложением скриншота скройте API-ключи и личные данные.

Если локализация вам пригодилась, звезда этому репозиторию поможет сохранить ссылку. При публикации обзора или инструкции укажите [Omnividente/sub2api](https://github.com/Omnividente/sub2api) и авторов перевода.

## English summary

This community contribution adds a Russian interface to Sub2API and improves terminology, plural forms, dates, number formatting, accessibility labels and mobile layouts. It builds on alt3rmann's locale, with further work by **Yuri Kozhekin / Omnividente**. The published source snapshot is based on `0.2.21`; it is not an official upstream release or a prebuilt Docker image. See the [English guide](README_EN.md), [installation guide in Russian](README_RU.md) and [review PR](https://github.com/alt3rmann/sub2api/pull/1).

## Лицензия и происхождение

Исходный проект — [Wei-Shaw/sub2api](https://github.com/Wei-Shaw/sub2api). Сохранены [LGPL-3.0-or-later](LICENSE), авторство и [исходная документация с условиями использования](README_UPSTREAM.md). Подробное распределение работы — [AUTHORS.md](AUTHORS.md).
