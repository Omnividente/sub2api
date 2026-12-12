# Sub2API Russian localization

The published release `ru-v0.2.28-r2` brings Russian localization to Sub2API **0.2.28**. The prebuilt package targets Linux x86-64. [Download](https://github.com/Omnividente/sub2api/releases/tag/ru-v0.2.28-r2) · [Russian installation and rollback guide](README_RU.md)

`ru-v0.2.29-r2` is a local release candidate. Build instructions are in the [maintenance guide](MAINTAINING_RU.md#собрать-и-выпустить).

Russian is available at sign-in, during first-time setup and in the dashboard. The browser remembers the selected language. The work includes regional formats, plural forms, accessible control names, translated errors and fixes for longer labels on narrow screens. User-provided content, responses from providers, legal documents and the server's default email templates can keep their original language.

The release includes the binary archive, its SHA-256 checksum and build metadata. For an existing installation on upstream 0.2.28, keep the current database, configuration and data directory when replacing the application. Retain the previous binary for a same-version rollback. Get future Russian builds from this fork's releases.

The original catalog comes from alt3rmann. Yuri Kozhekin (Omnividente) maintains the adaptations and distribution. smwbev's work was a reference for Russian plural forms, date formatting and onboarding wording. [Credits](AUTHORS.md) · [Upstream documentation](README_UPSTREAM.md)
