<#
.SYNOPSIS
  Automatically add required dependencies for a move collection.

.AUTHOR
Shannon Eldridge-Kuehn
(c) 2025

.VERSION
1.1

.NOTES
  Requires: Az.ResourceMover
#>

$moveRgName = "rg-move"
$moveCollectionName = "eastus-to-centralus-move"
$collectionLocation = "EastUS"

$collection = Get-AzResourceMoverMoveCollection `
  -Name $moveCollectionName `
  -ResourceGroupName $moveRgName

$dependencies = Get-AzResourceMoverRequiredForMove `
  -MoveCollectionName $collection.Name `
  -ResourceGroupName $moveRgName

foreach ($item in $dependencies) {
  Add-AzResourceMoverMoveResource `
    -MoveCollectionName $collection.Name `
    -ResourceGroupName $moveRgName `
    -Location $collectionLocation `
    -ResourceId $item.ResourceId
}

Write-Output "Added $($dependencies.Count) dependency resources to the move collection."
