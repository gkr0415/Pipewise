<#
.SYNOPSIS
    Creates the project's labels, milestones and issues in a GitHub repository from backlog/*.md.

.DESCRIPTION
    Uses the GitHub CLI (gh). Everything is created by the account currently logged in to gh,
    and every issue is assigned to that account (@me), so your name appears as author and assignee.

    Safe to re-run: labels are updated, milestones that exist are kept, and issues whose
    [Mx-yy] backlog ID already appears in an issue title are skipped.

    "Depends on" references are converted into links to the real issue numbers.

.PARAMETER Repo
    Target repository as owner/name.

.PARAMETER DryRun
    Parse and validate the backlog and print what would be created, without calling GitHub.

.PARAMETER NoAssign
    Do not assign issues to yourself.

.EXAMPLE
    .\scripts\Import-GitHubIssues.ps1 -DryRun

.EXAMPLE
    .\scripts\Import-GitHubIssues.ps1 -Repo your-user/pipewise
#>
[CmdletBinding()]
param(
    [ValidatePattern('^[\w.-]+/[\w.-]+$')]
    [string]$Repo,
    [string]$BacklogDir = (Join-Path $PSScriptRoot '..\backlog'),
    [switch]$DryRun,
    [switch]$NoAssign,
    [int]$DelayMs = 1500
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
$utf8NoBom = New-Object System.Text.UTF8Encoding $false

if (-not $DryRun -and -not $Repo) {
    throw 'Specify -Repo owner/name (or use -DryRun to only validate the backlog).'
}

function Invoke-Gh {
    param([string[]]$Arguments)
    $output = & gh @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "gh $($Arguments[0]) $($Arguments[1]) failed with exit code $LASTEXITCODE"
    }
    return $output
}

function Read-BacklogIssues {
    param([string]$Dir)
    $result = New-Object System.Collections.Generic.List[object]
    $files = Get-ChildItem -Path $Dir -Filter 'M*.md' | Sort-Object Name
    foreach ($file in $files) {
        $current = $null
        foreach ($line in (Get-Content -Path $file.FullName -Encoding UTF8)) {
            if ($line -match '^## \[(M\d-\d{2})\] (.+)$') {
                if ($null -ne $current) { $result.Add($current) }
                $current = [pscustomobject]@{
                    Id        = $Matches[1]
                    Title     = "[$($Matches[1])] $($Matches[2].Trim())"
                    Labels    = @()
                    DependsOn = @()
                    BodyLines = New-Object System.Collections.Generic.List[string]
                    File      = $file.Name
                }
                continue
            }
            if ($null -eq $current) { continue }
            if ($line -match '^- \*\*Labels:\*\*\s*(.+)$') {
                $current.Labels = @($Matches[1] -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
                continue
            }
            if ($line -match '^- \*\*Depends on:\*\*\s*(.+)$') {
                $current.DependsOn = @($Matches[1] -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
                continue
            }
            $current.BodyLines.Add($line)
        }
        if ($null -ne $current) { $result.Add($current) }
    }
    return , $result
}

# ---------------------------------------------------------------- load and validate
$configPath = Join-Path $BacklogDir 'config.json'
$config = Get-Content -Path $configPath -Raw -Encoding UTF8 | ConvertFrom-Json
$labelNames = @($config.labels | ForEach-Object { $_.name })
$milestoneByKey = @{}
foreach ($m in $config.milestones) { $milestoneByKey[$m.key] = $m }

$issues = Read-BacklogIssues -Dir $BacklogDir
$errors = New-Object System.Collections.Generic.List[string]
$seen = @{}
foreach ($issue in $issues) {
    if ($seen.ContainsKey($issue.Id)) { $errors.Add("$($issue.Id): duplicate ID") }
    foreach ($dep in $issue.DependsOn) {
        if (-not $seen.ContainsKey($dep)) { $errors.Add("$($issue.Id): depends on $dep, which is missing or defined later") }
    }
    $seen[$issue.Id] = $true
    foreach ($label in $issue.Labels) {
        if ($labelNames -notcontains $label) { $errors.Add("$($issue.Id): unknown label '$label'") }
    }
    if ($issue.Labels.Count -eq 0) { $errors.Add("$($issue.Id): no labels") }
    if (-not $milestoneByKey.ContainsKey($issue.Id.Substring(0, 2))) { $errors.Add("$($issue.Id): no milestone for prefix") }
    if ($issue.Title -match '[^\x20-\x7E]' -or $issue.Title.Contains('"')) { $errors.Add("$($issue.Id): title must be plain ASCII without double quotes") }
    if (-not (($issue.BodyLines -join "`n") -match '### Acceptance criteria')) { $errors.Add("$($issue.Id): missing acceptance criteria") }
}
if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Host "ERROR $_" -ForegroundColor Red }
    throw "Backlog validation failed with $($errors.Count) error(s)."
}

