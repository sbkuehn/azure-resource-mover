<#
.SYNOPSIS
  Basic Azure Resource Mover flow in PowerShell.

.AUTHOR
Shannon Eldridge-Kuehn
(c) 2025

.VERSION
1.1

.NOTES
  Requires: Az.Accounts, Az.ResourceMover
  Update variables before running.
#>

$subscriptionName = "MySubName"
$moveRgName = "rg-move"
$moveCollectionName = "eastus-to-centralus-move"
$collectionLocation = "EastUS"
$sourceVmResourceId = $null  # Set this to your VM resource ID

# Resolve subscription ID
$subId = (Get-AzSubscription -SubscriptionName $subscriptionName).Id
Set-AzContext -SubscriptionId $subId

# Register provider
Register-AzResourceProvider -ProviderNamespace Microsoft.Migrate

# Create move collection
New-AzResourceMoverMoveCollection `
  -Name $moveCollectionName `
  -ResourceGroupName $moveRgName `
  -Location $collectionLocation

# Add VM (example)
if (-not $sourceVmResourceId) {
  throw "Set `$sourceVmResourceId to a valid resource ID before running."
}

Add-AzResourceMoverMoveResource `
  -MoveCollectionName $moveCollectionName `
  -ResourceGroupName $moveRgName `
  -Location $collectionLocation `
  -ResourceId $sourceVmResourceId

# Resolve dependencies
Resolve-AzResourceMoverMoveCollectionDependency `
  -MoveCollectionName $moveCollectionName `
  -ResourceGroupName $moveRgName

# Prepare
Invoke-AzResourceMoverPrepare `
  -MoveCollectionName $moveCollectionName `
  -ResourceGroupName $moveRgName

# Commit
Invoke-AzResourceMoverCommit `
  -MoveCollectionName $moveCollectionName `
  -ResourceGroupName $moveRgName

Write-Output "Resource Mover flow complete. Validate in target region before cleanup."
