# Sub2API на русском

Неофициальная сборка Sub2API с русским интерфейсом. Готовый пакет предназначен для Linux x86-64.

[Скачать релиз](https://github.com/Omnividente/sub2api/releases/latest) · [Установка и откат](README_RU.md) · [English](README_EN.md)

[![CI](https://github.com/Omnividente/sub2api/actions/workflows/backend-ci.yml/badge.svg?branch=ru-stable)](https://github.com/Omnividente/sub2api/actions/workflows/backend-ci.yml) [![Security Scan](https://github.com/Omnividente/sub2api/actions/workflows/security-scan.yml/badge.svg?branch=ru-stable)](https://github.com/Omnividente/sub2api/actions/workflows/security-scan.yml)

Русский можно выбрать на странице входа, в мастере настройки и в рабочем интерфейсе. Выбор сохраняется в браузере. Переведены основные экраны пользователя и администратора, настройки, уведомления и известные ошибки. Интерфейс использует русские формы числительных и региональные форматы. Пользовательские данные, ответы внешних сервисов, юридические документы и серверные шаблоны писем сохраняют исходный язык.

## Скриншоты

### Системные настройки

![Панель администратора Sub2API с системными настройками на русском](docs/screenshots/ru-admin-settings.png)

### Мастер настройки на телефоне

![Первый шаг мастера настройки Sub2API на русском, подключение PostgreSQL](docs/screenshots/ru-setup-mobile.png)

## О русификации

За основу я взял русский перевод от [alt3rmann](https://github.com/alt3rmann), который существенно переработал, дополнил и адаптировал к актуальным версиям Sub2API. При работе над региональным форматированием также использовал наработки [smwbev](https://github.com/smwbev).

Моя цель — сделать русский интерфейс полноценной частью Sub2API, а не просто переводом отдельных строк. Я поддерживаю актуальность локализации, совершенствую терминологию, адаптирую интерфейс и проверяю изменения в собственной рабочей среде.

До включения русского языка в официальный проект здесь будут публиковаться готовые русифицированные сборки.

— [Omnividente](https://github.com/Omnividente)

[Авторы и источники](AUTHORS.md) · [Предложение добавить русский язык в Sub2API (PR #9310)](https://github.com/Wei-Shaw/sub2api/pull/9310)

[Документация Sub2API](README_UPSTREAM.md) · [Правила сопровождения](MAINTAINING_RU.md) · [Сообщить об ошибке перевода](https://github.com/Omnividente/sub2api/issues/new?template=russian-localization.yml)
