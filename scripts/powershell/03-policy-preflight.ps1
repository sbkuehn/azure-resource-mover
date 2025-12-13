<#
.SYNOPSIS
  Example Azure Policy preflight for a target landing zone resource group.

.AUTHOR
Shannon Eldridge-Kuehn
(c) 2025

.VERSION
1.1

.NOTES
  Requires: Az.Resources
  Replace policy name and scope with your standards.
#>

$subscriptionName = "MySubName"
$targetRgName = "centralus-landingzone"
$assignmentName = "target-region-hardening"

$subId = (Get-AzSubscription -SubscriptionName $subscriptionName).Id
Set-AzContext -SubscriptionId $subId

$scope = "/subscriptions/$subId/resourceGroups/$targetRgName"

# Example built-in policy definition name
$policy = Get-AzPolicyDefinition -Name "audit-vm-managed-disks"

New-AzPolicyAssignment `
  -Name $assignmentName `
  -Scope $scope `
  -PolicyDefinition $policy

Write-Output "Policy assignment created at scope: $scope"
