# realty

A real-estate theme for agencies that sell and let homes, built on the Opervia Theme Kit format v1 with no format changes.
One set of templates; brand teams change the look through tokens, variants and fields only.

## Layouts

| Layout | Type | Shows |
|---|---|---|
| `home` | list, 6 records | hero, search panel, featured properties (`property-grid` placed as `home-featured`), about story, amenities, testimonials |
| `listing` | list, 48 records | count, search panel (placed as `listing-search`), every property |
| `property` | record by `slug` | status, title, address, price, gallery, facts, description (Markdown), features, key facts, enquiry panel, the listing agent (`agent-card` placed as `property-agent`), amenities (placed as `property-amenities`) |
| `agent` | record by `slug`, from `agents` | `agent-profile` (name as `<h1>`, photo or initials, phone, email, bio in Markdown, languages, areas), link to the listing, a testimonial (placed as `agent-testimonials`) |
| `contact` | list of `agents`, 24 records | contact form, office info, every agent with a name (`agent-card` placed as `contact-agents`, at `#agents`) |

Records are read from the `properties` list. Fields used: `slug`, `title`, `status` (`for-sale`, `for-rent`, `under-offer`, `sold`),
`price` (rentals are per month), `type` (`house`, `apartment`, `townhouse`, `land`), `beds`, `baths`, `area` (sq ft),
`address` (`street`, `city`, `region`), `description` (Markdown, written with the `markdown` filter), `features` (list of text),
`photos` (list of `{ url, alt, width, height }`) and `agent` (`{ slug, name, phone, photo }`, a copy of the agent's summary,
because a layout reads one data source; see `../docs/format-requests.md`).

Agents are read from the `agents` list: `slug`, `name`, `title`, `phone`, `email`, `photo` (`{ url, alt, width, height }`),
`bio` (Markdown), `languages` and `areas` (lists of text). Without a photo an agent gets their initials; without a name an agent card
writes nothing. A property without `agent` shows no agent card.

Every field is optional. A record without `slug` is listed but not linked; without `title` it is called "House in Sampletown" or "Property".
A price of 0, missing, negative or not a number shows "Price on request"; numeric strings count as numbers. Beds, baths and area are left out
when missing or zero, so land shows only its plot size. An unknown status shows no tag. Photos with unsafe URLs are skipped.

## Tokens

| Token | Type | Default | Used for |
|---|---|---|---|
| `color.primary` | color | `#24456B` | buttons, links, focus ring |
| `color.accent` | color | `#E3B95B` | rules and markers (hero eyebrow, image offset, footer edge) |
| `color.text` | color | `#1D2329` | body text, dark footer background |
| `color.background` | color | `#FFFFFF` | page background, text on primary and on the dark footer |
| `color.surface` | color | `#F2F0EB` | plain hero, compact footer, panels |
| `font.heading` | font | `Archivo` | headings, brand name (options below) |
| `font.body` | font | `Inter` | body text and buttons (options below) |
| `heading-case` | choice | `none` | `none` or `uppercase` for headings |
| `radius` | length | `4px` | corners of buttons, images and cards |
| `density` | choice | `comfortable` | compact, comfortable, spacious: the spacing scale |

### Fonts

Every option is self-hosted in `assets/fonts/<family>/` (Latin subset, `.woff2`, normal style, weights 400 and 700).
`{% theme_styles %}` writes `@font-face` rules only for the heading and body fonts a site chooses.

| Font | `font.heading` | `font.body` | Fallback | Bytes (400 + 700) |
|---|---|---|---|---|
| Playfair Display | yes | | `serif` | 45,080 |
| Archivo | yes | | `sans-serif` | 29,208 |
| Nunito | yes | yes | `sans-serif` | 32,544 |
| Lato | | yes | `sans-serif` | 46,620 |
| Inter | | yes | `sans-serif` | 48,020 |

At most, a brand loads its two fonts' files: Example Estates (Playfair Display + Lato) 91,700 bytes, Sample City Rentals
(Archivo + Inter) 77,228, Example Family Homes (Nunito for both) 32,544. The heaviest pairing, Playfair Display with Inter, is 93,100.
Sources and licences (SIL OFL 1.1) are in `../ATTRIBUTION.md`.

`tools/contrast.ps1` checks every text/background colour pair `theme.css` uses, for each brand in `dev/sites/`. Every sample brand
passes WCAG AA (4.5:1) on all seven pairs: text on background, surface and accent; primary on background; background on primary
and on text; and input placeholders on background. Lowest ratios: Example Estates 7.00, Sample City Rentals 5.98, Example Family
Homes 5.75.

Check a new brand the same way, because the format accepts `guardrails.contrast` but doesn't enforce it yet. Add its site file
to `dev/sites/`, then run from the repository root:

