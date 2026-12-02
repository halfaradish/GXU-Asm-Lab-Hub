# gen.ps1 - generate student-ID-dependent files from *.tpl templates
# Called by setup.bat. Reads <repo>\student.ini, no arguments needed.
# Placeholders supported in any *.tpl file (outside tools\):
#   %%ID%%        full student ID, e.g. 2024000000
#   %%ID4%%       last 4 digits, leading zeros kept, e.g. 0000
#   %%ID4_REV%%   last 4 digits reversed for `db`, e.g. 0,0,0,0
#   %%ID_ASCII%%  hex ASCII bytes of full ID, e.g. 32 30 32 34 ...
#   %%NAME%%      student name
#   %%NAMEPY%%    student name in pinyin, e.g. Zhang San (lab4 pattern string)
#   %%CLASS%%     class name

$ErrorActionPreference = 'Stop'

$root = Split-Path $PSScriptRoot -Parent
$ini  = Join-Path $root 'student.ini'

if (-not (Test-Path $ini)) {
    Write-Host '[ERROR] student.ini not found. Run setup.bat first.'
    exit 1
}

# student.ini may be written by cmd (ANSI/GBK) or edited as UTF-8.
# Try strict UTF-8 first, then fall back to the system ANSI code page.
$iniBytes = [System.IO.File]::ReadAllBytes($ini)
$utf8Strict = New-Object System.Text.UTF8Encoding($false, $true)
try {
    $iniText = $utf8Strict.GetString($iniBytes)
} catch {
    $iniText = [System.Text.Encoding]::Default.GetString($iniBytes)
}
$iniText = $iniText.TrimStart([char]0xFEFF)

$cfg = @{}
$iniText -split "`r?`n" | Where-Object { $_ -match '^\s*[^#].*=' } | ForEach-Object {
    $k, $v = $_ -split '=', 2
    $cfg[$k.Trim()] = $v.Trim()
}

$id = $cfg['id']
if (-not $id) { Write-Host '[ERROR] student.ini has no id= line'; exit 1 }
if ($id -notmatch '^\d{4,}$') { Write-Host "[ERROR] id must be at least 4 digits: $id"; exit 1 }

# Keep everything as strings: 0015 must keep its leading zero.
$last4 = $id.Substring($id.Length - 4)       # e.g. 0000
$rev   = -join ($last4[3..0])                # e.g. 0000 (low address = lowest digit)
$ascii = ($id.ToCharArray() | ForEach-Object { '{0:X2}' -f [int]$_ }) -join ' '

if (-not $cfg['pinyin']) {
    Write-Host '[WARN] student.ini has no pinyin= line; %%NAMEPY%% will be empty (lab4 needs it)'
}

$map = @{
    'ID'       = $id
    'ID4'      = $last4
    'ID4_REV'  = ($rev.ToCharArray() -join ',')
    'ID_ASCII' = $ascii
    'NAME'     = [string]$cfg['name']
    'NAMEPY'   = [string]$cfg['pinyin']
    'CLASS'    = [string]$cfg['class']
}

$tpls = Get-ChildItem -Path $root -Recurse -Filter *.tpl |
        Where-Object { $_.FullName -notmatch '\\tools\\' }

if (-not $tpls) {
    Write-Host 'No *.tpl files found, nothing to generate.'
    exit 0
}

foreach ($t in $tpls) {
    $out  = $t.FullName.Substring(0, $t.FullName.Length - 4)   # strip ".tpl"
    $text = Get-Content $t.FullName -Raw -Encoding UTF8
    foreach ($k in $map.Keys) { $text = $text.Replace("%%$k%%", $map[$k]) }
    # normalize to CRLF: DOS `type`/DEBUG need CRLF, LF-only renders as stair steps
    $text = $text -replace "`r`n", "`n"
    $text = $text -replace "`n", "`r`n"
    # ANSI/GBK without BOM: safe for MASM and cmd
    Set-Content -Path $out -Value $text -Encoding Default
    Write-Host ("generated: " + $out.Substring($root.Length + 1))
}

Write-Host "OK (student id: $id)"
