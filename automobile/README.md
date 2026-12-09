# automobile

An inventory theme for car, truck and EV dealers, built on the Opervia Theme Kit format v1.
One set of templates; brand teams change the look through tokens, variants and fields only.

## Layouts

| Layout | Type | Shows |
|---|---|---|
| `home` | list, 6 records | hero, search panel, latest arrivals (`inventory-grid` placed as `home-inventory`), CTA banner, testimonials |
| `listing` | list, 48 records | inventory count and grid, empty state |
| `vehicle` | record by `slug` | gallery, price, actions, description, features, specifications |
| `about` | no data | about story, testimonials, dealer info, CTA banner |
| `contact` | no data | contact form (static), dealer info |

Records are read from the `inventory` list. Fields used: `slug`, `year`, `make`, `model`, `trim`, `condition`, `body`, `price`, `mileage`,
`exterior_color`, `interior_color`, `engine`, `transmission`, `drivetrain`, `fuel`, `stock`, `vin`, `description`, `features` (list of text),
`photos` (list of `{ url, alt, width, height }`). Every field is optional; a record without `slug` is listed but not linked.
A price of 0, missing, negative or not a number shows the "no price" label. Photos with unsafe URLs are skipped.

## Tokens

| Token | Type | Default | Used for |
|---|---|---|---|
| `color.primary` | color | `#1F4E8C` | buttons, links, prices, focus ring, top bar, search bar |
| `color.accent` | color | `#E8A317` | badges, CTA band, highlights |
| `color.text` | color | `#1B1F24` | body text, dark footer, overlay hero |
| `color.background` | color | `#FFFFFF` | page background, text on primary |
| `color.surface` | color | `#F3F5F8` | cards, panels, hero background |
| `font.heading` | font | `Montserrat` | headings, brand name, spotlight quote, stat (options below) |
| `font.body` | font | `Inter` | body text (options below) |
| `radius` | length | `6px` | corners of buttons, cards and panels |
| `density` | choice | `comfortable` | compact, comfortable, spacious: the spacing scale |

### Fonts

Every font option is self-hosted in `assets/fonts/<family>/` (Latin subset, `.woff2`, normal style). `{% theme_styles %}`
writes `@font-face` rules only for the heading and body fonts a site chooses, and the browser downloads only the weights it uses.

| Font | `font.heading` | `font.body` | Fallback | Weights shipped | Bytes |
|---|---|---|---|---|---|
| Inter | yes | yes | `sans-serif` | 400, 700 | 48,020 |
| Montserrat | yes | | `sans-serif` | 400, 700 | 37,604 |
| Oswald | yes | | `sans-serif` | 700 (heading only) | 12,672 |
| Merriweather | yes | yes | `serif` | 400, 700 | 97,828 |
| Lora | yes | yes | `serif` | 400, 700 | 42,192 |
| Work Sans | yes | yes | `sans-serif` | 400, 700 | 40,740 |
| Open Sans | | yes | `sans-serif` | 400, 700 | 36,844 |

At most, a brand loads its two fonts' files: Example Motors (Montserrat + Inter) 85,624 bytes, Summit Trucks (Oswald +
Work Sans) 53,412, Harbor Electric (Lora + Work Sans) 82,932. The heaviest pairing, Merriweather headings with Inter body,
is 145,848 bytes. Sources and licences (SIL OFL 1.1) are in `../ATTRIBUTION.md`.
Each sample brand passes WCAG AA (4.5:1) for every colour pairing the theme uses; a new brand must be checked the same way,
because the format accepts `guardrails.contrast` but doesn't enforce it yet.

## Brand

`logo` (image, required), `name` (text, required), `tagline`, `phone`, `address`.

## Components

