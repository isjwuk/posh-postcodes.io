. "$PSScriptRoot/../private/Invoke-PostcodesApi.ps1"
<#
.SYNOPSIS
    Searches for places by name and returns the matches with their associated data.
.DESCRIPTION
    Submits a place query and returns the list of matching places. Places come from the Ordnance Survey
    Open Names dataset, and are not available for Northern Ireland.

    Nothing is returned if there are no matches.
.EXAMPLE
    Get-MatchingPlace -Query 'Hampton'
    Return up to 10 places matching 'Hampton'.
.EXAMPLE
    Get-MatchingPlace -Query 'Hampton' -Limit 30 | Select-Object code, name_1, county_unitary
    Return up to 30 matching places, showing just their code, name, and county or unitary authority.
.EXAMPLE
    'Hampton', 'Newport' | Get-MatchingPlace -Limit 5
    Search for two places by passing the queries down the pipeline.
#>
function Get-MatchingPlace {
  [CmdletBinding()]
  param(
    #The place name (or part of it) to search for
    [Parameter(Mandatory, ValueFromPipeline, Position=0)]
    [ValidateNotNullOrEmpty()]
    [Alias('Q')]
    [string]$Query,
    #(not required) Limits number of place matches to return. Defaults to 10. Needs to be less than 100.
    [Parameter(Mandatory=$false)]
    [ValidateRange(1,99)]
    [int]$Limit=10
  )

  process {
    $result=Invoke-PostcodesApi -Path 'places' -Query @{ q = $Query; limit = $Limit }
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
