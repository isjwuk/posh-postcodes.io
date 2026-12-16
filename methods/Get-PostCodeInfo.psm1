. "$PSScriptRoot/../private/Invoke-PostcodesApi.ps1"

<#
.SYNOPSIS
    Returns a single postcode entity for a given postcode.
.DESCRIPTION
    Looks up a postcode and returns all the data held for it. An error is raised if the postcode is not found.

    Terminated postcodes are not found by default. Use -IncludeTerminated to fall back to the terminated postcodes
    lookup when a postcode isn't found. A terminated postcode is returned in the same form as
    Get-TerminatedPostcode (postcode, year_terminated, month_terminated, eastings, northings, longitude, latitude),
    so a result with a year_terminated property is a terminated postcode. If the postcode is in neither database,
    the original "not found" error is raised.
.NOTES
    -IncludeTerminated makes a second API call for each postcode that isn't found, so it is only used when needed.
.LINK
    Get-TerminatedPostcode
.EXAMPLE
    Get-PostcodeInfo -Postcode 'SW1A 1AA'
    Return the information associated with the Postcode SW1A 1AA
.EXAMPLE
    "CF991SN", "SW1a 1aa" | Get-PostcodeInfo
    Return the information associated with the two Postcodes passed via the pipeline.
.EXAMPLE
    Get-PostcodeInfo -Postcode 'AB1 0AA' -IncludeTerminated
    AB1 0AA is no longer in use, so the termination details are returned instead of an error.
.EXAMPLE
    "SW1A 1AA", "AB1 0AA" | Get-PostcodeInfo -IncludeTerminated | Where-Object { $_.year_terminated }
    Look up a mix of live and terminated postcodes, and keep only the terminated ones.
#>

function Get-PostcodeInfo {
    param (
        #Postcode to Lookup. Required string. Case and space insensitive, examples 'SW1A 1AA', 'CF991SN'
        [Parameter(Mandatory=$true,ValueFromPipeline=$true)]
            [string] $Postcode,
        #If the postcode isn't found, look for it in the terminated postcodes as well. A terminated postcode is returned in the Get-TerminatedPostcode form.
        [Parameter(Mandatory=$false)]
            [switch] $IncludeTerminated
    )
    Process {
        $result=Invoke-PostcodesApi -Path "postcodes/$Postcode"
        switch ($result.status) {
            200 {
               $result.result
              }
            404 {
                $terminated=$null
                if ($IncludeTerminated) {
                    $terminated=Invoke-PostcodesApi -Path "terminated_postcodes/$([uri]::EscapeDataString($Postcode))"
                }
                if ($terminated.status -eq 200) {
                    $terminated.result
                }
                else {
                    throw $result.error
                }
              }
            Default {
                throw $result.error
            }
        }
    }
}
