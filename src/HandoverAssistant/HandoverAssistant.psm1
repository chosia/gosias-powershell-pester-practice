Set-StrictMode -Version Latest

function ConvertFrom-HandoverNote {
    <#
    .SYNOPSIS
    Reads one Markdown note and returns its "key: value" header as an object.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [Alias('FullName')]
        [string] $Path
    )
    process {
        $lines = @(Get-Content -LiteralPath $Path -Encoding UTF8 -ErrorAction Stop)
        $fields = @{}
        if ($lines.Count -gt 0 -and $lines[0].Trim() -eq '---') {
            foreach ($line in ($lines | Select-Object -Skip 1)) {
                if ($line.Trim() -eq '---') { break }
                if ($line -match '^\s*(?<key>\w+)\s*:\s*(?<value>.*?)\s*$') {
                    $fields[$Matches['key']] = $Matches['value']
                }
            }
        }
        [pscustomobject]@{
            Id     = $fields['id']
            Title  = $fields['title']
            Owner  = $fields['owner']
            Status = $fields['status']
            File   = Split-Path -Path $Path -Leaf
        }
    }
}

function Get-HandoverNote {
    <#
    .SYNOPSIS
    Returns every Markdown note in a folder. Fails if the folder does not exist.
    .PARAMETER Owner
    Returns only notes with exactly this owner, ignoring case. Wildcards are not expanded.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string] $Path,
        [ValidateNotNullOrEmpty()] [string] $Owner
    )
    Get-ChildItem -LiteralPath $Path -Filter '*.md' -File -ErrorAction Stop |
        Sort-Object -Property Name |
        ConvertFrom-HandoverNote |
        Where-Object { -not $PSBoundParameters.ContainsKey('Owner') -or $_.Owner -eq $Owner }
}

function Get-HandoverOwner {
    <#
    .SYNOPSIS
    Returns distinct owner names in alphabetical order.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]] $Note
    )
    $Note | ForEach-Object { $_.Owner } |
        Where-Object { -not [string]::IsNullOrWhiteSpace($_) } |
        Sort-Object -Unique
}

function Test-HandoverNote {
    <#
    .SYNOPSIS
    Returns one finding per broken rule. No output means every note is valid.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]] $Note
    )
    $allowedStatus = 'draft', 'reviewed', 'released'

    foreach ($item in $Note) {
        foreach ($field in 'Id', 'Title', 'Owner', 'Status') {
            if ([string]::IsNullOrWhiteSpace($item.$field)) {
                [pscustomobject]@{ File = $item.File; Rule = 'RequiredField'; Message = "$field is missing" }
            }
        }
        if ($item.Status -and $item.Status -notin $allowedStatus) {
            [pscustomobject]@{ File = $item.File; Rule = 'AllowedStatus'; Message = "Unknown status '$($item.Status)'" }
        }
    }

    # Two notes with one ID make every cross-reference to that ID ambiguous.
    $Note | Where-Object { $_.Id } | Group-Object -Property Id | Where-Object { $_.Count -gt 1 } | ForEach-Object {
        [pscustomobject]@{ File = ($_.Group.File -join ', '); Rule = 'UniqueId'; Message = "ID '$($_.Name)' is used $($_.Count) times" }
    }
}

function ConvertTo-HandoverReport {
    <#
    .SYNOPSIS
    Turns notes into a small HTML table. All note text is HTML-encoded.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]] $Note
    )
    $rows = foreach ($item in $Note) {
        $cells = foreach ($field in 'Id', 'Title', 'Owner', 'Status') {
            '<td>{0}</td>' -f [System.Net.WebUtility]::HtmlEncode($item.$field)
        }
        '<tr>{0}</tr>' -f ($cells -join '')
    }
    "<table>`n<tr><th>Id</th><th>Title</th><th>Owner</th><th>Status</th></tr>`n$($rows -join "`n")`n</table>"
}

Export-ModuleMember -Function ConvertFrom-HandoverNote, Get-HandoverNote, Get-HandoverOwner, Test-HandoverNote, ConvertTo-HandoverReport
