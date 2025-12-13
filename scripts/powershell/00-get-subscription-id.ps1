<# 
.SYNOPSIS
  Get your Azure subscription GUID quickly and store it in a variable.

.AUTHOR
Shannon Eldridge-Kuehn
(c) 2025

.VERSION
1.1

.NOTES
  Requires: Az.Accounts
#>

# List subscriptions you can access
Get-AzSubscription | Select-Object Name, Id | Format-Table -AutoSize

# Set your subscription GUID as a variable by name
$subId = (Get-AzSubscription -SubscriptionName "MySubName").Id

# Optional: set context explicitly
Set-AzContext -SubscriptionId $subId

Write-Output "Active subscription ID: $subId"
