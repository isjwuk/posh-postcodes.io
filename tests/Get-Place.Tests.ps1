# Pester Tests for Get-Place
BeforeAll {
    Import-Module $PSScriptRoot/../Posh-Postcodes.io.psd1 -Force
}
Describe 'Get-Place' {
    It 'Given the code of a place it returns that place' {
        $found=@(Get-MatchingPlace -Query 'Hampton' -Limit 1)[0]
        $result=Get-Place -Code $found.code
        @($result).Count | Should -Be 1
        $result.code | Should -Be $found.code
    }
    It 'Given a place on the pipeline it looks it up by its code' {
        $found=@(Get-MatchingPlace -Query 'Newport' -Limit 1)[0]
        $result=$found | Get-Place
        $result.code | Should -Be $found.code
    }
    It 'Given several codes on the pipeline it returns a place for each' {
        $codes=Get-MatchingPlace -Query 'Hampton' -Limit 3 | ForEach-Object { $_.code }
        $result=$codes | Get-Place
        @($result).Count | Should -Be @($codes).Count
    }
    It 'Given a code that does not exist it throws' {
        { Get-Place -Code 'osgb0000000000000000' } | Should -Throw
    }
    It 'Given an empty code it throws' {
        { Get-Place -Code '' } | Should -Throw
    }
}
