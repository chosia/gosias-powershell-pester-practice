# Handover Assistant (practice repository)

A small PowerShell module that reads Markdown handover notes, checks them, and builds an HTML table.
All notes are invented. Two of them break rules on purpose.

```powershell
Import-Module ./src/HandoverAssistant/HandoverAssistant.psd1 -Force
$notes = Get-HandoverNote -Path ./notes
Get-HandoverNote -Path ./notes -Owner 'Mette'   # only one owner's notes
Test-HandoverNote -Note $notes
./tools/Invoke-Checks.ps1
```

| Branch | What it holds |
| --- | --- |
| `main` | Working code, tests and the CI workflow |
| `ai/owner-filter` | An AI-style pull request with planted defects |
| `reference` | A corrected version, with `AGENTS.md` and a skill |
