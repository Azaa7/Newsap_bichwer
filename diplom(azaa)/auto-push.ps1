param(
    [string]$Branch = "",
    [int]$IntervalSeconds = 30,
    [string]$CommitMessagePrefix = "auto: thesis update",
    [switch]$RunOnce
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $RepoRoot

function Resolve-BranchName {
    param([string]$Requested)

    if ($Requested -and $Requested.Trim().Length -gt 0) {
        return $Requested.Trim()
    }

    $current = (git branch --show-current 2>$null).Trim()
    if ($current) {
        return $current
    }

    return "main"
}

function Ensure-GitRepo {
    $inside = (git rev-parse --is-inside-work-tree 2>$null)
    if ($LASTEXITCODE -ne 0 -or $inside -ne "true") {
        throw "This folder is not a git repository. Run 'git init' first in $RepoRoot"
    }
}

function Ensure-Branch {
    param([string]$TargetBranch)

    $current = (git branch --show-current 2>$null).Trim()

    if (-not $current) {
        git checkout -b $TargetBranch | Out-Null
        return
    }

    if ($current -ne $TargetBranch) {
        git switch $TargetBranch 2>$null | Out-Null
        if ($LASTEXITCODE -ne 0) {
            git checkout -b $TargetBranch | Out-Null
        }
    }
}

function Has-OriginRemote {
    $origin = (git remote get-url origin 2>$null)
    return ($LASTEXITCODE -eq 0 -and $origin)
}

function Invoke-AutoPushCycle {
    param(
        [string]$TargetBranch,
        [string]$MessagePrefix
    )

    git add -A

    $changes = git status --porcelain
    if (-not $changes) {
        Write-Host "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] No changes."
        return
    }

    $commitMessage = "$MessagePrefix $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
    git commit -m $commitMessage

    if ($LASTEXITCODE -ne 0) {
        throw "Commit failed. Check git user.name/user.email and repository state."
    }

    if (-not (Has-OriginRemote)) {
        Write-Warning "Commit created locally, but origin remote is not configured yet."
        return
    }

    $upstream = (git rev-parse --abbrev-ref "$TargetBranch@{upstream}" 2>$null)
    if ($LASTEXITCODE -eq 0 -and $upstream) {
        git push origin $TargetBranch
    }
    else {
        git push -u origin $TargetBranch
    }

    if ($LASTEXITCODE -eq 0) {
        Write-Host "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] Pushed to origin/$TargetBranch"
    }
    else {
        throw "Push failed. Verify network/authentication/remote settings."
    }
}

Ensure-GitRepo
$targetBranch = Resolve-BranchName -Requested $Branch
Ensure-Branch -TargetBranch $targetBranch

Write-Host "Auto-push is watching $RepoRoot"
Write-Host "Branch: $targetBranch"
Write-Host "Interval: $IntervalSeconds sec"

if ($RunOnce) {
    Invoke-AutoPushCycle -TargetBranch $targetBranch -MessagePrefix $CommitMessagePrefix
    exit 0
}

while ($true) {
    try {
        Invoke-AutoPushCycle -TargetBranch $targetBranch -MessagePrefix $CommitMessagePrefix
    }
    catch {
        Write-Warning $_
    }

    Start-Sleep -Seconds $IntervalSeconds
}