```text
.\tools\contrast.ps1 realty          # Windows PowerShell
pwsh ./tools/contrast.ps1 realty     # PowerShell 7 on Windows, Linux or macOS
```

The script lists every pair per brand, lowest first, and exits 1 when any pair is under 4.5:1. See `../tools/README.md`.

## Brand

`logo` (image, required), `name` (text, required), `tagline`, `phone`, `address`.

## Components

| Component | Variants | Fields |
|---|---|---|
| `site-header` | inline (logo, menu and actions on one row), stacked (centred logo, ruled menu row beneath) | `nav` (list of `label`, `link`; up to 7), `show_phone`, `cta_label`, `cta_link` |
| `site-footer` | columns (dark band, three columns), compact (light, one row) | `about_text`, `links` (list of `label`, `link`; up to 8), `show_contact`, `disclaimer`, `copyright` |
| `hero` | split (copy beside a framed image), cover (wide image, copy on an overlapping card), plain (centred copy, no image) | `eyebrow`, `headline`, `subtext`, `cta_label`, `cta_link`, `secondary_label`, `secondary_link`, `image` |
| `search-panel` | bar (one row on the primary colour), card (fields in a raised surface card) | `heading`, `button_label`, `show_status`, `show_beds` |
| `property-grid` | grid (even columns), list (one column), feature (first property twice the size) | `heading`, `intro`, `empty_text`. Places one `property-card` per record. Data argument: `below_fold` (lazy-load even the first photo). |
| `property-card` | stacked (photo above details, status tag on the photo), wide (photo beside details, price on the right, when the card is at least 36rem wide; stacked in narrower grid cells and on phones) | `show_type`, `show_address`, `no_price_label`, `rent_suffix`, `area_unit`. Data arguments: `property` (the record), `eager`, `level` (title heading level). |
| `property-gallery` | mosaic (first photo large, the rest in a grid beside it), stack (every photo full width) | `max_photos`. Data argument: `property`. |
| `facts-table` | table (ruled label and value rows), tiles (one tile per fact, value large) | `heading`, `area_unit`, `no_price_label`, `rent_suffix`, `show_reference`. Data argument: `property`. |
| `amenities` | grid (cards on the surface colour), checklist (two columns of ticked items) | `heading`, `items` (list of `label`, `text`; up to 8) |
| `agent-card` | portrait (square photo, centred details), inline (small round photo beside the name, boxed) | `heading` (a label above the card), `show_phone`, `show_title`, `link_label`. Data arguments: `agent` (a record, or a property's embedded summary), `level`. |
| `agent-profile` | side (portrait beside the details), banner (round portrait on a surface band, narrow bio) | `show_email`, `bio_heading`, `languages_label`, `areas_label`, `cta_label`, `cta_link`. Data argument: `agent`. |
| `testimonials` | cards (every quote on a card), spotlight (the first quote, large, on the primary colour) | `heading`, `quotes` (list of `quote`, `author`, `detail`; up to 6) |
| `about-story` | split (heading and figure beside the story), centered (one narrow column) | `heading`, `body` (rich text: paragraphs, bold, italic, links, lists), `stat_value`, `stat_label`, `link_label`, `link` |
| `office-info` | panel (surface box, ruled hours), inline (address and hours side by side) | `heading`, `hours` (list of `days`, `times`; up to 7), `directions_link` |
| `contact-form` | stacked (one column), split (short fields side by side, boxed) | `heading`, `intro`, `show_interest`, `button_label`, `privacy_note` |

Snippets: `head` (title, meta description, canonical link and `og:url` with `absolute_url`), `property-title`, `property-price`,
`property-status`, `property-type`, `property-address`, `property-facts`.

### Section ids

`property-grid` is placed as `home-featured` on the home page (theme default heading "Featured properties") and without an id on the
listing, whose `<h1>` heads it. `search-panel` is placed as `listing-search` on the listing (heading "Refine your search", `bar`).
`amenities` is placed as `property-amenities` on property pages, with its own items (what every listing includes), while the home
page's amenities describe the area. `agent-card` is placed as `property-agent` (inline, labelled "Your agent", no job title) and as
`contact-agents` (portrait). `testimonials` is placed as `agent-testimonials` (spotlight, no heading) on agent pages.

## Accessibility

- Landmarks on every page: `header`, labelled `nav`s (main, footer, breadcrumb), `main`, `footer`, and a skip link to `#main`.
- One `<h1>` per page (the hero headline, the page title, the property title or the agent's name) and no skipped heading levels:
  `property-grid` gives its cards `<h3>` under its own heading and `<h2>` when it has none; `agent-card` takes a `level` argument.
- Every form control has a `<label>`; the contact form's radio buttons are grouped in a `fieldset` with a `legend`, and required fields are marked.
- Visible focus: a 3px outline in the primary colour, switched to the background colour on dark and primary bands. Cards with a
  stretched link show the outline around the whole card.
- Every image has `alt`: from the data, the field, or the record's title; the agent's portrait in a card is decorative (`alt=""`)
  because the name follows it. Placeholders say "Photos coming soon".
- Contrast: see Fonts above. Status tags never rely on colour alone, and input placeholders take their colour from the text token.

## Performance

- No JavaScript. `theme.css` is about 30 KB; fonts are `.woff2`, only the chosen pair is loaded, with `font-display: swap`.
- Every image has `width` and `height`. The first content image on a page (hero, the first card on the listing, the first
  gallery photo, the agent's portrait) loads eagerly; every other image has `loading="lazy"`. The home page's grid starts below
  the hero, so it passes `below_fold: true` and all its photos are lazy.
- Clean URLs: `/listing`, `/property/<slug>`, `/agent/<slug>`, `/contact`. Record pages put the record in `<title>`, the meta
  description (plain text, at most 160 characters) and `og:` tags, with one canonical link.

## Data schemas

- `data/properties.schema.json`: `slug` (required, the key `property` looks records up by), `title`, `status` (one of `for-sale`, `for-rent`, `under-offer`, `sold`), `type` (one of `house`, `apartment`, `townhouse`, `land`), `price`, `beds`, `baths`, `area`, `address` (`street`, `city`, `region`), `description` (Markdown), `features` (a list of text), `photos` (a list of images) and the embedded `agent` (`slug`, `name`, `title`, `phone`, `photo`).
- `data/agents.schema.json`: `slug` (required, the key `agent` looks agents up by), `name`, `title`, `phone`, `email`, `photo`, `bio` (Markdown), `areas` and `languages` (lists of text).

Only the keys are required: the theme renders a record with any other field missing. The `status` and `type` options are exactly the values the theme has labels for. A property's `agent` is a copy of the agent's details, not a link to the `agents` list (see `docs/format-requests.md`). Every field a template reads is declared, so `opervia-theme package` accepts the theme.

`dev/data.json` and the other sample files fit the schemas; `dev/data-edge.json` breaks them on purpose (numbers as strings, unsafe URLs, unknown statuses, fields of the wrong shape), so rendering with it reports those as warnings while the page still renders.

## Sample brands and data

| File | What it is |
|---|---|
| `dev/sites/example-estates.json` | Luxury brokerage: navy and champagne, Playfair Display with Lato, square corners, spacious. Stacked header, cover hero, featured grid, split story, checklist amenities, spotlight testimonial, particulars table, dark footer. |
| `dev/sites/sample-city-rentals.json` | Urban rentals agency: red and yellow, Archivo in capitals with Inter, square corners, compact. Inline header, plain hero, red search bar without buy/rent, list of wide cards, stacked gallery, fact tiles, light footer. |
| `dev/sites/example-family-homes.json` | Family suburban agency: green and amber, Nunito, 18px rounded corners, comfortable. Inline header, split hero with an offset frame, search card, mosaic gallery, centred story, banner agent profile, warm dark footer. |
| `dev/site.json` | Same as Example Estates |
| `dev/data.json` | Eight properties, deliberately uneven: every status, land, price on request, no photos, no agent, an agent without a photo; four agents, one without a photo and one with a long Markdown bio |
| `dev/data-empty.json`, `data-one.json`, `data-fifty.json` | 0, 1 and 50 properties (with agents; the 50 include every status, land, records without photos and without an agent) |
| `dev/data-edge.json` | Very long titles, addresses and names; hostile HTML and URLs (`<script>`, `javascript:`, `data:`, a tab inside a scheme); numbers as strings; prices of 0, negative and words; a record with only a slug, one without a slug, a slug with spaces; sold with no photos; land under offer with zero beds; unknown status and type; fields of the wrong shape (address as text, photos as an object, agent as text); accents and symbols; empty strings everywhere; agents with no photo, no slug, only a slug, or hostile contact details |

With `data-empty.json` the record layouts have nothing to show, and `render` reports the record as not found.

## Preview

From this folder:

```text
opervia-theme dev . --site dev/sites/sample-city-rentals.json --data dev/data.json
```

Pages: `/`, `/listing`, `/property/<slug>`, `/agent/<slug>`, `/contact`.

## Known limits

The listing doesn't filter, forms are static (no endpoint), a property's agent is a copy embedded in the property, an agent's page
can't list the agent's properties, the hero image default is a literal `/assets/` path, and the format doesn't check a brand's colour contrast (run
`tools/contrast.ps1`, see [Fonts](#fonts)). See `../docs/format-requests.md`.