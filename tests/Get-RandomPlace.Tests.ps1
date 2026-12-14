# Pester Tests for Get-RandomPlace
BeforeAll {
    Import-Module $PSScriptRoot/../Posh-Postcodes.io.psd1 -Force
}
Describe 'Get-RandomPlace' {
    It 'Given no arguments returns a single place' {
        $result=Get-RandomPlace
        @($result).Count | Should -Be 1
        $result.code | Should -Not -BeNullOrEmpty
    }
    It 'Returns a place that can be looked up again by its code' {
        $result=Get-RandomPlace | Get-Place
        @($result).Count | Should -Be 1
        $result.code | Should -Not -BeNullOrEmpty
    }
    It 'Can be called repeatedly' {
        $result=1..3 | ForEach-Object { Get-RandomPlace }
        @($result).Count | Should -Be 3
    }
}
