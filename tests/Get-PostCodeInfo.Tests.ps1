# Pester Tests for Get-PostcodeInfo
BeforeAll {
    Import-Module $PSScriptRoot/../Posh-Postcodes.io.psd1
}
Describe 'Get-PostcodeInfo' {
    It 'Given a valid postcode it returns postcode data' {
        $result=Get-PostcodeInfo -Postcode 'SW1A 1AA'
        $result.country | Should -Be 'England'
    }
    It 'Given a nonsense postcode it returns an Invalid Postcode error' {
        { Get-PostcodeInfo -Postcode 'Banana'} | Should -Throw -ExpectedMessage "Invalid postcode"
    }
    It 'Given two valid postcodes on the pipeline, it returns values for both' {
        $result='EH99 1SP','SW1A 1AA' | Get-PostcodeInfo
        $result[0].country + $result[1].country | Should -Be 'ScotlandEngland'
    }
    It 'Given a valid postcode with mixed case and no space it returns data'{
        $result=Get-PostcodeInfo -Postcode "Cf991sn"
        $result.Country | Should -Be 'Wales'
    }
    It 'Given a terminated postcode without -IncludeTerminated it throws' {
        { Get-PostcodeInfo -Postcode 'AB1 0AA' } | Should -Throw
    }
    It 'Given a terminated postcode with -IncludeTerminated it returns the termination details' {
        $result=Get-PostcodeInfo -Postcode 'AB1 0AA' -IncludeTerminated
        @($result).Count | Should -Be 1
        $result.postcode | Should -Be 'AB1 0AA'
        $result.year_terminated | Should -Be 1996
        $result.month_terminated | Should -Be 6
    }
    It 'Given a live postcode with -IncludeTerminated it still returns the live data' {
        $result=Get-PostcodeInfo -Postcode 'SW1A 1AA' -IncludeTerminated
        $result.country | Should -Be 'England'
        $result.PSObject.Properties.Name | Should -Not -Contain 'year_terminated'
    }
    It 'Given a nonsense postcode with -IncludeTerminated it still returns the Invalid postcode error' {
        { Get-PostcodeInfo -Postcode 'Banana' -IncludeTerminated } | Should -Throw -ExpectedMessage "Invalid postcode"
    }
    It 'Given live and terminated postcodes on the pipeline with -IncludeTerminated it returns a result for each' {
        $result='SW1A 1AA','AB1 0AA' | Get-PostcodeInfo -IncludeTerminated
        @($result).Count | Should -Be 2
        @($result)[0].country | Should -Be 'England'
        @($result)[1].year_terminated | Should -Be 1996
    }

}