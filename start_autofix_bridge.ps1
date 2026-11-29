Start-Process -FilePath 'python' -ArgumentList '"C:\dev\TID-Rebuild\TheosWin\autofix_bridge.py"' -WorkingDirectory 'C:\dev\TID-Rebuild\TheosWin' -WindowStyle Hidden
Write-Host 'Autofix bridge started on 0.0.0.0:8787'
