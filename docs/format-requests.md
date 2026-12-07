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

## realty

### Image field defaults that point at theme assets (again)
- **Need:** `hero.image` defaults to the theme's own illustration, `realty/assets/hero-home.svg`.
- **Why:** same as `automobile`: a field default is a plain URL, not resolved like `asset_url`.
- **Workaround:** literal `/assets/hero-home.svg` in the schema default.

### A record layout can't look up a related record
- **Need:** a `property` page shows its listing agent (name, photo, phone, link to the agent's page), and the agent's full record lives in the `agents` list.
- **Why:** a layout's front matter names one `data.source`, and templates only see `records` or `record` from it. There is no way to fetch a record from another list by key.
- **Workaround:** each property embeds a summary of its agent (`agent: { slug, name, phone, photo }`), copied from `agents` by whoever produces the data. No join is faked in Liquid. Each copy can drift from the agent's own record, and the data is bigger. A second, named data source per layout, or a lookup filter by list and key, would fix it.

### An agent's page can't list the agent's properties
- **Need:** the `agent` page should show the properties that agent is selling or letting.
- **Why:** the same root as the agent lookup: the `agent` layout reads the `agents` list, so it can't see `properties`, and a list can't be filtered by a field (`agent.slug`).
- **Workaround:** the agent page links to the full listing ("See all our properties"). A second data source with a filter, such as `properties` where `agent.slug` equals the record's `slug`, would fix it.

### The contact form has nowhere to go
- **Need:** `contact-form` should deliver an enquiry; property and agent pages should prefill which home or agent it's about.
- **Why:** same as `automobile`: the format has no form endpoint and templates can't read the query string.
- **Workaround:** a complete, labelled `POST /contact` form that does nothing in `dev`. Property and agent pages link to `/contact` without context.

### Search can't filter the listing
- **Need:** `search-panel` sends type, status, bedrooms and location to `/listing`, which should show only matching properties.
- **Why:** same as `automobile`: templates can't read the query string, and front matter can't filter a list.
- **Workaround:** a complete, labelled `GET /listing` form; the listing shows every property.

### No plain-text form of captured markup
- **Need:** the meta description of a property page is built from captured snippet output (title, address, facts, price) and should be plain text.
- **Why:** captured text is encoded once; a filter such as `strip_html` turns it back into ordinary text, which is encoded again, so `&` came out as `&amp;amp;` in the meta tag. Rich text has the same rule.
- **Also:** `truncate` on captured text counts its encoded characters, so it can cut an entity in half: a title ending in `&` came out as `Penthouse &am...` in `<title>`.
- **Workaround:** `head` doesn't filter the description with `strip_html`; callers build it from plain values. Titles and descriptions are shortened with `truncatewords`, which cuts only at spaces, so an entity is never split (a title of one very long word isn't shortened at all). A filter that turns markup into plain text without re-encoding, and a `truncate` that counts decoded characters, would make this safe to write.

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
| Font tokens name fonts but nothing loads them | Self-hosted fonts per option: every option ships its `.woff2` files in `assets/fonts/`, and only the chosen fonts get `@font-face` rules. |
