# facilguide

Haskell internationalisation helpers for [Facil.guide](https://facil.guide),
a multilingual technology guide for senior audiences.

Facil.guide publishes accessible technology guides in five languages:
English, Spanish, French, Portuguese, and Italian. This package provides
the core locale-handling functions used by the platform: locale
detection, localised URL construction, canonical URL generation, and
hreflang tag output for search-engine optimisation.

## Installation

Add `facilguide` to your `.cabal` file:

```cabal
build-depends: facilguide >= 0.1
```

## Quick start

```haskell
import FacilGuide

-- Detect a locale from a URL path
detectLocale "/es/guia/wifi"
-- Just ES

-- Build a localised path (English has no prefix)
localizedPath FR "/guide/wifi"
-- "/fr/guide/wifi"

localizedPath EN "/guide/wifi"
-- "/guide/wifi"

-- Full canonical URL
canonicalUrl IT "/guide/wifi"
-- "https://facil.guide/it/guide/wifi"

-- Generate hreflang tags for SEO
hreflangTags "/guide/wifi"
-- [("en","https://facil.guide/guide/wifi"),
--  ("es","https://facil.guide/es/guide/wifi"),
--  ("fr","https://facil.guide/fr/guide/wifi"),
--  ("pt","https://facil.guide/pt/guide/wifi"),
--  ("it","https://facil.guide/it/guide/wifi"),
--  ("x-default","https://facil.guide/guide/wifi")]
```

## Locale system

The `Locale` type enumerates the five supported languages. Each locale
carries an ISO 639-1 code, an English name, and a native-language name:

| Locale | Code | English    | Native     |
|--------|------|------------|------------|
| `EN`   | en   | English    | English    |
| `ES`   | es   | Spanish    | Espanol    |
| `FR`   | fr   | French     | Francais   |
| `PT`   | pt   | Portuguese | Portugues  |
| `IT`   | it   | Italian    | Italiano   |

`detectLocale` accepts both bare codes (`"fr"`) and URL path prefixes
(`"/fr/page"`), returning `Nothing` for unrecognised input. English is
the default locale and carries no URL prefix.

## URL construction

`localizedPath` prepends the locale prefix to any path, except for
English where paths are returned unchanged. `canonicalUrl` builds a
complete `https://facil.guide/...` URL from a locale and a path,
suitable for use in `<link rel="canonical">` tags.

## Hreflang tags

`hreflangTags` generates a list of `(hreflang, url)` pairs for every
supported locale plus an `x-default` entry pointing to the English
version. These are used to produce the `<link rel="alternate"
hreflang="...">` tags that tell search engines about translated
variants of a page.

## Contributing

Bug reports and pull requests are welcome on
[GitHub](https://github.com/arnaudleroy-studio/facilguide-haskell).

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file
for details.
