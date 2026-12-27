<#
.SYNOPSIS
  Automatically add required dependencies for a move collection.

.AUTHOR
Shannon Eldridge-Kuehn
(c) 2025

.VERSION
1.2 (December 27, 2026)

.NOTES
  Requires: Az.ResourceMover
#>

$ErrorActionPreference = "Stop"

$moveRgName = "rg-move"
$moveCollectionName = "eastus-to-centralus-move"

# Resource types this script can add for you
$settings = @{
  "Microsoft.Compute/availabilitySets"      = "AvailabilitySetResourceSettings"
  "Microsoft.Network/loadBalancers"         = "LoadBalancerResourceSettings"
  "Microsoft.Network/networkInterfaces"     = "NetworkInterfaceResourceSettings"
  "Microsoft.Network/networkSecurityGroups" = "NetworkSecurityGroupResourceSettings"
  "Microsoft.Network/publicIPAddresses"     = "PublicIPAddressResourceSettings"
  "Microsoft.Network/virtualNetworks"       = "VirtualNetworkResourceSettings"
}

$dependencies = Get-AzResourceMoverUnresolvedDependency `
  -MoveCollectionName $moveCollectionName `
  -ResourceGroupName $moveRgName `
  -DependencyLevel Descendant

foreach ($item in $dependencies) {
  # An ID ends in /providers/<namespace>/<type>/<name>
  $parts = ($item.Id -split "/providers/")[-1] -split "/"
  $type = $settings.Keys | Where-Object { $_ -eq "$($parts[0])/$($parts[1])" }

  if (-not $type) {
    Write-Warning "Add this one by hand: $($item.Id)"
    continue
  }

  $target = New-Object "Microsoft.Azure.PowerShell.Cmdlets.ResourceMover.Models.$($settings[$type])"
  $target.ResourceType = $type
  $target.TargetResourceName = $parts[2]

  Add-AzResourceMoverMoveResource `
    -MoveCollectionName $moveCollectionName `
    -ResourceGroupName $moveRgName `
    -Name $parts[2] `
    -SourceId $item.Id `
    -ResourceSetting $target | Out-Null
}

# Check again, since a new resource can bring its own dependencies
Resolve-AzResourceMoverMoveCollectionDependency `
  -MoveCollectionName $moveCollectionName `
  -ResourceGroupName $moveRgName | Out-Null

$left = @(Get-AzResourceMoverUnresolvedDependency `
  -MoveCollectionName $moveCollectionName `
  -ResourceGroupName $moveRgName `
  -DependencyLevel Descendant)

Write-Output "$($left.Count) dependencies left. Run this again if that number isn't 0."
