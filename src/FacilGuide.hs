{-# LANGUAGE OverloadedStrings #-}

-- |
-- Module      : FacilGuide
-- Copyright   : (c) 2026 Arnaud Leroy
-- License     : MIT
-- Maintainer  : arnaudleroy.studio@gmail.com
-- Stability   : experimental
--
-- Internationalisation helpers for the Facil.guide platform.
--
-- Facil.guide (<https://facil.guide>) is a multilingual technology guide
-- for senior audiences, published in five languages. This module
-- provides locale detection, localised URL path construction, hreflang
-- tag generation, and language metadata.

module FacilGuide
  ( -- * Locale type
    Locale(..)
  , allLocales
  , localeCode
  , localeName
  , localeNativeName
    -- * Locale detection
  , detectLocale
  , isValidLocale
    -- * URL construction
  , localizedPath
  , canonicalUrl
    -- * Hreflang tags
  , hreflangTags
  ) where

import           Data.Map.Strict (Map)
import qualified Data.Map.Strict as Map
import           Data.Text       (Text)
import qualified Data.Text       as T

-- | Supported locales on the Facil.guide platform.
data Locale
  = EN  -- ^ English (default)
  | ES  -- ^ Spanish
  | FR  -- ^ French
  | PT  -- ^ Portuguese
  | IT  -- ^ Italian
  deriving (Show, Eq, Ord, Enum, Bounded)

-- | All supported locales.
--
-- >>> allLocales
-- [EN,ES,FR,PT,IT]
allLocales :: [Locale]
allLocales = [minBound .. maxBound]

-- | ISO 639-1 code for a locale.
--
-- >>> localeCode FR
-- "fr"
localeCode :: Locale -> Text
localeCode EN = "en"
localeCode ES = "es"
localeCode FR = "fr"
localeCode PT = "pt"
localeCode IT = "it"

-- | English name of a locale.
--
-- >>> localeName ES
-- "Spanish"
localeName :: Locale -> Text
localeName EN = "English"
localeName ES = "Spanish"
localeName FR = "French"
localeName PT = "Portuguese"
localeName IT = "Italian"

-- | Native-language name of a locale.
--
-- >>> localeNativeName PT
-- "Português"
localeNativeName :: Locale -> Text
localeNativeName EN = "English"
localeNativeName ES = "Español"
localeNativeName FR = "Français"
localeNativeName PT = "Português"
localeNativeName IT = "Italiano"

-- | Attempt to detect a 'Locale' from a URL path prefix or language
-- code string. Returns 'Nothing' if the code is not recognised.
--
-- >>> detectLocale "/es/guia/wifi"
-- Just ES
-- >>> detectLocale "/en/guide"
-- Just EN
-- >>> detectLocale "/unknown/path"
-- Nothing
-- >>> detectLocale "fr"
-- Just FR
detectLocale :: Text -> Maybe Locale
detectLocale raw =
  let stripped = T.dropWhile (== '/') (T.toLower (T.strip raw))
      code    = T.takeWhile (/= '/') stripped
  in  Map.lookup code codeMap

-- | Check whether a string represents a valid locale code.
--
-- >>> isValidLocale "it"
-- True
-- >>> isValidLocale "de"
-- False
isValidLocale :: Text -> Bool
isValidLocale t = Map.member (T.toLower (T.strip t)) codeMap

-- | Prepend a locale prefix to a path. English paths carry no prefix
-- (English is the default language).
--
-- >>> localizedPath EN "/guide/wifi"
-- "/guide/wifi"
-- >>> localizedPath ES "/guide/wifi"
-- "/es/guide/wifi"
localizedPath :: Locale -> Text -> Text
localizedPath EN path = path
localizedPath loc path =
  T.concat ["/", localeCode loc, ensureLeadingSlash path]

-- | Build a full canonical URL on facil.guide for the given locale and
-- path.
--
-- >>> canonicalUrl FR "/guide/wifi"
-- "https://facil.guide/fr/guide/wifi"
-- >>> canonicalUrl EN "/guide/wifi"
-- "https://facil.guide/guide/wifi"
canonicalUrl :: Locale -> Text -> Text
canonicalUrl loc path =
  T.append "https://facil.guide" (localizedPath loc path)

-- | Generate a list of hreflang tag entries for a given path. Each
-- entry is a @(hreflang-code, url)@ pair suitable for rendering as
-- @\<link rel=\"alternate\" hreflang=\"...\" href=\"...\" \/\>@ tags.
--
-- Includes an @x-default@ entry pointing to the English version.
--
-- >>> length (hreflangTags "/guide/wifi")
-- 6
hreflangTags :: Text -> [(Text, Text)]
hreflangTags path =
  let tags = map (\loc -> (localeCode loc, canonicalUrl loc path)) allLocales
  in  tags ++ [("x-default", canonicalUrl EN path)]

-- internal

codeMap :: Map Text Locale
codeMap = Map.fromList
  [ ("en", EN), ("es", ES), ("fr", FR), ("pt", PT), ("it", IT) ]

ensureLeadingSlash :: Text -> Text
ensureLeadingSlash t
  | T.isPrefixOf "/" t = t
  | otherwise          = T.cons '/' t
