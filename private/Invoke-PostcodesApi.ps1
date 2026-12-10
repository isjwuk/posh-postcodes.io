function Invoke-PostcodesApi {
    <#
    .SYNOPSIS
        Internal helper: calls the postcodes.io API (or a self-hosted instance).

    .DESCRIPTION
        - The API root defaults to https://api.postcodes.io and can be overridden
          with the POSTCODESIO_BASEURL environment variable (issue #1).
        - Avoids -SkipHttpErrorCheck so it works on Windows PowerShell 5.1 (issue #15).
          HTTP errors (e.g. 404) return the JSON error body, as before, so callers
          can still inspect .status and .error.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [hashtable]$Query,

        [ValidateSet('Get', 'Post')]
        [string]$Method = 'Get',

        [object]$Body
    )

    $root = if ($env:POSTCODESIO_BASEURL) { $env:POSTCODESIO_BASEURL } else { 'https://api.postcodes.io' }
    $uri = '{0}/{1}' -f $root.TrimEnd('/'), $Path.TrimStart('/')

    if ($Query -and $Query.Count -gt 0) {
        $pairs = foreach ($key in $Query.Keys) {
            '{0}={1}' -f [uri]::EscapeDataString($key), [uri]::EscapeDataString([string]$Query[$key])
        }
        $uri = '{0}?{1}' -f $uri, ($pairs -join '&')
    }

    $params = @{
        Uri         = $uri
        Method      = $Method
        ErrorAction = 'Stop'
    }
    if ($PSBoundParameters.ContainsKey('Body')) {
        $params.Body = $Body | ConvertTo-Json -Depth 5
        $params.ContentType = 'application/json'
    }

    try {
        Invoke-RestMethod @params
    }
    catch {
        # On HTTP errors the API still returns a JSON body (e.g. 404 "Postcode not found")
        if ($_.ErrorDetails.Message) {
            try { return ($_.ErrorDetails.Message | ConvertFrom-Json) } catch { Write-Verbose 'Error body was not JSON.' }
        }
        throw
    }
}