| Component | Variants | Fields |
|---|---|---|
| `site-header` | classic, centered, topbar | `show_phone`, `nav` (list of `label`, `link`; up to 8) |
| `site-footer` | simple, columns | `show_contact`, `about_text`, `copyright`, `links` (list of `label`, `link`; up to 6) |
| `hero` | split, overlay, minimal | `eyebrow`, `headline`, `subtext`, `cta_label`, `cta_link`, `secondary_label`, `secondary_link`, `image` |
| `search-panel` | bar, card | `heading`, `button_label`, `show_price` |
| `inventory-grid` | grid, list | `heading`, `empty_text`. Places one `vehicle-card` per record. |
| `vehicle-card` | standard, inset (details on a raised panel just over the photo's lower edge, never covering the vehicle) | `show_mileage`, `show_condition`, `no_price_label`, `details_label`. Data arguments: `vehicle` (the record), `eager` (don't lazy-load the photo). |
| `vehicle-gallery` | feature, stacked | `max_photos` |
| `spec-table` | table, tiles | `heading`, `show_vin` |
| `cta-banner` | band, card | `heading`, `text`, `button_label`, `button_link` |
| `testimonials` | grid (all quotes), spotlight (first quote) | `heading`, `quotes` (list of `quote`, `author`; up to 6) |
| `dealer-info` | panel, inline | `heading`, `hours_weekdays`, `hours_saturday`, `hours_sunday`, `directions_link` |
| `about-story` | prose, highlight | `heading`, `body` (rich text: paragraphs, bold, italic, links, lists), `stat_value`, `stat_label` |

Snippets: `head`, `vehicle-title`, `vehicle-price`.

### Section ids

The home page places `inventory-grid` with the id `home-inventory`. `theme.json` gives that placement the heading
"Latest arrivals"; the listing page's grid has none, because the page's `<h1>` says it. A site sets values for every grid
under `sections.inventory-grid` and for the home one only under `sections.home-inventory` (Summit Trucks calls it "Just in").

### Canonical links

`head` writes the canonical link and `og:url` with `absolute_url`, so they are absolute when the host supplies the site's
address (`opervia-theme render --url https://www.example.com`, or the `dev` server's own address) and relative otherwise.

## Data schemas

`data/inventory.schema.json` declares what a vehicle record holds: `slug` (required, the key `vehicle` looks records up by), `year`, `make`, `model`, `trim`, `condition`, `body`, `price`, `mileage`, the colours, `drivetrain`, `fuel`, `engine`, `transmission`, `stock`, `vin`, `description` (plain text), `features` (a list of text) and `photos` (a list of images). Only `slug` is required: the theme renders a vehicle with any other field missing. Every field a template reads is declared, so `opervia-theme package` accepts the theme.

`dev/data.json` and the other sample files fit the schema; `dev/data-edge.json` breaks it on purpose (numbers as strings, an unsafe photo URL, records without a slug or a name), so rendering with it reports those as warnings while the page still renders.

## Sample brands and data

| File | What it is |
|---|---|
| `dev/sites/example-motors.json` | Used-car lot: theme defaults, classic header, split hero, dark footer |
| `dev/sites/summit-trucks.json` | Work trucks: red and yellow, Oswald, square corners, compact; top bar, overlay hero, list inventory, spec tiles |
| `dev/sites/harbor-ev.json` | EV specialist: green, Lora, round corners, spacious; centered header with its own nav, minimal hero, inset cards without condition badges |
| `dev/site.json` | Same as Example Motors |
| `dev/data.json` | Six realistic vehicles, deliberately uneven |
| `dev/data-empty.json`, `data-one.json`, `data-fifty.json` | 0, 1 and 50 records |
| `dev/data-edge.json` | Very long names, missing photos and prices, numbers as strings, hostile HTML and URLs, a record with only a slug, a record without one |

## Preview

From this folder:

```text
opervia-theme dev . --site dev/sites/summit-trucks.json --data dev/data.json
```

## Known limits

Forms are static (the format has no endpoint), the listing doesn't filter, the hero image default is a literal `/assets/` path,
and colour contrast is checked by hand. See `../docs/format-requests.md`.
