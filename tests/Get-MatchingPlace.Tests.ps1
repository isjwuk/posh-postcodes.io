# Pester Tests for Get-MatchingPlace
BeforeAll {
    Import-Module $PSScriptRoot/../Posh-Postcodes.io.psd1 -Force
}
Describe 'Get-MatchingPlace' {
    It 'Given a query it returns matching places, up to the default limit of 10' {
        $result=Get-MatchingPlace -Query 'Hampton'
        @($result).Count | Should -BeGreaterThan 0
        @($result).Count | Should -BeLessOrEqual 10
        @($result)[0].code | Should -Not -BeNullOrEmpty
    }
    It 'Given a limit it limits the number of places returned' {
        $result=Get-MatchingPlace -Query 'Hampton' -Limit 2
        @($result).Count | Should -Be 2
        $result=Get-MatchingPlace -Query 'Hampton' -Limit 1
        @($result).Count | Should -Be 1
    }
    It 'Given a larger limit it returns more places' {
        $result=Get-MatchingPlace -Query 'Newport' -Limit 20
        @($result).Count | Should -BeGreaterThan 10
    }
    It 'Given queries on the pipeline it searches for each of them' {
        $result='Hampton', 'Newport' | Get-MatchingPlace -Limit 1
        @($result).Count | Should -Be 2
    }
    It 'Given a query containing a space it returns places' {
        $result=Get-MatchingPlace -Query 'Milton Keynes' -Limit 3
        @($result).Count | Should -BeGreaterThan 0
    }
    It 'Given a nonsense query it returns no data' {
        $result=Get-MatchingPlace -Query 'zzzqqqxxxyyy'
        $result | Should -BeNullOrEmpty
    }
    It 'Given a limit of 100 or more it throws' {
        { Get-MatchingPlace -Query 'Hampton' -Limit 100 } | Should -Throw
    }
    It 'Given a limit of 0 it throws' {
        { Get-MatchingPlace -Query 'Hampton' -Limit 0 } | Should -Throw
    }
    It 'Given an empty query it throws' {
        { Get-MatchingPlace -Query '' } | Should -Throw
    }
}
