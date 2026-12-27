# Azure Resource Mover Blog Repo

This repository contains example PowerShell scripts you can reuse for Azure Resource Mover and repeatable region moves.

## Contents

- `scripts/powershell/00-get-subscription-id.ps1`  
  Quick ways to grab your subscription GUID and set it as a variable.

- `scripts/powershell/01-resource-mover-basic-flow.ps1`  
  A basic end-to-end Resource Mover flow in PowerShell.

- `scripts/powershell/02-resource-mover-auto-dependencies.ps1`  
  Finds unresolved dependencies, then adds them to the move collection. Run it when script 01 stops on missing dependencies.

- `scripts/powershell/03-policy-preflight.ps1`  
  Example policy assignment to validate your target landing zone before moving.

- `scripts/powershell/04-export-post-move-baseline.ps1`  
  Export a post-move resource group as ARM for baselining, then optionally decompile to Bicep.

## Notes

- Commands require the Az PowerShell modules (`Az.Accounts`, `Az.ResourceMover`, `Az.Resources`).
- Always validate the supported resources matrix before planning a move.
- Test the workflow in a non-production subscription first.

## License

MIT. See `LICENSE`.
