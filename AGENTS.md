# Instructions for coding agents

A PowerShell module that checks Markdown handover notes. It must run on Windows PowerShell 5.1 and PowerShell 7.

## Before you say a change is done

Run `./tools/Invoke-Checks.ps1` and report its last line. Tests use Pester 5 syntax.

## Rules

- Change only what the task asks for. Suggest anything else in the pull request text instead of adding it.
- Do not delete or loosen a test or a validation rule. If one has to change, stop and explain why.
- Every new behaviour needs a test that fails when that behaviour is removed.
- Do not hide errors with `-ErrorAction SilentlyContinue` or an empty `catch`.
- Do not add module dependencies.