# Pester Tests for Get-TerminatedPostcode
BeforeAll {
    Import-Module $PSScriptRoot/../Posh-Postcodes.io.psd1 -Force
}
Describe 'Get-TerminatedPostcode' {
    It 'Given a terminated postcode it returns the termination details' {
        $result=Get-TerminatedPostcode -Postcode 'AB1 0AA'
        @($result).Count | Should -Be 1
        $result.postcode | Should -Be 'AB1 0AA'
        $result.year_terminated | Should -Not -BeNullOrEmpty
        $result.month_terminated | Should -Not -BeNullOrEmpty
    }
    It 'Returns the last known coordinates for a mainland postcode' {
        $result=Get-TerminatedPostcode -Postcode 'AB1 0AA'
        $result.latitude | Should -Not -BeNullOrEmpty
        $result.longitude | Should -Not -BeNullOrEmpty
    }
    It 'Is case and space insensitive' {
        $result=Get-TerminatedPostcode -Postcode 'ab10aa'
        $result.postcode | Should -Be 'AB1 0AA'
    }
    It 'Given postcodes on the pipeline it returns a result for each' {
        $result='AB1 0AA', 'ab10aa' | Get-TerminatedPostcode
        @($result).Count | Should -Be 2
    }
    It 'Given a live postcode it throws, as it is not terminated' {
        { Get-TerminatedPostcode -Postcode 'SW1A 1AA' } | Should -Throw
    }
    It 'Given a nonsense postcode it throws' {
        { Get-TerminatedPostcode -Postcode 'Banana' } | Should -Throw
    }
    It 'Given an empty postcode it throws' {
        { Get-TerminatedPostcode -Postcode '' } | Should -Throw
    }
    Context 'Channel Islands and Isle of Man postcodes' {
        It 'Given the terminated <Area> postcode <Postcode> it returns the termination details with no coordinates' -ForEach @(
            @{ Postcode = 'JE1 0DJ'; Area = 'Jersey' },
            @{ Postcode = 'IM1 1AA'; Area = 'Isle of Man' },
            @{ Postcode = 'GY1 1AF'; Area = 'Guernsey' }
        ) {
            $result=Get-TerminatedPostcode -Postcode $Postcode
            @($result).Count | Should -Be 1
            $result.postcode | Should -Be $Postcode
            $result.year_terminated | Should -Not -BeNullOrEmpty
            $result.month_terminated | Should -Not -BeNullOrEmpty
            $result.eastings | Should -BeNullOrEmpty
            $result.northings | Should -BeNullOrEmpty
            $result.latitude | Should -BeNullOrEmpty
            $result.longitude | Should -BeNullOrEmpty
            # The properties are present but null, rather than missing
            'eastings', 'northings', 'longitude', 'latitude' | ForEach-Object {
                $result.PSObject.Properties.Name | Should -Contain $_
            }
        }
    }
}
