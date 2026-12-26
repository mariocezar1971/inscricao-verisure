# ==========================================================================
#  rebrand-imersao.ps1
#  Troca a marca "Verisure" -> "Workshop Imersao" nas paginas do app e deixa
#  a PROPOSTA (index.html / inscricao.html) generica ("sua empresa").
#
#  NAO toca em nada funcional: chaves verisure_* do localStorage, nome do
#  cache, config __verisure__, URLs/tokens do Supabase (tudo minusculo).
#  Tambem sobe o service worker (sw.js) de verisure-v18 para verisure-v19,
#  para os aparelhos baixarem as paginas novas.
#
#  COMO USAR (PowerShell, dentro da pasta do app):
#     cd "C:\Users\mceza\Dropbox\PROJETOS\APLICATIVOS\HTML\IMERSAO\app_imersao"
#     powershell -ExecutionPolicy Bypass -File .\rebrand-imersao.ps1
#
#  Como e um repositorio git, da para revisar com  git diff  e desfazer tudo
#  com  git checkout -- .  antes de commitar, se quiser.
# ==========================================================================

$ErrorActionPreference = 'Stop'

# Caracteres nao-ASCII montados por codigo (robusto em qualquer PowerShell/encoding)
$ATIL    = [char]0x00E3          # a com til  ->  a-til
$MID     = [char]0x00B7          # ponto medio ·
$IMERSAO = "Imers" + $ATIL + "o" # Imersao com o til correto

$enc = New-Object System.Text.UTF8Encoding($false)   # UTF-8 SEM BOM (preserva acentos)

# Processa apenas texto do app; ignora a pasta .git, imagens, audio, .bat e .py
$alvos = Get-ChildItem -Path . -Recurse -File -Include *.html,*.js,*.webmanifest |
         Where-Object { $_.FullName -notmatch '\\\.git\\' }

$mudados = 0
$total   = 0

foreach ($f in $alvos) {
    $orig = [System.IO.File]::ReadAllText($f.FullName, $enc)
    $t = $orig

    # 1) Rotulo do workshop (vale em todos os arquivos)
    $t = $t.Replace('Workshop Verisure',    'Workshop ' + $IMERSAO)
    $t = $t.Replace('Ferramentas Verisure', 'Ferramentas ' + $IMERSAO)
    $t = $t.Replace($MID + ' Verisure',     $MID + ' ' + $IMERSAO)

    # 2) O que sobrou de "Verisure": na PROPOSTA vira generico; no resto, Imersao
    if ($f.Name -eq 'index.html' -or $f.Name -eq 'inscricao.html') {
        $t = $t.Replace('Verisure', 'sua empresa')
    } else {
        $t = $t.Replace('Verisure', $IMERSAO)
    }

    # 3) Service worker: sobe a versao do cache para v20 (qualquer que seja a atual)
    $t = $t -creplace '"verisure-v\d+"', '"verisure-v20"'

    if ($t -ne $orig) {
        [System.IO.File]::WriteAllText($f.FullName, $t, $enc)
        $mudados++
        Write-Host ("  atualizado: " + $f.Name)
    }
    $total++
}

Write-Host ""
Write-Host ("Concluido. Arquivos verificados: " + $total + " | alterados: " + $mudados)
Write-Host "Revise com 'git diff' e publique com 'git add -A; git commit; git push'."
Write-Host "Depois, no celular/Hub, toque em '~ Atualizar' (ou Ctrl+Shift+R) para pegar a versao nova."
