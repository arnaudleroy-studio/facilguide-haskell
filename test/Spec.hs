{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import           FacilGuide

main :: IO ()
main = do
  putStrLn "Running FacilGuide tests..."

  -- allLocales
  assert "allLocales count" (length allLocales == 5)

  -- localeCode
  assert "localeCode FR" (localeCode FR == "fr")
  assert "localeCode EN" (localeCode EN == "en")

  -- localeName
  assert "localeName ES" (localeName ES == "Spanish")

  -- localeNativeName
  assert "localeNativeName PT" (localeNativeName PT == "Português")

  -- detectLocale
  assert "detectLocale /es/guia"
    (detectLocale "/es/guia/wifi" == Just ES)
  assert "detectLocale bare code"
    (detectLocale "fr" == Just FR)
  assert "detectLocale unknown"
    (detectLocale "/de/seite" == Nothing)
  assert "detectLocale /en/guide"
    (detectLocale "/en/guide" == Just EN)

  -- isValidLocale
  assert "isValidLocale it" (isValidLocale "it" == True)
  assert "isValidLocale de" (isValidLocale "de" == False)

  -- localizedPath
  assert "localizedPath EN"
    (localizedPath EN "/guide/wifi" == "/guide/wifi")
  assert "localizedPath ES"
    (localizedPath ES "/guide/wifi" == "/es/guide/wifi")

  -- canonicalUrl
  assert "canonicalUrl FR"
    (canonicalUrl FR "/guide/wifi" == "https://facil.guide/fr/guide/wifi")
  assert "canonicalUrl EN"
    (canonicalUrl EN "/guide/wifi" == "https://facil.guide/guide/wifi")

  -- hreflangTags
  assert "hreflangTags count" (length (hreflangTags "/guide/wifi") == 6)
  assert "hreflangTags has x-default"
    (any (\(code, _) -> code == "x-default") (hreflangTags "/guide/wifi"))

  putStrLn "All tests passed."

assert :: String -> Bool -> IO ()
assert label True  = putStrLn ("  OK: " ++ label)
assert label False = error   ("  FAIL: " ++ label)
