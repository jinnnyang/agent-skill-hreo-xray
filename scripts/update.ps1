#Requires -Modules Microsoft.PowerShell.Utility

# Exit on error
$ErrorActionPreference = 'Stop'

<#
.SYNOPSIS
    Recursively downloads files and directories from a specified path in a GitHub repository.

.DESCRIPTION
    This function connects to the GitHub API to fetch the contents of a given repository path.
    It recursively traverses directories, recreating the structure locally and downloading all files.

.PARAMETER Owner
    The owner of the GitHub repository.

.PARAMETER Repo
    The name of the GitHub repository.

.PARAMETER Branch
    The branch to download from. Defaults to 'main'.

.PARAMETER SourcePath
    The path within the repository to download. If empty, it starts from the root.

.PARAMETER DestinationDir
    The local path where the content will be saved.

.EXAMPLE
    Copy-GitHubDirectory -Owner "XTLS" -Repo "Xray-docs-next" -SourcePath "docs" -DestinationDir "./references"
    This will download the entire 'docs' folder from the 'main' branch of 'XTLS/Xray-docs-next' into the local './references' directory.
#>
function Copy-GitHubDirectory {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Owner,
        [Parameter(Mandatory = $true)]
        [string]$Repo,
        [string]$Branch = 'main',
        [string]$SourcePath = '',
        [Parameter(Mandatory = $true)]
        [string]$DestinationDir
    )

    # The core recursive download function
    function Download-Recursive {
        param(
            [string]$ApiUrl,
            [string]$CurrentDestination
        )

        # Ensure the destination directory for the current level exists
        if (-not (Test-Path -Path $CurrentDestination -PathType Container)) {
            New-Item -Path $CurrentDestination -ItemType Directory -Force | Out-Null
        }

        try {
            $items = Invoke-RestMethod -Uri $ApiUrl -Method Get -Headers @{ "Accept" = "application/vnd.github.v3+json" }
        }
        catch {
            Write-Error "Failed to fetch content from $ApiUrl. Error: $($_.Exception.Message)"
            return
        }

        foreach ($item in $items) {
            $itemLocalPath = Join-Path $CurrentDestination $item.name
            
            if ($item.type -eq 'file') {
                Write-Host "Downloading file: $($item.path)"
                try {
                    Invoke-WebRequest -Uri $item.download_url -OutFile $itemLocalPath
                }
                catch {
                    Write-Error "Failed to download `"$($item.download_url)`". Error: $($_.Exception.Message)"
                }
            }
            elseif ($item.type -eq 'dir') {
                Write-Host "Entering directory: $($item.path)"
                # Recursively call the function for the subdirectory
                Download-Recursive -ApiUrl $item.url -CurrentDestination $itemLocalPath
            }
        }
    }

    # Construct the initial API URL
    $initialApiUrl = "https://api.github.com/repos/$Owner/$Repo/contents/$SourcePath`?ref=$Branch"
    
    Write-Host "Starting download from repository: $Owner/$Repo/$SourcePath"
    Write-Host "Saving to local directory: $DestinationDir"

    # Start the recursive download process
    Download-Recursive -ApiUrl $initialApiUrl -CurrentDestination $DestinationDir
    
    Write-Host "Download process completed."
}


# --- Script Execution ---

# GitHub repository details for the specific task
$owner = "XTLS"
$repo = "Xray-docs-next"
$branch = "main"
$sourceDocsPath = "docs"

# Destination directory relative to the script's location
$destination = Join-Path $PSScriptRoot "../references"

# Call the main function to perform the sync
Copy-GitHubDirectory -Owner $owner -Repo $repo -Branch $branch -SourcePath $sourceDocsPath -DestinationDir $destination
