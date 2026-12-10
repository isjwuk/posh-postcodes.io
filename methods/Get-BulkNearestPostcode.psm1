. "$PSScriptRoot/../private/Invoke-PostcodesApi.ps1"
<#
.SYNOPSIS
    Returns the nearest postcodes for many longitude and latitude pairs in one call.
.DESCRIPTION
    Bulk reverse geocoding. Looks up the nearest postcodes for each geolocation supplied, using the
    postcodes.io bulk endpoint. Lists of more than 100 geolocations are split into batches of 100
    automatically, because that is the most the API accepts in one request.

    Each geolocation is an object (or hashtable) with Latitude and Longitude properties, and optionally
    Radius and Limit properties. A Radius or Limit on an individual geolocation overrides the
    -Radius and -Limit parameters. If neither is given, the API defaults apply (limit 10, radius 100m).

    One object is returned per geolocation, in the order supplied. Each has a 'query' property (what was
    asked for) and a 'result' property (the postcodes found, or null if there were none), so the answers
    can always be matched to the questions.
.NOTES
    Accepts any number of geolocations, sent to the API in batches of up to 100.
    Every geolocation is validated before any request is sent.
.EXAMPLE
    Get-BulkNearestPostcode -Geolocation @{ Latitude = 51.5012; Longitude = -0.1419 }
    Returns the nearest postcodes to a single location.
.EXAMPLE
    $places = @(
        @{ Latitude = 51.5012;   Longitude = -0.1419 },
        @{ Latitude = 51.406207; Longitude = -0.337634 }
    )
    Get-BulkNearestPostcode -Geolocation $places | ForEach-Object { $_.result.postcode }
    Returns the nearest postcodes for two locations and lists their postcodes.
.EXAMPLE
    Import-Csv .\sites.csv | Get-BulkNearestPostcode -Limit 1 -Radius 500
    Looks up the single nearest postcode, within 500m, for each row of a CSV with Latitude and Longitude columns.
.EXAMPLE
    [pscustomobject]@{ Latitude = 51.506645; Longitude = 0.003015; Radius = 250 } | Get-BulkNearestPostcode
    Uses a per-location radius to look further afield for a postcode.
#>
function Get-BulkNearestPostcode {
  [CmdletBinding()]
  param(
    # One or more geolocations. Each needs Latitude and Longitude properties, and can have optional Radius (1-1999 metres) and Limit (1-99) properties.
    [Parameter(Mandatory, ValueFromPipeline, Position=0)]
    [ValidateNotNull()]
    [object[]]$Geolocation,
    #(not required) Default number of postcodes to return per geolocation. Needs to be between 1 and 99. Overridden by a Limit on an individual geolocation.
    [ValidateRange(1,99)]
    [int]$Limit,
    #(not required) Default search radius in metres for each geolocation. Needs to be between 1 and 1999. Overridden by a Radius on an individual geolocation.
    [ValidateRange(1,1999)]
    [int]$Radius
  )

  begin {
    $maxBatchSize = 100   # The most geolocations the API accepts in one request
    $locations = [System.Collections.Generic.List[object]]::new()
  }

  process {
    foreach ($item in $Geolocation) {
      if ($null -eq $item -or $null -eq $item.Latitude -or $null -eq $item.Longitude) {
        throw "Each geolocation needs a Latitude and a Longitude."
      }
      try {
        $lat = [double]$item.Latitude
        $lon = [double]$item.Longitude
      }
      catch {
        throw "Latitude and Longitude must be numbers (got Latitude '$($item.Latitude)', Longitude '$($item.Longitude)')."
      }
      if ($lat -lt -90 -or $lat -gt 90) { throw "Latitude '$lat' must be between -90 and 90." }
      if ($lon -lt -180 -or $lon -gt 180) { throw "Longitude '$lon' must be between -180 and 180." }

      $entry = [ordered]@{ longitude = $lon; latitude = $lat }

      # A value on the geolocation wins, otherwise fall back to the parameter (if given)
      $itemRadius = $item.Radius
      if ($null -eq $itemRadius -and $PSBoundParameters.ContainsKey('Radius')) { $itemRadius = $Radius }
      if ($null -ne $itemRadius) {
        try { $itemRadius = [int]$itemRadius } catch { throw "Radius '$itemRadius' must be a whole number." }
        if ($itemRadius -lt 1 -or $itemRadius -gt 1999) { throw "Radius '$itemRadius' must be between 1 and 1999." }
        $entry.radius = $itemRadius
      }

      $itemLimit = $item.Limit
      if ($null -eq $itemLimit -and $PSBoundParameters.ContainsKey('Limit')) { $itemLimit = $Limit }
      if ($null -ne $itemLimit) {
        try { $itemLimit = [int]$itemLimit } catch { throw "Limit '$itemLimit' must be a whole number." }
        if ($itemLimit -lt 1 -or $itemLimit -gt 99) { throw "Limit '$itemLimit' must be between 1 and 99." }
        $entry.limit = $itemLimit
      }

      $locations.Add($entry)
    }
  }

  end {
    # Send the geolocations in batches of up to 100
    for ($offset = 0; $offset -lt $locations.Count; $offset += $maxBatchSize) {
      $count = [Math]::Min($maxBatchSize, $locations.Count - $offset)
      $batch = $locations.GetRange($offset, $count).ToArray()
      $result = Invoke-PostcodesApi -Path 'postcodes' -Method Post -Body @{ geolocations = $batch }
      switch ($result.status) {
        200 {
          $result.result
        }
        Default {
          throw $result.error
        }
      }
    }
  }
}
