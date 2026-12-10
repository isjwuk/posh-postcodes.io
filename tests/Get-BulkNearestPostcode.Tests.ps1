# Pester Tests for Get-BulkNearestPostcode
BeforeAll {
    Import-Module $PSScriptRoot/../Posh-Postcodes.io.psd1 -Force
}
Describe 'Get-BulkNearestPostcode' {
    It 'Given one geolocation it returns the nearest postcode' {
        $result=Get-BulkNearestPostcode -Geolocation @{ Latitude = 51.5012; Longitude = -0.1419 }
        @($result).Count | Should -Be 1
        @($result)[0].result[0].postcode | Should -Be 'SW1A 1AA'
    }
    It 'Given geolocations on the pipeline it returns one result per geolocation, in order' {
        $places=@(
            [pscustomobject]@{ Latitude = 51.5012;   Longitude = -0.1419 },
            [pscustomobject]@{ Latitude = 51.406207; Longitude = -0.337634 }
        )
        $result=$places | Get-BulkNearestPostcode
        @($result).Count | Should -Be 2
        $result[0].result[0].postcode | Should -Be 'SW1A 1AA'
        @($result[1].result).Count | Should -Be 4
    }
    It 'Given an array passed by parameter it returns one result per geolocation' {
        $places=@(
            @{ Latitude = 51.5012;   Longitude = -0.1419 },
            @{ Latitude = 51.406207; Longitude = -0.337634 }
        )
        $result=Get-BulkNearestPostcode -Geolocation $places
        @($result).Count | Should -Be 2
    }
    It 'Given a Limit on a geolocation it limits the postcodes returned' {
        $result=Get-BulkNearestPostcode -Geolocation @{ Latitude = 51.406207; Longitude = -0.337634; Limit = 2 }
        @(@($result)[0].result).Count | Should -Be 2
    }
    It 'Given the Limit parameter it applies to every geolocation' {
        $places=@(
            @{ Latitude = 51.406207; Longitude = -0.337634 },
            @{ Latitude = 51.406207; Longitude = -0.337634 }
        )
        $result=Get-BulkNearestPostcode -Geolocation $places -Limit 1
        @($result[0].result).Count | Should -Be 1
        @($result[1].result).Count | Should -Be 1
    }
    It 'Given a Radius it finds postcodes further afield' {
        $result=Get-BulkNearestPostcode -Geolocation @{ Latitude = 51.506645; Longitude = 0.003015 }
        @($result)[0].result | Should -BeNullOrEmpty
        $result=Get-BulkNearestPostcode -Geolocation @{ Latitude = 51.506645; Longitude = 0.003015; Radius = 250 }
        @(@($result)[0].result).Count | Should -Be 2
    }
    It 'Given more than 100 geolocations it splits them into batches and returns every result' {
        $places=1..101 | ForEach-Object { @{ Latitude = 51.5012; Longitude = -0.1419; Limit = 1 } }
        $result=Get-BulkNearestPostcode -Geolocation $places
        @($result).Count | Should -Be 101
    }
    It 'Given a missing Longitude it throws' {
        { Get-BulkNearestPostcode -Geolocation @{ Latitude = 51.5012 } } | Should -Throw
    }
    It 'Given a Latitude out of range it throws' {
        { Get-BulkNearestPostcode -Geolocation @{ Latitude = 95; Longitude = -0.1419 } } | Should -Throw
    }
    It 'Given a Radius out of range it throws' {
        { Get-BulkNearestPostcode -Geolocation @{ Latitude = 51.5012; Longitude = -0.1419; Radius = 5000 } } | Should -Throw
    }
    It 'Given a Limit out of range it throws' {
        { Get-BulkNearestPostcode -Geolocation @{ Latitude = 51.5012; Longitude = -0.1419 } -Limit 100 } | Should -Throw
    }
}
