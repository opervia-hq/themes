# realty

A real-estate theme for agencies that sell and let homes, built on the Opervia Theme Kit format v1 with no format changes.
One set of templates; brand teams change the look through tokens, variants and fields only.

> Work in progress: this README is completed with the theme's last slice.

## Layouts

| Layout | Type | Shows |
|---|---|---|
| `home` | no data (for now) | header, hero, footer |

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

Snippets: `head` (title, meta description, canonical link and `og:url` with `absolute_url`).

## Sample brands

| File | What it is |
|---|---|
| `dev/sites/example-estates.json` | Luxury brokerage: navy and champagne, Playfair Display with Lato, square corners, spacious; stacked header, cover hero, dark footer |
| `dev/site.json` | Same as Example Estates |
