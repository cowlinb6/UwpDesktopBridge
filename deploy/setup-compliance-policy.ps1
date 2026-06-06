<#
.SYNOPSIS
    Registers the signaling bot as a Teams compliance recording application and
    assigns its policy to a single pilot user, so Teams auto-invites the bot to
    that user's calls/meetings.

.DESCRIPTION
    Run from a Windows machine with the Microsoft Teams PowerShell module.
    The pilot user is the only account affected.

.NOTES
    Requires Teams admin. Install the module:  Install-Module MicrosoftTeams
#>

param(
    [Parameter(Mandatory = $true)] [string] $BotAppId,      # = app registration / Azure Bot Client ID
    [Parameter(Mandatory = $true)] [string] $PilotUserUpn,  # e.g. tester@contoso.onmicrosoft.com
    [string] $ApplicationName = "Signaling PoC Recorder",
    [string] $PolicyName      = "SignalingPoCPolicy"
)

$ErrorActionPreference = "Stop"

Import-Module MicrosoftTeams
Connect-MicrosoftTeams

Write-Host "Registering compliance recording application for bot $BotAppId ..."
New-CsTeamsComplianceRecordingApplication `
    -Identity ("Tag:" + $PolicyName + "/" + $BotAppId) `
    -Parent  $PolicyName `
    -Id      $BotAppId

Write-Host "Creating compliance recording policy '$PolicyName' ..."
New-CsTeamsComplianceRecordingPolicy `
    -Identity $PolicyName `
    -Enabled  $true `
    -Description $ApplicationName

Write-Host "Assigning policy to pilot user $PilotUserUpn ..."
Grant-CsTeamsComplianceRecordingPolicy `
    -Identity   $PilotUserUpn `
    -PolicyName $PolicyName

Write-Host "Done. Policy propagation can take a while. Place a test call as $PilotUserUpn."
Write-Host "To remove later: Grant-CsTeamsComplianceRecordingPolicy -Identity $PilotUserUpn -PolicyName `$null; Remove-CsTeamsComplianceRecordingPolicy -Identity $PolicyName"
