<#
.SYNOPSIS
  Export a post-move resource group as an ARM template for baselining.

.AUTHOR
Shannon Eldridge-Kuehn
(c) 2025

.VERSION
1.1

.NOTES
  Requires: Az.Resources
  If you want Bicep output, run `bicep decompile` on the exported JSON.
#>

$postMoveRgName = "centralus-app-rg"
$outDir = Join-Path -Path $PSScriptRoot -ChildPath "..\..\out"
New-Item -ItemType Directory -Path $outDir -Force | Out-Null

$outPath = Join-Path -Path $outDir -ChildPath "$postMoveRgName.json"

Export-AzResourceGroup `
  -ResourceGroupName $postMoveRgName `
  -Path $outPath

Write-Output "Exported ARM template to: $outPath"
Write-Output "Optional: bicep decompile `"$outPath`""
