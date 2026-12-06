# Format requests

Things a theme needed that the Theme Kit spec does not support yet. One entry per need: what, why, the workaround used.

## automobile

### No forms or request context
- **Need:** `search-panel` and the contact form must submit somewhere; the contact page should know which vehicle "Ask about this vehicle" came from; the listing should filter by the search query.
- **Why:** the format defines no form endpoint, no lead delivery, and templates can't read the query string.
- **Workaround:** static forms (`GET /listing`, `POST /contact`) that render correctly but do nothing in `dev`; the listing ignores `q`, `body` and `max_price`.

### Image field defaults that point at theme assets
- **Need:** `hero.image` default must be a theme asset, but field values are plain URLs, so the default hard-codes `/assets/hero.svg`.
- **Workaround:** literal `/assets/...` path in the schema default. Would break if the host serves assets elsewhere; a default that is resolved like `asset_url` would fix it.

### `guardrails.contrast` is not enforced
- **Need:** a brand team can pick token colours that fail WCAG AA; nothing warns them.
- **Workaround:** contrast checked by hand for the three sample brands (all pairs pass 4.5:1). The README tells brand teams to check.

### Font files aren't shipped yet
- **Need:** Summit picks Oswald and Harbor picks Lora, but unless the visitor has them installed both show a generic font, so brands look more alike than designed.
- **Status:** format v1 now supports self-hosted fonts per option (`files` in a `font` option, `@font-face` for the chosen option only). The theme uses option objects for their `fallback` (Merriweather and Lora fall back to `serif`) but ships no `.woff2` files yet: bundling third-party fonts needs a licensing decision (all options are SIL Open Font License fonts) and an `ATTRIBUTION.md` entry per font.

## Resolved in format v1

Settled by the Theme Kit's decision 0003 and used by `automobile`:

| Request | Now |
|---|---|
| No list (repeater) field type | `list` fields: `site-header.nav`, `site-footer.links`, `testimonials.quotes`. The numbered slots are gone. |
| `template.unsafe_url` doesn't see `safe_url` applied in an `assign` | Recognised; links are filtered once, in the `assign`. |
| `asset_url` output isn't treated as safe | Recognised; `\| asset_url \| safe_url` is now just `\| asset_url`. |
| `{% render %}` arguments can't take filters | Documented in the spec's Tags section; still `assign` first. |
| No absolute site URL for canonical links and sharing | `site.url` and `absolute_url`: `head` writes an absolute canonical link and `og:url` when the host supplies the address. |
| A component can't be placed twice with different settings, or be given a record | Section ids (`inventory-grid` as `home-inventory`) and data arguments (`{% section "vehicle-card", vehicle: vehicle %}`; the card is now a component with variants). |
| Rich text is encoded as plain text | `richtext` is a Markdown subset: `about-story.body` replaces `paragraph_1…3`. |
