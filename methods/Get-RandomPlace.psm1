. "$PSScriptRoot/../private/Invoke-PostcodesApi.ps1"
<#
.SYNOPSIS
    Returns a random place and all available data for that place.
.DESCRIPTION
    Returns a randomly selected place with its associated geographical and administrative data. Useful for
    testing or sample data. Places come from the Ordnance Survey Open Names dataset, and are not
    available for Northern Ireland.
.EXAMPLE
    Get-RandomPlace
    Returns a random place and all available data for it.
.EXAMPLE
    1..5 | ForEach-Object { Get-RandomPlace } | Select-Object code, name_1
    Returns five random places, showing their codes and names.
#>
function Get-RandomPlace {
  [CmdletBinding()]
  param()

  process {
    $result=Invoke-PostcodesApi -Path 'random/places'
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
