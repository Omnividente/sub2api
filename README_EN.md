# Sub2API Russian localization

[Download the latest stable Russian build for Linux x86-64](https://github.com/Omnividente/sub2api/releases/latest). Select the exact RU tag on the release page and verify its checksum before installation. [Russian installation and rollback guide](README_RU.md)

Build instructions are in the [maintenance guide](MAINTAINING_RU.md#собрать-и-выпустить).

Russian is available at sign-in, during first-time setup and in the dashboard. The browser remembers the selected language. The work includes regional formats, plural forms, accessible control names, translated errors and fixes for longer labels on narrow screens. User-provided content, responses from providers, legal documents and the server's default email templates can keep their original language.

The release includes the binary archive, its SHA-256 checksum and build metadata. For an existing installation on the same upstream version, keep the current database, configuration and data directory when replacing the application. Retain the previous binary for a same-version rollback. Before changing the upstream version, test upgrade and recovery on a separate copy of the data. Get future Russian builds from this fork's releases.

The original catalog comes from alt3rmann. Yuri Kozhekin (Omnividente) maintains the adaptations and distribution. smwbev's work was a reference for Russian plural forms, date formatting and onboarding wording. [Credits](AUTHORS.md) · [Upstream documentation](README_UPSTREAM.md)
