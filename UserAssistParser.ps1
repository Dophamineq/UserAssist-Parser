Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

function aA {
    param([string]$x)
    -join ($x.ToCharArray() | ForEach-Object {
        if ($_ -cmatch '[A-Z]') {
            [char]((( [int]$_ - 65 + 13 ) % 26 ) + 65)
        }
        elseif ($_ -cmatch '[a-z]') {
            [char]((( [int]$_ - 97 + 13 ) % 26 ) + 97)
        }
        else { $_ }
    })
}

$cC = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\UserAssist"
$dD = New-Object System.Collections.Generic.List[object]

Get-ChildItem $cC -ErrorAction SilentlyContinue | ForEach-Object {

    $eE = Join-Path $_.PSPath "Count"
    if (-not (Test-Path $eE)) { return }

    $fF = Get-Item $eE

    foreach ($gG in $fF.GetValueNames()) {

        $hH = $fF.GetValue($gG)
        if ($hH.Length -lt 64) { continue }

        $iI = aA $gG
        $jJ = [BitConverter]::ToInt32($hH, 4)
        $kK = [BitConverter]::ToInt64($hH, 60)

        $lL = if ($kK -gt 0) {
            [DateTime]::FromFileTimeUtc($kK).ToLocalTime()
        } else { $null }

        # cType
        if ($iI -match '\.exe$')       { $mM = "EXE" }
        elseif ($iI -match '\.lnk$')   { $mM = "LNK" }
        elseif ($iI -match 'AppX|UWP') { $mM = "UWP" }
        else                           { $mM = "Shell" }

        
        $nN = $true
        if ($mM -in @("EXE","LNK")) {
            try { $nN = Test-Path $iI } catch { $nN = $false }
        }

        $dD.Add([PSCustomObject]@{
            Name          = $iI
            RunCount      = $jJ
            LastExecution = $lL
            Type          = $mM
            Deleted       = -not $nN
        })
    }
}

$oO = New-Object System.Windows.Forms.Form
$oO.Text = "UserAssist Parser"
$oO.Size = New-Object System.Drawing.Size(1100, 600)
$oO.StartPosition = "CenterScreen"

$pP = New-Object System.Windows.Forms.DataGridView
$pP.Dock = "Fill"
$pP.ReadOnly = $true
$pP.AllowUserToAddRows = $false
$pP.AutoSizeColumnsMode = "Fill"
$pP.DataSource = $dD

$oO.Controls.Add($pP)
$oO.ShowDialog()