# Changelog

All notable changes to Posh-Postcodes.io are recorded here.

## [Unreleased]

### Added
- Tests for terminated Jersey, Isle of Man, and Guernsey postcodes in `Get-TerminatedPostcode`, checking the null grid reference and coordinates (#29).

### Fixed
- Help and README for `Get-TerminatedPostcode` now say that Channel Islands and Isle of Man postcodes have null `eastings`, `northings`, `longitude`, and `latitude`, not just null coordinates (#29).

## [1.0.0] - 2026-12-16

First stable release. The module now covers every endpoint in the current postcodes.io API reference. From this version, the public functions, their parameters, and the shape of their output follow [semantic versioning](https://semver.org/).

### Added
- `Get-Place`, `Get-MatchingPlace`, and `Get-RandomPlace`: look up Ordnance Survey places by code, search them by name, and fetch a random one (#4).
- `Get-TerminatedPostcode`: the year and month a postcode was terminated, plus its last known coordinates and grid reference (#27).
- `-IncludeTerminated` on `Get-PostcodeInfo` and `Get-BulkPostcodeInfo`: fall back to the terminated postcodes lookup when a postcode isn't found. It is opt-in, so default behaviour is unchanged.
- `Get-ScottishPostcode`: Scottish Postcode Directory data for a Scottish postcode (#3).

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
