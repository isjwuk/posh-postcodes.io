. "$PSScriptRoot/../private/Invoke-PostcodesApi.ps1"
<#
.SYNOPSIS
    Returns the data for many postcodes in one call.
.DESCRIPTION
    Bulk postcode lookup. Looks up each postcode supplied using the postcodes.io bulk endpoint.
    Lists of more than 100 postcodes are split into batches of 100 automatically, because that is
    the most the API accepts in one request.

    One object is returned per postcode, in the order supplied. Each has a 'query' property (the
    postcode as you supplied it) and a 'result' property (the full postcode data, or null if the
    postcode was not found), so the answers can always be matched to the questions.

    Terminated postcodes are not found by default. Use -IncludeTerminated to look up any postcode that wasn't
    found in the terminated postcodes as well. For those postcodes, 'result' holds the same data as
    Get-TerminatedPostcode (postcode, year_terminated, month_terminated, eastings, northings, longitude, latitude),
    so a result with a year_terminated property is a terminated postcode. A postcode found in neither
    database still has a null 'result'.
.NOTES
    Accepts any number of postcodes, sent to the API in batches of up to 100.
    Postcodes are case and space insensitive. A postcode that is not found does not cause an error:
    its 'result' is null.
    There is no bulk endpoint for terminated postcodes, so -IncludeTerminated makes one extra API call for each
    postcode that wasn't found. Avoid it on very large lists with many unknown postcodes.
.LINK
    Get-TerminatedPostcode
.EXAMPLE
    Get-BulkPostcodeInfo -Postcodes 'SW1A 1AA', 'L4 0TH'
    Returns the data for both postcodes.
.EXAMPLE
    'SW1A 1AA', 'L4 0TH' | Get-BulkPostcodeInfo | ForEach-Object { $_.result.region }
    Passes the postcodes down the pipeline and lists the region of each.
.EXAMPLE
    Get-BulkPostcodeInfo -Postcodes 'SW1A 1AA', 'GU1 1AB' | Where-Object { $null -eq $_.result } | Select-Object query
    Lists the postcodes that were not found (GU1 1AB is correctly formatted but does not exist).
.EXAMPLE
    Get-BulkPostcodeInfo -Postcodes 'SW1A 1AA', 'AB1 0AA' -IncludeTerminated
    Looks up a live postcode and a terminated one. The result for AB1 0AA holds its termination details.
.EXAMPLE
    Import-Csv .\sites.csv | Get-BulkPostcodeInfo -IncludeTerminated | Where-Object { $_.result.year_terminated } | Select-Object query
    Lists the postcodes in a CSV that have been terminated.
.EXAMPLE
    Import-Csv .\sites.csv | Get-BulkPostcodeInfo
    Looks up every row of a CSV that has a Postcode column.
#>
function Get-BulkPostcodeInfo {
  [CmdletBinding()]
  param(
    #Postcodes to Lookup. Required strings. Case and space insensitive, examples 'SW1A 1AA', 'CF991SN'
    [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName, Position=0)]
    [ValidateNotNullOrEmpty()]
    [Alias('Postcode')]
    [string[]]$Postcodes,
    #If a postcode isn't found, look for it in the terminated postcodes as well. Makes one extra API call per postcode not found.
    [Parameter(Mandatory=$false)]
    [switch]$IncludeTerminated
  )

  begin {
    $maxBatchSize = 100   # The most postcodes the API accepts in one request
    $lookups = [System.Collections.Generic.List[string]]::new()
  }

  process {
    foreach ($item in $Postcodes) {
      if ([string]::IsNullOrWhiteSpace($item)) {
        throw "Postcodes cannot be blank."
      }
      $lookups.Add($item.Trim())
    }
  }

  end {
    # Send the postcodes in batches of up to 100
    for ($offset = 0; $offset -lt $lookups.Count; $offset += $maxBatchSize) {
      $count = [Math]::Min($maxBatchSize, $lookups.Count - $offset)
      $batch = $lookups.GetRange($offset, $count).ToArray()
      $result = Invoke-PostcodesApi -Path 'postcodes' -Method Post -Body @{ postcodes = $batch }
      switch ($result.status) {
        200 {
          foreach ($entry in $result.result) {
            # Not found as a live postcode: optionally try the terminated postcodes
            if ($IncludeTerminated -and $null -eq $entry.result) {
              $terminated = Invoke-PostcodesApi -Path "terminated_postcodes/$([uri]::EscapeDataString($entry.query))"
              if ($terminated.status -eq 200) {
                $entry.result = $terminated.result
              }
            }
            $entry
          }
        }
        Default {
          throw $result.error
        }
      }
    }
  }
}
