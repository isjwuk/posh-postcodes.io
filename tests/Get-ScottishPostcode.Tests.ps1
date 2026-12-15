# Pester Tests for Get-ScottishPostcode
BeforeAll {
    Import-Module $PSScriptRoot/../Posh-Postcodes.io.psd1 -Force
}
Describe 'Get-ScottishPostcode' {
    It 'Given a Scottish postcode it returns the SPD data for that postcode' {
        $result=Get-ScottishPostcode -Postcode 'EH99 1SP'
        @($result).Count | Should -Be 1
        $result.postcode | Should -Be 'EH99 1SP'
    }
    It 'Returns the GSS and official codes' {
        $result=Get-ScottishPostcode -Postcode 'EH99 1SP'
        $result.codes | Should -Not -BeNullOrEmpty
    }
    It 'Is case and space insensitive' {
        $result=Get-ScottishPostcode -Postcode 'eh991sp'
        $result.postcode | Should -Be 'EH99 1SP'
    }
    It 'Given postcodes on the pipeline it returns a result for each' {
        $result='EH99 1SP', 'eh991sp' | Get-ScottishPostcode
        @($result).Count | Should -Be 2
    }
    It 'Given a postcode outside Scotland it throws and says it is not in SPD' {
        { Get-ScottishPostcode -Postcode 'SW1A 1AA' } | Should -Throw -ExpectedMessage '*ONSPD*'
    }
    It 'Given a nonsense postcode it throws' {
        { Get-ScottishPostcode -Postcode 'Banana' } | Should -Throw
    }
    It 'Given an empty postcode it throws' {
        { Get-ScottishPostcode -Postcode '' } | Should -Throw
    }
}
