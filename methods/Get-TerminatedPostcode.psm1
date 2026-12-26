. "$PSScriptRoot/../private/Invoke-PostcodesApi.ps1"
<#
.SYNOPSIS
    Returns the termination details for a terminated postcode.
.DESCRIPTION
    Looks up a postcode in the postcodes.io database of terminated postcodes. If it is found, the year and month
    the postcode was terminated are returned, together with its last known coordinates. Channel Islands and Isle
    of Man postcodes do not carry coordinates or a grid reference, so their eastings, northings, longitude, and
    latitude are all null (the properties are still present).

    The result has these properties: postcode, year_terminated, month_terminated, eastings, northings, longitude,
    and latitude. The eastings and northings are the last known Ordnance Survey grid reference.

    An error is raised if the postcode is not in the terminated postcodes database, which includes postcodes that
    are still live. Use Get-PostcodeInfo for live postcodes.
.NOTES
    Source data is the ONS Postcode Directory (ONSPD). Live and terminated postcodes share the same underlying
    table, and a postcode is terminated once it has a date of termination.
.LINK
    Get-PostcodeInfo
.EXAMPLE
    Get-TerminatedPostcode -Postcode 'AB1 0AA'
    Return the termination details for the terminated postcode AB1 0AA.
.EXAMPLE
    "AB10AA", "ab1 0aa" | Get-TerminatedPostcode
    Return the termination details for postcodes passed via the pipeline. The lookup is case and space insensitive.
.EXAMPLE
    try { Get-TerminatedPostcode -Postcode 'SW1A 1AA' } catch { "Not terminated: $_" }
    A live postcode is not in the terminated database, so an error is raised.
#>
function Get-TerminatedPostcode {
  [CmdletBinding()]
  param(
    #Terminated postcode to look up. Required string. Case and space insensitive, examples 'AB1 0AA', 'AB10AA'
    [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName, Position=0)]
    [ValidateNotNullOrEmpty()]
    [string]$Postcode
  )

  process {
    $result=Invoke-PostcodesApi -Path "terminated_postcodes/$([uri]::EscapeDataString($Postcode))"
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
