BeforeAll {
    Import-Module "$PSScriptRoot/../src/HandoverAssistant/HandoverAssistant.psd1" -Force

    function New-TestNote {
        param([string] $Name, [string] $Id, [string] $Owner = 'Mette', [string] $Status = 'draft', [string] $Title = 'A title')
        $text = "---`nid: $Id`ntitle: $Title`nowner: $Owner`nstatus: $Status`n---`nBody"
        Set-Content -LiteralPath (Join-Path $TestDrive $Name) -Value $text -Encoding UTF8
    }
}

Describe 'Get-HandoverNote' {
    BeforeAll {
        New-TestNote -Name 'a.md' -Id 'HN-1' -Title 'Coil: winding notes'
        New-TestNote -Name 'b.md' -Id 'HN-2' -Owner 'Ann'
    }

    It 'reads every Markdown file in the folder' {
        $notes = Get-HandoverNote -Path $TestDrive
        $notes.Id | Should -Be @('HN-1', 'HN-2')
    }

    It 'keeps a colon inside a value' {
        $notes = Get-HandoverNote -Path $TestDrive
        $notes[0].Title | Should -Be 'Coil: winding notes'
    }

    It 'fails when the folder does not exist' {
        { Get-HandoverNote -Path (Join-Path $TestDrive 'missing') } | Should -Throw
    }

    It 'returns only notes of the given owner, ignoring case' -ForEach 'Ann', 'ann' {
        $notes = @(Get-HandoverNote -Path $TestDrive -Owner $_)
        $notes.Id | Should -Be @('HN-2')
    }

    It 'returns nothing when no owner matches exactly' -ForEach 'An', 'A*', 'Nobody' {
        Get-HandoverNote -Path $TestDrive -Owner $_ | Should -BeNullOrEmpty
    }

    It 'rejects an empty owner' {
        { Get-HandoverNote -Path $TestDrive -Owner '' } | Should -Throw
    }
}

Describe 'Test-HandoverNote' {
    BeforeAll {
        function New-NoteObject {
            param([string] $Id = 'HN-1', [string] $Owner = 'Mette', [string] $Status = 'draft')
            [pscustomobject]@{ Id = $Id; Title = 'T'; Owner = $Owner; Status = $Status; File = "$Id.md" }
        }
    }

    It 'reports nothing for a valid note' {
        Test-HandoverNote -Note (New-NoteObject) | Should -BeNullOrEmpty
    }

    It 'reports a missing owner' {
        $finding = Test-HandoverNote -Note (New-NoteObject -Owner '')
        $finding.Rule | Should -Be 'RequiredField'
        $finding.Message | Should -Be 'Owner is missing'
    }

    It 'reports two notes that share an ID' {
        $finding = Test-HandoverNote -Note (New-NoteObject), (New-NoteObject)
        $finding.Rule | Should -Be 'UniqueId'
    }

    It 'reports an unknown status' -ForEach 'done', 'final' {
        $finding = Test-HandoverNote -Note (New-NoteObject -Status $_)
        $finding.Rule | Should -Be 'AllowedStatus'
        $finding.Message | Should -Be "Unknown status '$($_)'"
    }
}

Describe 'ConvertTo-HandoverReport' {
    It 'encodes HTML in note text' {
        $note = [pscustomobject]@{ Id = 'HN-1'; Title = '<script>'; Owner = 'Mette'; Status = 'draft' }
        $html = ConvertTo-HandoverReport -Note $note
        $html | Should -Match '&lt;script&gt;'
        $html | Should -Not -Match '<script>'
    }
}
