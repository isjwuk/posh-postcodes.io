# posh-postcodes.io
A PowerShell wrapper for the postcodes.io API used for working with UK postcode data

![PowerShell](https://img.shields.io/badge/PowerShell-%235391FE.svg?style=for-the-badge&logo=powershell&logoColor=white)

## Postcodes.io
>[Postcodes.io](https://postcodes.io/) is an open sourced project maintained by Ideal Postcodes.
>It is a free resource, allowing developers to search, reverse geocode and extract UK postcode and associated data.

## Functions
The following functions are included in this module.
|Name | Description |
|-----|-------------|
|Get-BulkNearestPostcode| Returns the nearest postcodes for many longitude and latitude pairs in one call (batched in groups of 100).|
|Get-BulkPostcodeInfo  | Returns the data for many postcodes in one call (batched in groups of 100).|
|Get-MatchingPlace    | Searches for places by name (Ordnance Survey Open Names) and returns the matches.|
|Get-MatchingPostcode |  Submit a postcode query and receive a complete list of postcode matches and all associated postcode data.|
|Get-NearestOutwardCode| Returns nearest outcodes for a given longitude and latitude or a given Outcode|
|Get-NearestPostcode   | Returns nearest postcodes for a given longitude and latitude, or a given postcode.|
|Get-OutwardCode       | Geolocation data for the centroid of the outward code specified.|
|Get-Place             | Returns a single place for a given Ordnance Survey (OSGB) place code.|
|Get-PostcodeInfo      | Returns a single postcode entity for a given postcode.|
|Get-RandomPlace       | Returns a random place and all available data for that place.|
|Get-RandomPostcode    | Returns a random postcode and all available data for that postcode.|
|Get-ScottishPostcode | Returns Scottish Postcode Directory data for a Scottish postcode.|
|Get-TerminatedPostcode| Returns the termination date and last known coordinates for a terminated postcode.|
|Test-Postcode         | Convenience method to validate a postcode.|

## Example Usage

### Install and Import the module
The module can be installed from the [PowerShell Gallery](https://www.powershellgallery.com/packages/Posh-Postcodes.io)

```powershell
Install-Module Posh-Postcodes.io 
```

```powershell
Import-Module Posh-Postcodes.io
```

### Lookup a Postcode
The following example will return information associated with the postcode ``L4 0TH``.
```powershell
Get-PostcodeInfo -Postcode 'L4 0TH'

postcode                        : L4 0TH
quality                         : 1
eastings                        : 336209
northings                       : 393151
country                         : England
nhs_ha                          : North West
longitude                       : -2.961584
latitude                        : 53.431267
european_electoral_region       : North West
primary_care_trust              : Liverpool
region                          : North West
lsoa                            : Liverpool 018A
msoa                            : Liverpool 018
incode                          : 0TH
outcode                         : L4
parliamentary_constituency      : Liverpool, Walton
parliamentary_constituency_2024 : Liverpool Riverside
admin_district                  : Liverpool
parish                          : Liverpool, unparished area
admin_county                    :
date_of_introduction            : 198001
admin_ward                      : Anfield
ced                             :
ccg                             : NHS Cheshire and Merseyside
nuts                            : Liverpool
pfa                             : Merseyside
codes                           : @{admin_district=E08000012;
                                    admin_county=E99999999; 
                                    admin_ward=E05015279;
                                    parish=E43000166;
                                    parliamentary_constituency=E14000794;
                                    parliamentary_constituency_2024=E14001338;
                                    ccg=E38000101;
                                    ccg_id=99A;
                                    ced=E99999999;
                                    nuts=TLD72;
                                    lsoa=E01006542;
                                    msoa=E02001364;
                                    lau2=E08000012;
                                    pfa=E23000004}
```

### Lookup many postcodes
``Get-BulkPostcodeInfo`` takes any number of postcodes, by parameter or from the pipeline. Lists of more than 100 are sent to the API in batches automatically. One result is returned per postcode, in the order supplied, each with a ``query`` (the postcode you supplied) and a ``result`` (the postcode data, or null if the postcode was not found).

```powershell
Get-BulkPostcodeInfo -Postcodes 'SW1A 1AA', 'L4 0TH' | ForEach-Object { $_.result.region }

# Find the postcodes that were not found
Get-BulkPostcodeInfo -Postcodes 'SW1A 1AA', 'GU1 1AB' | Where-Object { $null -eq $_.result } | Select-Object query

# Or from a CSV with a Postcode column
Import-Csv .\sites.csv | Get-BulkPostcodeInfo
```

### Find the nearest postcodes for many locations
``Get-BulkNearestPostcode`` takes any number of geolocations, as objects or hashtables with ``Latitude`` and ``Longitude`` properties (and optionally ``Radius`` and ``Limit``). Lists of more than 100 are sent to the API in batches automatically. One result is returned per location, in the order supplied, each with a ``query`` and a ``result`` (the postcodes found, or null if there were none).

```powershell
$places = @(
    @{ Latitude = 51.5012;   Longitude = -0.1419 },
    @{ Latitude = 51.406207; Longitude = -0.337634; Limit = 2 }
)
Get-BulkNearestPostcode -Geolocation $places | ForEach-Object { $_.result.postcode }

# Or from a CSV with Latitude and Longitude columns
Import-Csv .\sites.csv | Get-BulkNearestPostcode -Limit 1 -Radius 500
```

### Find places
``Get-MatchingPlace`` searches place names from the Ordnance Survey Open Names dataset (places are not available for Northern Ireland). ``Get-Place`` looks one up by its OSGB code, and ``Get-RandomPlace`` returns a random one. Codes can be piped from a search straight into ``Get-Place``.

```powershell
Get-MatchingPlace -Query 'Hampton' -Limit 5 | Select-Object code, name_1
Get-MatchingPlace -Query 'Hampton' -Limit 1 | Get-Place
Get-RandomPlace
```

### Lookup a terminated postcode
``Get-TerminatedPostcode`` returns the year and month a postcode was terminated, plus its last known coordinates (Channel Islands and Isle of Man postcodes have no coordinates or grid reference, so those properties are null). A postcode that isn't in the terminated database, including one that is still live, raises an error, so ``Get-PostcodeInfo`` and ``Get-TerminatedPostcode`` are easy to tell apart.

```powershell
Get-TerminatedPostcode -Postcode 'AB1 0AA'

postcode         : AB1 0AA
year_terminated  : 1996
month_terminated : 6
eastings         : 385386
northings        : 801193
longitude        : -2.242858
latitude         : 57.101459
```

The result holds the postcode, the year and month it was terminated, its last known Ordnance Survey grid reference (``eastings`` and ``northings``), and its last known ``longitude`` and ``latitude``.

### Include terminated postcodes in a lookup
By default ``Get-PostcodeInfo`` and ``Get-BulkPostcodeInfo`` only find live postcodes. Add ``-IncludeTerminated`` to fall back to the terminated postcodes lookup when a postcode isn't found. A terminated postcode comes back in the ``Get-TerminatedPostcode`` form, so a result with a ``year_terminated`` property is a terminated postcode. A postcode in neither database still raises an error in ``Get-PostcodeInfo``, or has a null ``result`` in ``Get-BulkPostcodeInfo``.

```powershell
Get-PostcodeInfo -Postcode 'AB1 0AA' -IncludeTerminated

# Find which postcodes in a list have been terminated
Import-Csv .\sites.csv | Get-BulkPostcodeInfo -IncludeTerminated | Where-Object { $_.result.year_terminated } | Select-Object query
```

There is no bulk endpoint for terminated postcodes, so ``Get-BulkPostcodeInfo -IncludeTerminated`` makes one extra API call for each postcode that wasn't found.

### Lookup a Scottish postcode
``Get-ScottishPostcode`` returns the Scottish Postcode Directory (SPD) data for a Scottish postcode, including council area, electoral ward, parliamentary constituencies, health board, data zone, and the matching GSS codes in the ``codes`` property. It is a separate function from ``Get-PostcodeInfo`` because the SPD holds different data, and some postcodes near the border can be on either side of it. A postcode that isn't in the SPD raises an error, and a non-Scottish postcode that is in the ONS Postcode Directory says so.

```powershell
Get-ScottishPostcode -Postcode 'EH99 1SP'
```

### Use a self-hosted postcodes.io instance
By default the module calls `https://api.postcodes.io`. To use a local or self-hosted copy of the API, set the `POSTCODESIO_BASEURL` environment variable before running any of the functions.

```powershell
$env:POSTCODESIO_BASEURL = 'http://localhost:8000'
Get-PostcodeInfo -Postcode 'SW1A 1AA'
```

Remove the variable to go back to the public API.

```powershell
Remove-Item Env:\POSTCODESIO_BASEURL
```

### Get-Help

Full descriptions and examples are available through ``Get-Help``, for example

```powershell
Get-Help Get-PostcodeInfo -Examples
Get-Help Test-Postcode
Get-Help Get-NearestPostcode -ShowWindow
```

## Testing
Pester is used for unit testing.
```powershell
Invoke-Pester .\tests\*.Tests.ps1 -Output detailed
``` 

PSScriptAnalyzer is used for identifying common issues
```powershell
Invoke-ScriptAnalyzer -Path .\Posh-Postcodes.io.psd1
Invoke-ScriptAnalyzer -Path .\methods\*.psm1
```
