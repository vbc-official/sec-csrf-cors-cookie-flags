<#
.SYNOPSIS
PowerShell runner for standalone skill repository sec-csrf-cors-cookie-flags.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/sec-csrf-cors-cookie-flags'
)

$ErrorActionPreference = 'Stop'
$SkillId = '164'
$SkillSlug = 'sec-csrf-cors-cookie-flags'
$RepoUrl = 'https://github.com/vbc-official/sec-csrf-cors-cookie-flags.git'

$RequiredInputs = @(
    @{ Field = 'Frontend & API Origins'; Detail = 'Exact production, staging, and preview origins allowed to call the API.' },
    @{ Field = 'Auth Transport Mechanism'; Detail = 'Cookie-based sessions, Bearer tokens in headers, or hybrid flows.' },
    @{ Field = 'Middleware Stack'; Detail = 'Reverse proxy (Nginx/Cloudflare) and application framework CORS/cookie configuration.' },
    @{ Field = 'State-Changing Endpoints'; Detail = 'All POST, PUT, PATCH, DELETE routes and any GET route with side effects.' }
)
$Checklist = @(
    'Exact-match CORS middleware with `Vary: Origin` and `null` origin rejection.',
    'Hardened session cookie configuration (`__Host-`, `HttpOnly`, `Secure`, `SameSite`).',
    'Anti-CSRF token validation middleware covering all state-changing endpoints.',
    'Integration tests for evil origin, subdomain suffix bypass, and missing CSRF token.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Hardening CORS Allowlists, CSRF Tokens, and SameSite Cookie Flags'
            Category = 'Cybersecurity & AppSec'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
