<#
.SYNOPSIS
Runs the linter and the tests. The same script runs locally and in GitHub Actions.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path -Path $PSScriptRoot -Parent

# Old Windows machines carry Pester 3.4, and Pester 6 is out. Ask for v5 explicitly.
Import-Module Pester -MinimumVersion 5.5.0 -MaximumVersion 5.99.99
Import-Module PSScriptAnalyzer

$lint = @(Invoke-ScriptAnalyzer -Path (Join-Path $root 'src') -Recurse -Severity Warning, Error)
if ($lint.Count -gt 0) { $lint | Format-Table -AutoSize | Out-String | Write-Output }

$config = New-PesterConfiguration
$config.Run.Path = Join-Path $root 'tests'
$config.Run.PassThru = $true
$config.Output.Verbosity = 'Detailed'
$result = Invoke-Pester -Configuration $config

if ($lint.Count -gt 0 -or $result.Result -ne 'Passed') {
    Write-Output "CHECKS FAILED: $($lint.Count) lint finding(s), $($result.FailedCount) failed test(s)."
    exit 1
}
Write-Output "CHECKS PASSED: $($result.PassedCount) tests."
