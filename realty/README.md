# realty

A real-estate theme for agencies that sell and let homes, built on the Opervia Theme Kit format v1 with no format changes.
One set of templates; brand teams change the look through tokens, variants and fields only.

> Work in progress: this README is completed with the theme's last slice.

## Layouts

| Layout | Type | Shows |
|---|---|---|
| `home` | list, 6 records | hero, search panel, featured properties (`property-grid` placed as `home-featured`), amenities |
| `listing` | list, 48 records | count, search panel (placed as `listing-search`), every property |
| `property` | record by `slug` | status, title, address, price, gallery, facts, description (Markdown), features, key facts, enquiry panel, amenities (placed as `property-amenities`) |

Records are read from the `properties` list. Fields used: `slug`, `title`, `status` (`for-sale`, `for-rent`, `under-offer`, `sold`),
`price` (rentals are per month), `type` (`house`, `apartment`, `townhouse`, `land`), `beds`, `baths`, `area` (sq ft),
`address` (`street`, `city`, `region`), `description` (Markdown, written with the `markdown` filter), `features` (list of text),
`photos` (list of `{ url, alt, width, height }`) and `agent` (`{ slug, name, phone, photo }`, a copy of the agent's summary,
because a layout reads one data source; see `../docs/format-requests.md`).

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

Sources and licences (SIL OFL 1.1) are in `../ATTRIBUTION.md`.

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
| `property-card` | stacked (photo above details, status tag on the photo), wide (photo beside details, price on the right) | `show_type`, `show_address`, `no_price_label`, `rent_suffix`, `area_unit`. Data arguments: `property` (the record), `eager`, `level` (title heading level). |
| `property-gallery` | mosaic (first photo large, the rest in a grid beside it), stack (every photo full width) | `max_photos`. Data argument: `property`. |
| `facts-table` | table (ruled label and value rows), tiles (one tile per fact, value large) | `heading`, `area_unit`, `no_price_label`, `rent_suffix`, `show_reference`. Data argument: `property`. |
| `amenities` | grid (cards on the surface colour), checklist (two columns of ticked items) | `heading`, `items` (list of `label`, `text`; up to 8) |

Snippets: `head` (title, meta description, canonical link and `og:url` with `absolute_url`), `property-title`, `property-price`,
`property-status`, `property-type`, `property-address`, `property-facts`.

### Section ids

`property-grid` is placed as `home-featured` on the home page (theme default heading "Featured properties") and without an id on the
listing, whose `<h1>` heads it. `search-panel` is placed as `listing-search` on the listing (heading "Refine your search", `bar`).
`amenities` is placed as `property-amenities` on property pages, with its own items (what every listing includes), while the home
page's amenities describe the area.

## Sample brands

| File | What it is |
|---|---|
| `dev/sites/example-estates.json` | Luxury brokerage: navy and champagne, Playfair Display with Lato, square corners, spacious; stacked header, cover hero, dark footer |
| `dev/site.json` | Same as Example Estates |
| `dev/data.json` | Eight properties, deliberately uneven: every status, land, price on request, a price as a string, no photos, no agent, an agent without a photo |