Write-Host "Backlog OK: $($issues.Count) issues, $($config.milestones.Count) milestones, $($labelNames.Count) labels."
foreach ($m in $config.milestones) {
    $count = @($issues | Where-Object { $_.Id.StartsWith($m.key) }).Count
    Write-Host ("  {0,-45} {1,3} issues" -f $m.title, $count)
}

if ($DryRun) {
    Write-Host ''
    foreach ($issue in $issues) {
        $deps = ''
        if ($issue.DependsOn.Count -gt 0) { $deps = "  (depends on $($issue.DependsOn -join ', '))" }
        Write-Host "$($issue.Title)  [$($issue.Labels -join ', ')]$deps"
    }
    Write-Host ''
    Write-Host 'Dry run only: nothing was sent to GitHub.'
    return
}

# ---------------------------------------------------------------- GitHub
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    throw 'GitHub CLI (gh) not found. Install it from https://cli.github.com/ and run: gh auth login'
}
$login = (Invoke-Gh @('api', 'user', '--jq', '.login')) | Select-Object -First 1
Write-Host "Logged in to GitHub as '$login'. Labels, milestones and issues will be created by this account."
if (-not $NoAssign) { Write-Host "Every issue will be assigned to '$login'." }

Write-Host 'Labels...'
foreach ($label in $config.labels) {
    Invoke-Gh @('label', 'create', $label.name, '--repo', $Repo, '--color', $label.color, '--description', $label.description, '--force') | Out-Null
}

Write-Host 'Milestones...'
$existingMilestones = @(Invoke-Gh @('api', "repos/$Repo/milestones?state=all&per_page=100", '--jq', '.[].title'))
foreach ($m in $config.milestones) {
    if ($existingMilestones -contains $m.title) { continue }
    Invoke-Gh @('api', "repos/$Repo/milestones", '-f', "title=$($m.title)", '-f', "description=$($m.description)") | Out-Null
    Write-Host "  created $($m.title)"
}

Write-Host 'Issues...'
$idToNumber = @{}
$existingJson = (Invoke-Gh @('issue', 'list', '--repo', $Repo, '--state', 'all', '--limit', '2000', '--json', 'number,title')) -join "`n"
foreach ($existing in @($existingJson | ConvertFrom-Json)) {
    if ($existing.title -match '^\[(M\d-\d{2})\]') { $idToNumber[$Matches[1]] = [int]$existing.number }
}

$created = 0
$skipped = 0
foreach ($issue in $issues) {
    if ($idToNumber.ContainsKey($issue.Id)) {
        $skipped++
        continue
    }

    $body = ''
    if ($issue.DependsOn.Count -gt 0) {
        $refs = foreach ($dep in $issue.DependsOn) {
            if ($idToNumber.ContainsKey($dep)) { "#$($idToNumber[$dep]) ($dep)" } else { $dep }
        }
        $body = "**Depends on:** $($refs -join ', ')`n`n"
    }
    $body += ($issue.BodyLines -join "`n").Trim()

    $bodyFile = [System.IO.Path]::GetTempFileName()
    try {
        [System.IO.File]::WriteAllText($bodyFile, $body, $utf8NoBom)
        $ghArgs = @(
            'issue', 'create', '--repo', $Repo,
            '--title', $issue.Title,
            '--body-file', $bodyFile,
            '--milestone', $milestoneByKey[$issue.Id.Substring(0, 2)].title,
            '--label', ($issue.Labels -join ',')
        )
        if (-not $NoAssign) { $ghArgs += @('--assignee', '@me') }
        $url = (Invoke-Gh $ghArgs) | Select-Object -Last 1
    }
    finally {
        Remove-Item -Path $bodyFile -ErrorAction SilentlyContinue
    }

    if ($url -match '/issues/(\d+)') { $idToNumber[$issue.Id] = [int]$Matches[1] }
    $created++
    Write-Host "  #$($idToNumber[$issue.Id]) $($issue.Title)"
    Start-Sleep -Milliseconds $DelayMs   # stay below GitHub's secondary rate limit for content creation
}

Write-Host ''
Write-Host "Done. Created $created issue(s), skipped $skipped existing."
