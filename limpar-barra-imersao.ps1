# ==========================================================================
#  limpar-barra-imersao.ps1
#  Remove os botoes HUB, ROTEIRO e PAINEL da barra de navegacao do topo
#  em TODAS as paginas, INCLUSIVE na central.html (que ja tem, no corpo,
#  os atalhos para Hub, Roteiro, Painel e as demais paginas).
#  Sobe o service worker para verisure-v22 para as paginas novas propagarem.
#  Idempotente: pode rodar de novo sem problema (so mexe no que falta).
#
#  NAO mexe em marca/branding nem em nenhuma outra coisa.
#  Rode DENTRO da pasta do app:
#     cd "C:\Users\mceza\Dropbox\PROJETOS\APLICATIVOS\HTML\IMERSAO\app_imersao"
#     powershell -ExecutionPolicy Bypass -File .\limpar-barra-imersao.ps1
#
#  Revise com  git diff  e desfaca com  git checkout -- .  se quiser.
# ==========================================================================

$ErrorActionPreference = 'Stop'
$enc = New-Object System.Text.UTF8Encoding($false)   # UTF-8 sem BOM

# emojis montados por codigo (robusto em qualquer PowerShell)
$HOME_ = [char]::ConvertFromUtf32(0x1F3E0)   # casinha
$CLIP  = [char]::ConvertFromUtf32(0x1F4CB)   # prancheta
$CHART = [char]::ConvertFromUtf32(0x1F4CA)   # grafico

# estilo exato dos botoes da barra (identico em todos os arquivos)
$STYLE = 'color:#EAF0F8;text-decoration:none;font:700 13.5px system-ui,sans-serif;border:1px solid rgba(255,255,255,.28);border-radius:9px;padding:9px 13px;white-space:nowrap'

$hubA = '<a href="ferramentas.html" style="' + $STYLE + '">' + $HOME_ + ' Hub</a>'
$rotA = '<a href="roteiro.html" style="' + $STYLE + '">' + $CLIP + ' Roteiro</a>'
$paiA = '<a href="painel-facilitador.html" id="vzPainel" style="' + $STYLE + '" title="Abre no computador do facilitador">' + $CHART + ' Painel</a>'

$files = Get-ChildItem -Path . -Recurse -File -Include *.html |
         Where-Object { $_.FullName -notmatch '\\\.git\\' }

$changed = 0
foreach ($f in $files) {
    $o = [System.IO.File]::ReadAllText($f.FullName, $enc)
    $t = $o.Replace($hubA, '').Replace($rotA, '').Replace($paiA, '')
    if ($t -ne $o) {
        [System.IO.File]::WriteAllText($f.FullName, $t, $enc)
        $changed++
        Write-Host ("  barra limpa: " + $f.Name)
    }
}

# service worker: sobe a versao do cache (qualquer que seja a atual) para v21
$sw = Join-Path (Get-Location) 'sw.js'
if (Test-Path $sw) {
    $o = [System.IO.File]::ReadAllText($sw, $enc)
    $t = $o -creplace '"verisure-v\d+"', '"verisure-v22"'
    if ($t -ne $o) { [System.IO.File]::WriteAllText($sw, $t, $enc); Write-Host "  sw.js -> verisure-v22" }
}

Write-Host ""
Write-Host ("Concluido. Paginas com a barra limpa: " + $changed + " (inclusive a Central).")
Write-Host "Publique com: git add -A ; git commit -m 'Barra so com Central' ; git push"
Write-Host "Depois, no Hub/celular, toque em '~ Atualizar' (ou Ctrl+Shift+R)."
