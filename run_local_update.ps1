# Aggiornamento locale dati MIMIT: scarica, rigenera data.js, commit e push.
# Pensato per essere lanciato da Utilità di pianificazione di Windows.
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$log = Join-Path $PSScriptRoot 'local_update.log'
Start-Transcript -Path $log -Append | Out-Null

try {
    # Solo branch main, working tree pulito a parte data.js
    git checkout main
    git pull --rebase --autostash

    python update_mimit_data.py
    if ($LASTEXITCODE -ne 0) { throw "update_mimit_data.py fallito (exit $LASTEXITCODE)" }

    git diff --quiet data.js
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Nessuna modifica a data.js, niente commit."
    } else {
        git add data.js
        $stamp = (Get-Date).ToUniversalTime().ToString('yyyy-MM-dd HH:mm') + ' UTC'
        git commit -m "🔄 Auto-update MIMIT data (local) - $stamp"
        git push
        Write-Host "Commit e push completati."
    }
}
catch {
    Write-Host "ERRORE: $_"
    exit 1
}
finally {
    Stop-Transcript | Out-Null
}
