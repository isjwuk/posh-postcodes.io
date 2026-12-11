# Changelog

All notable changes to Posh-Postcodes.io are recorded here.

## [0.2.0] - 2026-12-11

### Added
- `Get-BulkPostcodeInfo`: look up many postcodes in one call. Returns one `query`/`result` object per postcode, with a null `result` for postcodes that are not found (#21).
- `Get-BulkNearestPostcode`: find the nearest postcodes for many longitude and latitude pairs in one call, with optional per-location `Radius` and `Limit` (#22).
- Both bulk functions send lists of more than 100 items to the API in batches of 100 automatically.
- `POSTCODESIO_BASEURL` environment variable to use a local or self-hosted postcodes.io instance (#1).
- Pester tests for the new functions, and CI runs on Ubuntu and Windows PowerShell 5.1 as well as macOS and Windows (pwsh).

### Changed
- All functions now call the API through a single internal helper (`private/Invoke-PostcodesApi.ps1`).

### Fixed
- Works on Windows PowerShell 5.1: the module no longer relies on `-SkipHttpErrorCheck`, which only exists in PowerShell 7 and later (#15).
- Loads on Linux: manifest paths use forward slashes and match the on-disk file name case (#14).
- Help example for `Get-RandomPostcode` now matches its description (#20).
