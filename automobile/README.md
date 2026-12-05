# automobile

An inventory theme for car, truck and EV dealers, built on the Opervia Theme Kit format v1.
One set of templates; brand teams change the look through tokens, variants and fields only.

## Layouts

| Layout | Type | Shows |
|---|---|---|
| `home` | list, 6 records | hero, search panel, latest arrivals, CTA banner, testimonials |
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
| `font.heading` | font | `Montserrat` | options: Inter, Montserrat, Oswald, Merriweather, Lora, Work Sans |
| `font.body` | font | `Inter` | options: Inter, Open Sans, Work Sans, Merriweather, Lora |
| `radius` | length | `6px` | corners of buttons, cards and panels |
| `density` | choice | `comfortable` | compact, comfortable, spacious: the spacing scale |

Fonts are named, not loaded: the theme falls back to the system font when a font isn't installed.
Each sample brand passes WCAG AA (4.5:1) for every colour pairing the theme uses; a new brand must be checked the same way,
because the format accepts `guardrails.contrast` but doesn't enforce it yet.

## Brand

`logo` (image, required), `name` (text, required), `tagline`, `phone`, `address`.

## Components

| Component | Variants | Fields |
|---|---|---|
| `site-header` | classic, centered, topbar | `show_phone`, `nav_1…4_label`, `nav_1…4_link` |
| `site-footer` | simple, columns | `show_contact`, `about_text`, `copyright`, `legal_label`, `legal_link` |
| `hero` | split, overlay, minimal | `eyebrow`, `headline`, `subtext`, `cta_label`, `cta_link`, `secondary_label`, `secondary_link`, `image` |
| `search-panel` | bar, card | `heading`, `button_label`, `show_price` |
| `inventory-grid` | grid, list | `show_mileage`, `show_condition`, `no_price_label`, `details_label`, `empty_text` |
| `vehicle-gallery` | feature, stacked | `max_photos` |
| `spec-table` | table, tiles | `heading`, `show_vin` |
| `cta-banner` | band, card | `heading`, `text`, `button_label`, `button_link` |
| `testimonials` | grid (3 quotes), spotlight (first quote) | `heading`, `quote_1…3`, `author_1…3` |
| `dealer-info` | panel, inline | `heading`, `hours_weekdays`, `hours_saturday`, `hours_sunday`, `directions_link` |
| `about-story` | prose, highlight | `heading`, `paragraph_1…3`, `stat_value`, `stat_label` |

Snippets: `head`, `vehicle-card`, `vehicle-title`, `vehicle-price`.

## Sample brands and data

| File | What it is |
|---|---|
| `dev/sites/example-motors.json` | Used-car lot: theme defaults, classic header, split hero, dark footer |
| `dev/sites/summit-trucks.json` | Work trucks: red and yellow, Oswald, square corners, compact; top bar, overlay hero, list inventory, spec tiles |
| `dev/sites/harbor-ev.json` | EV specialist: green, Lora, round corners, spacious; centered header, minimal hero, no condition badges |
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

Forms are static (the format has no endpoint), the listing doesn't filter, canonical links are relative, and navigation and
testimonials use numbered slots. See `../docs/format-requests.md`.
