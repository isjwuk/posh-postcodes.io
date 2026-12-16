. "$PSScriptRoot/../private/Invoke-PostcodesApi.ps1"
<#
.SYNOPSIS
    Returns Scottish Postcode Directory (SPD) data for a Scottish postcode.
.DESCRIPTION
    Looks up a Scottish postcode and returns the data held for it in the Scottish Postcode Directory, published
    by National Records of Scotland. This includes Scottish-specific geographies such as council area, electoral
    ward, Scottish and UK parliamentary constituencies, health board, data zone, and intermediate zone, together
    with the matching GSS and official codes in the 'codes' property. See the postcodes.io API reference for the
    full list of fields.

    An error is raised if the postcode is not in the SPD or is not valid. For a postcode that exists in the ONS
    Postcode Directory but is not Scottish, the error is "Postcode exists in ONSPD but not in SPD." Use
    Get-PostcodeInfo for postcodes from the rest of the UK.
.NOTES
    This is a separate function from Get-PostcodeInfo because the SPD holds different data, and postcodes in some
    areas close to the border (for example TD and DG) can be either side of it.
.LINK
    Get-PostcodeInfo
.EXAMPLE
    Get-ScottishPostcode -Postcode 'EH99 1SP'
    Return the Scottish Postcode Directory data for the postcode EH99 1SP.
.EXAMPLE
    "EH991SP", "eh99 1sp" | Get-ScottishPostcode
    Return the data for postcodes passed via the pipeline. The lookup is case and space insensitive.
.EXAMPLE
    Get-ScottishPostcode -Postcode 'EH99 1SP' | Select-Object -ExpandProperty codes
    Show just the GSS and official codes for the postcode.
.EXAMPLE
    try { Get-ScottishPostcode -Postcode 'SW1A 1AA' } catch { $_.Exception.Message }
    A non-Scottish postcode raises an error saying that it exists in ONSPD but not in SPD.
#>
function Get-ScottishPostcode {
  [CmdletBinding()]
  param(
    #Scottish postcode to look up. Required string. Case and space insensitive, examples 'EH99 1SP', 'EH991SP'
    [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName, Position=0)]
    [ValidateNotNullOrEmpty()]
    [string]$Postcode
  )

  process {
    $result=Invoke-PostcodesApi -Path "scotland/postcodes/$([uri]::EscapeDataString($Postcode))"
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
