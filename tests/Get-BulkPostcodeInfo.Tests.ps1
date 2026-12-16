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
    It 'Given a terminated postcode without -IncludeTerminated it returns a null result' {
        $result=Get-BulkPostcodeInfo -Postcodes 'AB1 0AA'
        @($result).Count | Should -Be 1
        @($result)[0].query | Should -Be 'AB1 0AA'
        @($result)[0].result | Should -BeNullOrEmpty
    }
    It 'Given a terminated postcode with -IncludeTerminated it returns the termination details' {
        $result=Get-BulkPostcodeInfo -Postcodes 'AB1 0AA' -IncludeTerminated
        @($result).Count | Should -Be 1
        @($result)[0].query | Should -Be 'AB1 0AA'
        @($result)[0].result.postcode | Should -Be 'AB1 0AA'
        @($result)[0].result.year_terminated | Should -Be 1996
    }
    It 'Given live, terminated, and unknown postcodes with -IncludeTerminated it keeps the order' {
        $result=Get-BulkPostcodeInfo -Postcodes 'SW1A 1AA', 'AB1 0AA', 'Banana', 'L4 0TH' -IncludeTerminated
        @($result).Count | Should -Be 4
        @($result)[0].result.postcode | Should -Be 'SW1A 1AA'
        @($result)[0].result.PSObject.Properties.Name | Should -Not -Contain 'year_terminated'
        @($result)[1].result.year_terminated | Should -Be 1996
        @($result)[2].query | Should -Be 'Banana'
        @($result)[2].result | Should -BeNullOrEmpty
        @($result)[3].result.postcode | Should -Be 'L4 0TH'
    }
    It 'Given postcodes on the pipeline with -IncludeTerminated it looks each of them up' {
        $result='SW1A 1AA', 'AB1 0AA' | Get-BulkPostcodeInfo -IncludeTerminated
        @($result).Count | Should -Be 2
        @($result)[1].result.year_terminated | Should -Be 1996
    }
    It 'Given more than 100 postcodes with -IncludeTerminated it still returns every result' {
        $postcodes=1..101 | ForEach-Object { 'SW1A 1AA' }
        $result=Get-BulkPostcodeInfo -Postcodes $postcodes -IncludeTerminated
        @($result).Count | Should -Be 101
    }
}
