# Git and release

This directory starts a clean independent history on branch final. Existing remote branches/history are untouched. A new branch does not remove old mpm.exe/large objects from the remote repository. Options: retain the old branches as historical evidence and publish final; use a separate clean repository; or separately authorize a coordinated history cleanup later. Do not force-push or rewrite history without explicit approval.

After reviewing the local commit, run:
```powershell
git push -u origin final
```

After that branch is uploaded and after confirming model distribution permissions:
```powershell
$models = Get-Content .\models\manifest.json -Raw | ConvertFrom-Json
$assets = @($models.PSObject.Properties | ForEach-Object { Join-Path '..\PneumoAI_RELEASE_MODELS' $_.Value.File })
gh release create v6.0.0 @assets --repo BERK3834/PneumoAI --target final --title "PneumoAI V6 final" --notes-file .\docs\RELEASE_NOTES.md
```
Neither command is executed during preparation. Authentication is a manual step. If branch final already exists remotely, inspect it before pushing; do not use --force.
