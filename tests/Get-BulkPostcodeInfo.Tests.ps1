# Pester Tests for Get-BulkPostcodeInfo
BeforeAll {
    Import-Module $PSScriptRoot/../Posh-Postcodes.io.psd1 -Force
}
Describe 'Get-BulkPostcodeInfo' {
    It 'Given one postcode it returns the data for that postcode' {
        $result=Get-BulkPostcodeInfo -Postcodes 'SW1A 1AA'
        @($result).Count | Should -Be 1
        @($result)[0].query | Should -Be 'SW1A 1AA'
        @($result)[0].result.postcode | Should -Be 'SW1A 1AA'
        @($result)[0].result.outcode | Should -Be 'SW1A'
    }
    It 'Given several postcodes by parameter it returns one result per postcode, in order' {
        $result=Get-BulkPostcodeInfo -Postcodes 'SW1A 1AA', 'L4 0TH'
        @($result).Count | Should -Be 2
        @($result)[0].result.postcode | Should -Be 'SW1A 1AA'
        @($result)[1].result.postcode | Should -Be 'L4 0TH'
    }
    It 'Given postcodes on the pipeline it returns one result per postcode, in order' {
        $result='SW1A 1AA', 'L4 0TH' | Get-BulkPostcodeInfo
        @($result).Count | Should -Be 2
        @($result)[0].result.postcode | Should -Be 'SW1A 1AA'
        @($result)[1].result.postcode | Should -Be 'L4 0TH'
    }
    It 'Given objects with a Postcode property on the pipeline it looks them up' {
        $result=[pscustomobject]@{ Postcode = 'L4 0TH' } | Get-BulkPostcodeInfo
        @($result).Count | Should -Be 1
        @($result)[0].result.postcode | Should -Be 'L4 0TH'
    }
    It 'Is case and space insensitive' {
        $result=Get-BulkPostcodeInfo -Postcodes 'sw1a1aa'
        @($result)[0].result.postcode | Should -Be 'SW1A 1AA'
    }
    It 'Given a postcode that does not exist it returns a null result and keeps the order' {
        $result=Get-BulkPostcodeInfo -Postcodes 'SW1A 1AA', 'GU1 1AB', 'L4 0TH'
        @($result).Count | Should -Be 3
        @($result)[0].result.postcode | Should -Be 'SW1A 1AA'
        @($result)[1].query | Should -Be 'GU1 1AB'
        @($result)[1].result | Should -BeNullOrEmpty
        @($result)[2].result.postcode | Should -Be 'L4 0TH'
    }
    It 'Given more than 100 postcodes it splits them into batches and returns every result' {
        $postcodes=1..101 | ForEach-Object { 'SW1A 1AA' }
        $result=Get-BulkPostcodeInfo -Postcodes $postcodes
        @($result).Count | Should -Be 101
    }
    It 'Given an empty postcode it throws' {
        { Get-BulkPostcodeInfo -Postcodes '' } | Should -Throw
    }
    It 'Given a blank postcode it throws' {
        { Get-BulkPostcodeInfo -Postcodes 'SW1A 1AA', '   ' } | Should -Throw
    }
}
