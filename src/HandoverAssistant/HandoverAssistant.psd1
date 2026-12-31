@{
    RootModule        = 'HandoverAssistant.psm1'
    ModuleVersion     = '0.1.0'
    GUID              = '6b1f0c52-3a0e-4d0b-9c39-5f3a1f6f7a11'
    Author            = 'Practice repository'
    Description       = 'Checks Markdown handover notes and reports on them.'
    PowerShellVersion = '5.1'
    FunctionsToExport = @('ConvertFrom-HandoverNote', 'Get-HandoverNote', 'Get-HandoverOwner', 'Test-HandoverNote', 'ConvertTo-HandoverReport', 'Export-HandoverCsv')
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()
}
