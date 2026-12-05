# Format requests

Things a theme needed that the Theme Kit spec does not support yet. One entry per need: what, why, the workaround used.

## automobile

### No list (repeater) field type
- **Need:** header navigation and footer links are a variable-length list of label + link pairs.
- **Why:** brand teams add, remove and reorder menu items; a fixed number of slots caps that and bloats the schema.
- **Workaround:** four numbered slots (`nav_1_label`/`nav_1_link` … `nav_4_*`), looped with `(1..4)` and a computed field name; empty slots are skipped.

### `template.unsafe_url` doesn't see `safe_url` applied in an `assign`
- **Need:** `{% assign link = fields.x | safe_url %}` then `href="{{ link }}"` is safe, but still warns.
- **Why:** the check reads only the output tag, so a theme has to apply `safe_url` twice (once to test for blank, once on output).
- **Workaround:** apply `| safe_url` on the output as well.

### `asset_url` output isn't treated as safe by `template.unsafe_url`
- **Need:** `src="{{ "logo.svg" | asset_url }}"` always produces a relative `/assets/...` URL, but warns.
- **Workaround:** `| asset_url | safe_url`.

### `{% render %}` arguments can't take filters
- **Need:** `{% render "head", canonical: record.slug | prepend: "/vehicle/" %}` is a parse error.
- **Workaround:** `assign` first, pass the variable. Standard Liquid behaviour, but worth a line in the spec's Tags section.

### No absolute site URL for canonical links and sharing
- **Need:** `<link rel="canonical">` and social meta need an absolute URL; templates only know paths.
- **Workaround:** relative canonical (`/vehicle/<slug>`). Proposal: the host supplies `site.url` (origin) at render time.

### A component can't be placed twice with different settings, or be given a record
- **Need:** the same inventory grid on home and listing with different headings; a per-item card component with brand-controlled variants.
- **Why:** `sections` are keyed by component name, so one component has one set of values per site; `{% section %}` takes no arguments.
- **Workaround:** headings live in layouts; `inventory-grid` is the component (variants, fields) and passes its values to a `vehicle-card` snippet.

### Rich text is encoded as plain text
- **Need:** an About page needs paragraphs, links and emphasis from brand teams.
- **Why:** `richtext` is encoded exactly like `text`, so a single field can't hold more than one paragraph.
- **Workaround:** `about-story` has three `paragraph_N` fields.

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

### Font tokens name fonts but nothing loads them
- **Need:** Summit picks Oswald and Harbor picks Lora, but unless the visitor has them installed both show the system font, so brands look more alike than designed (seen in the browser check).
- **Why:** a `font` token is only a name written into a CSS variable; the format has no way to ship font files per option or to load only the chosen one.
- **Workaround:** system-font fallback. Proposal: let each `font` option map to files in `assets/fonts/`, with `{% theme_styles %}` emitting `@font-face` for the chosen option only.
