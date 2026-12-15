# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed — SemanticSchemas 0.4.0

The bundled SemanticSchemas moves from 0.3.0 to [0.4.0](https://github.com/labki-org/SemanticSchemas/releases/tag/v0.4.0).

- `action=semanticschemas-validate` returns the schema validation report as JSON without writing anything. It needs `semanticschemas-view`, which the `basic` grant now includes.
- `action=semanticschemas-generate` regenerates templates and forms through the API (POST, CSRF token, the `semanticschemas-generate` and `edit` rights). A new grant, `semanticschemas-generate`, lets bot passwords and OAuth consumers use it together with an edit grant.
- `maintenance/regenerateArtifacts.php` runs the same code as the special page and the API. It records the schema state only after a fully successful run, and exits non-zero when any category, form or the state save fails.

After upgrading a wiki, run `maintenance/run.php update --quick`, then regenerate all SemanticSchemas templates (`php extensions/SemanticSchemas/maintenance/regenerateArtifacts.php`) and run the job queue. Bot passwords that should regenerate need the `semanticschemas-generate` grant added in Special:BotPasswords.

## [0.5.5]

- Bundles VectorSearch 0.7.0. The semantic map is built and stored by the job queue, so it works on wikis of any size and opens without waiting for a build; on sites with Semantic MediaWiki it lists a selected page's typed relations. No schema change or rebuild; the `wiki-jobrunner` service runs the new map jobs after it restarts with the new image.

## [0.5.4]

- Bundles VectorSearch 0.6.0. Structured indexing can now group schema descriptions, fields and parents on category pages. After upgrading a site with structured indexing enabled, reconcile the index and run the job queue.

## [0.5.3]

### Changed — VectorSearch 0.5.0

The bundled VectorSearch moves from 0.1.2 to [0.5.0](https://github.com/labki-org/VectorSearch/releases/tag/v0.5.0).

- [0.2.0](https://github.com/labki-org/VectorSearch/releases/tag/v0.2.0) adds `Special:VectorSearch/Map`, a semantic map of the whole wiki. Building the map compares every pair of pages; `$wgVectorSearchMapMaxPages` (default 500) caps its cost.
- 0.3.0 indexes table rows and `{{Name/subobject}}` entries as their own chunks when `$wgVectorSearchIndexStructuredValues` is enabled.
- [0.4.0](https://github.com/labki-org/VectorSearch/releases/tag/v0.4.0) lets search and the map work without a logged-in account for any group holding the `vectorsearch` right, so a public wiki can open them to anonymous visitors with rate limits. The map now follows the skin's controls and colours.
- [0.4.1](https://github.com/labki-org/VectorSearch/releases/tag/v0.4.1) keeps the map cached for a day instead of about a minute when it takes more than seven seconds to build, and builds it about 2.5× faster.
- [0.5.0](https://github.com/labki-org/VectorSearch/releases/tag/v0.5.0) adds a 3D view of the map (`?view=3d`), turned by dragging. The map API now returns a third starting coordinate, so cached maps are rebuilt once after upgrading.

Upgrading needs no schema change. Wikis with structured indexing enabled must rebuild the index with `php maintenance/run.php "$PWD/extensions/VectorSearch/maintenance/ReconcileIndex.php" --all --queue` and run the job queue. Until then, search and the map show only re-embedded pages. Wikis using the default policy need no rebuild.

### Changed — SemanticSchemas pinned to v0.3.0

`extensions-git/sources.txt` now pins [SemanticSchemas v0.3.0](https://github.com/labki-org/SemanticSchemas/releases/tag/v0.3.0) instead of the moving `feature/dispatcher-bakes-display-schema` branch, so each image build gets the same code. 0.3.0 generates an editable `Template:<Category>/display` per category and removes display features that were unused (render templates, field-level subobject display templates, the runtime `Category/*` display templates).

After upgrading a wiki, run `maintenance/run.php update --quick`, then regenerate all SemanticSchemas templates (`php extensions/SemanticSchemas/maintenance/regenerateArtifacts.php`) and run the job queue. Pages look the same before and after regenerating. Regeneration reports any `/display` template it keeps because someone customized it.

### Added — VectorSearch bundled (opt-in)

The image now ships [VectorSearch](https://github.com/labki-org/VectorSearch) in `extensions/VectorSearch`. It is not loaded by default, so existing wikis are unchanged. Sites on MariaDB 11.8.10 or later can load and enable it from `LocalSettings.user.php`; see `docs/vectorsearch.md`.

### Changed (breaking) — forum extracted into its own extension

The bundled forum block previously inline in `mediawiki/extensions.platform.php` has been extracted into a standalone MediaWiki extension at https://github.com/labki-org/DiscussionForum and registered via `extensions-git/sources.txt`. The platform now loads the feature with a single `wfLoadExtension('DiscussionForum')`. The extension repo also picks up the work that was open as PR #74 (watchlist subscription fanout) and ships a new workaround for an upstream DiscussionTools bug that suppresses auto-subscribe whenever `$wgLocaltimezone != 'UTC'`.

User-facing renames consuming wikis (and any consuming SchemaSync templates) must apply at cutover:

- CSS class `.labki-forum-new-post-btn` → `.discussionforum-new-post-btn`
- Data attribute `data-labki-forum-new-post` → `data-discussionforum-new-post`
- Landing wrapper class `.labki-forum-landing` → `.discussionforum-landing`
- ResourceLoader modules `ext.labki.forum{,.styles}` → `ext.discussionforum{,.styles}`
- Job name `labkiForumDTAnnotate` → `discussionForumAnnotate` (drain the old queue before deploy: `php maintenance/run.php runJobs.php --type labkiForumDTAnnotate`)

Unchanged across the rename so existing on-wiki `#ask` queries and SMW data keep working:

- SMW property labels (`Has forum`, `Topic subject`, `Topic starter`, `Comment count`, `Participant count`)
- SMW property internal IDs (`___forum_*`) — no `rebuildData.php` needed

For wikis with pre-existing forum topics (saved before `wfLoadExtension('DiscussionForum')` lands), run the backfill maintenance script once after deploy to re-emit DT-derived properties:

```
php maintenance/run.php extensions/DiscussionForum/maintenance/backfillForumAnnotations.php
```

Full migration notes in [`docs/labki-forum.md`](docs/labki-forum.md), which is now a pointer stub at the platform side.
- Custom Tweeki skin theme with academic color palette and layout defaults
- CONTRIBUTING.md with contributor guidelines
- CHANGELOG.md for tracking releases
- CI badges in README
- Surface and elevation design tokens (`--labki-surface`, `--labki-surface-1`, `--labki-surface-2`, `--labki-shadow-sm`, `--labki-shadow-md`) — schema bundles and per-wiki CSS compose against these and flip cleanly with theme. The surface ramp is parametric: re-tune by changing `--delta-lightness-surface` in `tokens-theme-base.less`.
- Right sidebar collapse drawer: `labki-tweeki.js` injects a viewport-anchored pull-tab button that toggles `body.sidebar-collapsed`; state persists in `localStorage["labki.sidebarCollapsed"]`.
- Page-actions relocation: the action-button cluster (Edit, History, …) is lifted out of `#sidebar-right` and re-anchored at the top-right of the content card, so it stays visible when the sidebar is collapsed and on narrow windows.
- `<html>` is tagged with `is-anon` or `is-logged-in` so per-wiki CSS can render login-conditional UI without a DOM round-trip.
- TemplateStyles extension (bundled with MediaWiki 1.44) loaded by default. Schema bundles can now ship per-template CSS via `<templatestyles src="Template:Foo/styles.css" />` without requiring site-wide `editsitecss` rights for deploy bots.
- Canonical `skin-theme-clientpref-{day|night}` class on `<html>`, applied alongside `data-bs-theme` by both the inline head-script and `setTheme()`. Lets MediaWiki core, Codex components, and any night-mode-aware extension hook in via the upstream-canonical signal without per-element overrides on our side.
- MediaWiki Codex dark-token coverage via `.cdx-mode-dark()` — `tokens-theme-dark.less` imports `mediawiki.skin.codex-design-tokens/theme-wikimedia-ui-mixin-dark.less` and calls the upstream mixin (the same pattern Vector 2022 and Minerva use), redefining `--color-base`, `--background-color-base`, etc. under our dark selector so OOUI / Codex components (Special:Preferences tabs, Special:Search namespace tabs, OOUI dialogs) flip in dark mode without per-component rules. Codex's own `theme-wikimedia-ui-mode-dark.css` isn't loaded by Tweeki; this mixin is the bridge, and tracks Codex bumps automatically.
- Dark-mode coverage for MediaWiki content surfaces that core / Tweeki paint with literal hex values from compiled LESS `@token` (no runtime variable to redefine): wikitable bodies (not just headers), inline `<code>` / `<kbd>` / `<samp>`, `<pre>` blocks, `<hr>`, image thumbnail frames, MediaWiki message boxes, diff tables, the SMW factbox (header + property-name + values), the edit-page footer panel (`.editOptions`, `#editpage-copywarn`), Special:Search namespace tabs, Special:Specialpages legend, the Preferences sticky save bar, Echo `Special:Notifications` (toolbar wrapper, notification cards, page-filter sidebar selection), and the VisualEditor save dialog "Watch this page" row. All token-driven so they flip with theme.
- SyntaxHighlight (Pygments) dark-mode treatment: the gutter behind line numbers (painted via inset `box-shadow` on the `<pre>`, not `background-color`) now uses the subtle-surface token and flips with theme. Also fixes a layout bug where our generic `#content pre` padding was overriding SyntaxHighlight's `padding-left: 3.5em` reservation, causing line numbers to overlap the first character of code.
- Redlink fix and blockquote styling for the Tweeki theme. Bootstrap's Reboot was zeroing `<blockquote>` margins; redlinks were being overridden by the `#content a` accent rule. Both addressed via scoped overrides using existing tokens.
- Print-mode reset: `@media print` redefines the `--labki-*` and Codex token palettes back to light values, regardless of `[data-bs-theme]` / `skin-theme-clientpref-night`. Hides chrome (sidebar toggle, theme toggle, navbar, footer, page-actions) so paper output isn't cluttered or wasteful.

### Changed
- Default skin is now Tweeki (was vector-2022). Tweeki is the curated labki experience and carries platform-specific chrome (`labki-tweeki.less` / `labki-tweeki.js` — theme toggle, sidebar drawer, page-actions relocation, login-state classes, LABKI-LOGIN / LABKI-THEME-TOGGLE nav elements). Vector and Citizen remain loaded; users can switch via Special:Preferences. Existing users with a saved skin preference are unaffected.
- Theme stylesheet refactored from a single `labki-tweeki.css` into a Citizen-style trio: `labki-tweeki.less` (rules) + `tokens-theme-base.less` (light tokens) + `tokens-theme-dark.less` (dark tokens + Codex mirror). Tokens are declared in OKLCH for perceptual uniformity; the dark theme overrides only lightness values so the palette is a parametric mirror of the light palette rather than a hand-tuned alternative. SchemaSync TemplateStyles already consume `var(--labki-*)` with literal fallbacks, so this is a backing change with no template-side migration.
- `compose/docker-compose.dev.yml` now also live-mounts `mediawiki/` so edits to platform PHP config (skins.platform.php, extensions.platform.php, LocalSettings.base.php) take effect without an image rebuild.

### Changed
- **Labki Forum — `Comment count` / `Participant count` / `Topic starter` now driven by DiscussionTools' `CommentParser`** instead of a wikitext regex. The original `ParserAfterParse` annotator counted `(UTC)` signature timestamps via regex, which silently undercounted on any wiki with a non-UTC `$wgLocaltimezone` (signatures end in `(PDT)` / `(PST)` / `(EST)` / etc.) — reproduced on miniscope.org, where `Forum:Home` reported `0 Replies` on topics with real ones. The new flow defers the DT parse: `PageSaveComplete` schedules a `labkiForumDTAnnotateJob`, the job runs DT's `parseRevisionParsoidHtml`, caches `{count, people, starter}` in `MainObjectStash`, and runs `RefreshLinksJob` inline. `ParserAfterParse` then reads the stash and contributes the three DT-derived properties through SMW's normal parser-data channel, so any subsequent re-parse (purge, cache eviction) re-emits the same locale-correct values. Counts now match exactly what DT itself shows in its bell / subscription UI, and `Has forum` / `Topic subject` remain title-derived as before. Backfill existing topics by running `php maintenance/runJobs.php` (or just edit each topic once). See [`docs/labki-forum.md`](docs/labki-forum.md) "DT-derived counts land asynchronously" for the full timing model and failure modes.

### Removed
- Timestamp-localization JavaScript in `labki-tweeki.js`. The string-rewrite was overriding MediaWiki user date preferences with a hardcoded format. Date display now defers to SMW query authors (`?Date`, `?Date#-F[...]`) and MediaWiki preferences.
- `--labki-warning` and `--labki-radius` design tokens — defined but unreferenced anywhere in the codebase.
- **WikiForum extension**. Replaced by the new bundled Labki Forum module (DiscussionTools-based). Removed from `extensions-git/sources.txt` and `mediawiki/extensions.platform.php`.

### Notes
- A future MediaWiki version is expected to ship a `darkmode-override()` LESS mixin (currently absent in 1.44.5) for skins to wrap per-element dark-mode overrides while waiting for upstream Codex migration. Adopt once available; until then the per-element rules in `labki-tweeki.less` carry the same intent in plain LESS.

## [0.1.0] - 2026-01-13

### Added
- Initial platform image based on MediaWiki 1.44
- Layered configuration system (bootstrap.php, LocalSettings.base.php, extensions.platform.php)
- Curated extension set: SemanticMediaWiki, PageForms, Maps, Mermaid, and more
- Git-based extension installation (MsUpload, Lockdown, WikiForum, ConfirmAccount, Citizen)
- Docker entrypoint with auto-install and update.php support
- Development harness (`compose/docker-compose.dev.yml`)
- CI/CD with smoke tests and GHCR publishing
- Technical contract documentation (`docs/contract.md`)
- Extension development guide (`docs/extension-dev-guide.md`)
