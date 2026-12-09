# minimal

The smallest useful Opervia theme, and the one to read first. It has two layouts, four components and one snippet,
and every template and the stylesheet explain themselves in comments. JSON can't hold comments (theme files are strict
JSON), so this README explains the JSON files instead.

## Files

```text
minimal/
├── theme.json                         the design contract: tokens and brand slots
├── layouts/home.liquid                the home page: a list of pages
├── layouts/page.liquid                one page, looked up by its slug
├── components/<name>/<name>.liquid    what a section writes
├── components/<name>/<name>.schema.json   its variants and fields
├── snippets/head.liquid               the <head> of every page
├── data/pages.schema.json             what a page record holds
├── assets/theme.css                   all the CSS, tokens only for brand values
├── assets/samples/                    placeholder logos and pictures (SVG, made for this theme)
└── dev/                               sample brands and data for previewing
```

## Layouts

| Layout | Data | Shows |
|---|---|---|
| `home` | `pages`, as a list (at most 24) | `site-header`, `hero` (the page's `<h1>`), `page-list`, `site-footer` |
| `page` | `pages`, one record by `slug` | the page's title (`<h1>`), date, image and Markdown body, with a link back home |

A layout's front matter, the JSON between the two `---` lines at the top, is how a layout declares its data:
`{ "data": { "source": "pages", "mode": "record", "key": "slug" } }` makes `/page/about` show the record whose `slug`
is `about`.

## Tokens (`theme.json`)

| Token | Type | Default | Used for |
|---|---|---|---|
| `color.primary` | color | `#1F4E79` | links, the banner hero, the skip link |
| `color.accent` | color | `#B5482B` | focus rings, rules and underlines; never text |
| `color.text` | color | `#1A1A1A` | text, and the footer's background |
| `color.background` | color | `#FFFFFF` | the page, and text on primary or text colour |
| `font.heading` | font | `Georgia` | headings |
| `font.body` | font | `system-ui` | everything else |
| `radius` | length | `6px` | corners of the banner, cards and images |
| `density` | choice: `compact`, `comfortable` | `comfortable` | the spacing scale (a class on `<body>`) |

Both fonts choose from `Georgia` (serif), `system-ui` (sans-serif) and `Courier New` (monospace). They are fonts every
device already has, so the theme ships no font files; an option written as `{ "name": …, "fallback": … }` only sets
the generic family used if the font is missing. Every pair of colours the CSS puts together is at least 4.5:1 for
every sample brand (`tools/contrast.ps1`); a brand has to keep `primary` and `text` readable on `background`, and
`background` readable on both.

## Brand (`theme.json`)

`logo` (an image `{ url, alt, width, height }`, required), `name`, `tagline`, `phone` and `address`. The header
shows the logo and name, the home page's hero the tagline, and the `detailed` footer the phone and address.

## Components

| Component | Variants | Fields |
|---|---|---|
| `site-header` | `inline` (menu beside the brand), `centered` (stacked) | `nav`: a list of `{ label, link }`, at most 6; default: Home |
| `hero` | `plain`, `banner` (a band of `color.primary`) | `heading` (text, default "Welcome"), `intro` (rich text) |
| `page-list` | `list` (one line per page), `cards` (a grid with images) | `heading` (default "Pages"), `empty_text` (shown with no pages) |
| `site-footer` | `simple`, `detailed` (adds phone and address) | `note` (text) |

A variant only names a CSS class (`hero--banner`); the markup is the same, so a site changes the look without
changing the HTML. The first variant listed is the default.

## Data (`data/pages.schema.json`)

| Field | Type | Notes |
|---|---|---|
| `slug` | text, required | the key: `/page/<slug>` |
| `title` | text, at most 120 characters | "Untitled page" when missing |
| `summary` | text, at most 200 characters | the list's summary and the page's meta description |
| `body` | markdown | written with the `markdown` filter; the summary is shown when there is no body |
| `updated` | date (ISO 8601) | |
| `image` | image | shown only with a safe URL and both `width` and `height` |

Every template reads only these fields, so `opervia-theme package` accepts the theme. Data is untrusted: every value
is encoded on output, every URL from data goes through `safe_url`, and every field is checked before it is written.

## Sample brands and data

| File | What it shows |
|---|---|
| `dev/sites/example-notes.json` (also `dev/site.json`) | theme defaults: serif headings, `inline` header, `plain` hero, `list`, `simple` footer |
| `dev/sites/sample-studio.json` | dark colours, `system-ui`, square corners, compact, `banner` hero, `cards` |
| `dev/sites/placeholder-bakery.json` | warm colours, monospace headings, round corners, `centered` header, `cards`, `detailed` footer |
| `dev/data.json` | four pages, one without a summary or body, one without an image |
| `dev/data-one.json`, `dev/data-fifty.json`, `dev/data-empty.json` | one page, fifty pages, none |
| `dev/data-edge.json` | very long text, hostile HTML and URLs, an image without a size, wrong types, empty strings and nulls, a page without a slug, a slug with spaces and a slash. It breaks the schema on purpose, so rendering with it reports data warnings; every page still renders. |

## Preview

```text
opervia-theme dev minimal
opervia-theme dev minimal --site minimal/dev/sites/sample-studio.json --data minimal/dev/data-edge.json
```

Then open `/` and `/page/about`. Before committing, run `opervia-theme validate minimal`,
`tools/render-matrix.ps1 minimal` and `tools/contrast.ps1 minimal`.