<#
.SYNOPSIS
  Basic Azure Resource Mover flow in PowerShell.

.DESCRIPTION
  Moves one VM to another region. It stops before the move if anything the VM depends on
  is missing from the collection, then stops again so you can test before the final commit.

.AUTHOR
Shannon Eldridge-Kuehn
(c) 2025

.VERSION
1.2 (December 27, 2026)

.NOTES
  Requires: Az.Accounts, Az.Resources, Az.ResourceMover
  Update variables before running. Create both the move and target resource groups first.
  If the script stops on missing dependencies, run 02-resource-mover-auto-dependencies.ps1, then run this one again.

.LINK
  https://learn.microsoft.com/azure/resource-mover/tutorial-move-region-powershell
#>

$ErrorActionPreference = "Stop"

$subscriptionName = "MySubName"
$moveRgName = "rg-move"
$moveCollectionName = "eastus-to-centralus-move"
$sourceRegion = "eastus"
$targetRegion = "centralus"
$collectionLocation = "eastus2"  # where Azure keeps the move details, not your resources
$sourceRgName = "app-rg"
$targetRgName = "centralus-app-rg"
$vmName = "app01"

# Resolve subscription ID
$subId = (Get-AzSubscription -SubscriptionName $subscriptionName).Id
Set-AzContext -SubscriptionId $subId | Out-Null

$move = @{ MoveCollectionName = $moveCollectionName; ResourceGroupName = $moveRgName }

# Register provider
Register-AzResourceProvider -ProviderNamespace Microsoft.Migrate | Out-Null
while ((Get-AzResourceProvider -ProviderNamespace Microsoft.Migrate).RegistrationState -contains "Registering") {
  Start-Sleep -Seconds 5
}

# Create the move collection the first time through
$collection = Get-AzResourceMoverMoveCollection -ResourceGroupName $moveRgName |
  Where-Object Name -eq $moveCollectionName

if (-not $collection) {
  New-AzResourceMoverMoveCollection `
    -Name $moveCollectionName `
    -ResourceGroupName $moveRgName `
    -SourceRegion $sourceRegion `
    -TargetRegion $targetRegion `
    -Location $collectionLocation `
    -EnableSystemAssignedIdentity | Out-Null

  $collection = Get-AzResourceMoverMoveCollection -Name $moveCollectionName -ResourceGroupName $moveRgName

  # A new identity can take a moment to show up. Remove both roles when the move is finished
  Start-Sleep -Seconds 30
  foreach ($role in "Contributor", "User Access Administrator") {
    New-AzRoleAssignment -ObjectId $collection.IdentityPrincipalId -RoleDefinitionName $role -Scope "/subscriptions/$subId" | Out-Null
  }

  # Add the source resource group, pointed at the target group that already exists
  Add-AzResourceMoverMoveResource @move `
    -Name $sourceRgName `
    -SourceId "/subscriptions/$subId/resourceGroups/$sourceRgName" `
    -ExistingTargetId "/subscriptions/$subId/resourceGroups/$targetRgName" | Out-Null

  # Add the VM
  $vmSettings = New-Object Microsoft.Azure.PowerShell.Cmdlets.ResourceMover.Models.VirtualMachineResourceSettings
  $vmSettings.ResourceType = "Microsoft.Compute/virtualMachines"
  $vmSettings.TargetResourceName = $vmName

  Add-AzResourceMoverMoveResource @move `
    -Name $vmName `
    -SourceId "/subscriptions/$subId/resourceGroups/$sourceRgName/providers/Microsoft.Compute/virtualMachines/$vmName" `
    -ResourceSetting $vmSettings | Out-Null
}

# Resolve dependencies
Resolve-AzResourceMoverMoveCollectionDependency @move | Out-Null
$unresolved = Get-AzResourceMoverUnresolvedDependency @move -DependencyLevel Descendant
if ($unresolved) {
  throw "Add these to the collection first: $($unresolved.Id -join ', ')"
}

# The target resource group already exists, so its part can be committed right away
Invoke-AzResourceMoverCommit @move -MoveResource $sourceRgName | Out-Null

$names = (Get-AzResourceMoverMoveResource @move | Where-Object Name -ne $sourceRgName).Name

# Prepare
Invoke-AzResourceMoverPrepare @move -MoveResource $names

# Initiate. This creates the resources in the target region, so plan for downtime on the source VM
Invoke-AzResourceMoverInitiateMove @move -MoveResource $names

# Commit, once you've tested
$answer = Read-Host "Test the new resources in $targetRegion, then type 'commit' to finish"
if ($answer -ne "commit") {
  Write-Output "Not committed. Run Invoke-AzResourceMoverDiscard to back out, or Invoke-AzResourceMoverCommit to finish."
  return
}
Invoke-AzResourceMoverCommit @move -MoveResource $names

Write-Output "Resource Mover flow complete. Delete the source resources once you're comfortable."
