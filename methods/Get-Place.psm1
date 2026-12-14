. "$PSScriptRoot/../private/Invoke-PostcodesApi.ps1"
<#
.SYNOPSIS
    Returns a single place for a given Ordnance Survey place code.
.DESCRIPTION
    Finds a place by its OSGB code (for example 'osgb4000000074564391') and returns all the available
    data for it. Places come from the Ordnance Survey Open Names dataset, and are not available for
    Northern Ireland.

    An error is raised if the place does not exist.
.EXAMPLE
    Get-Place -Code 'osgb4000000074564391'
    Return the place with that OSGB code.
.EXAMPLE
    Get-MatchingPlace -Query 'Hampton' -Limit 1 | Get-Place
    Search for a place, then look it up by its code. The code is taken from the pipeline.
#>
function Get-Place {
  [CmdletBinding()]
  param(
    #OSGB code of the place to look up, for example 'osgb4000000074564391'
    [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName, Position=0)]
    [ValidateNotNullOrEmpty()]
    [string]$Code
  )

  process {
    $result=Invoke-PostcodesApi -Path "places/$([uri]::EscapeDataString($Code))"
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
