$Host.UI.RawUI.WindowTitle = 'DISCORD ID RECON & SNOWFLAKE ANALYZER v3.1'

$optionsL1 = @(
  '[1] TOKEN / ID',
  '[2] SELFBOT',
  '[3] EXIT SYSTEM'
)

$optionsL2 = @(
  '[1] GENERATE TOKEN PREFIX + DALSZY TOKEN',
  '[2] DECODE ACCOUNT CREATION DATE (SNOWFLAKE)',
  '[3] REVERSE DECODE (PREFIX -> USER ID)',
  '[4] ACCOUNT INFO (FULL TOKEN -> NAZWA/EMAIL)',
  '[5] SERVER CLONER (RANGI/KANALY/KATEGORIE)',
  '[6] POWROT DO MENU 1'
)

$optionsL3 = @(
  '[1] SELF-CHECK ACCOUNT (DANE KONTA)',
  '[2] LIST SERVERS (SERWERY KONTA)',
  '[3] SERVER INFO (INFO O SERWERZE)',
  '[4] .HELP (LISTA KOMEND)',
  '[5] POWROT DO MENU 1'
)

$menuLevel = 1
$selected = 0

function Ask-CopyToClipboard($textToCopy, $label = 'WYNIK') {
  Write-Host ''
  $ans = Read-C "  [CLIPBOARD] Skopiowac '$label' do schowka? (t/n)"
  if ($ans.Trim().ToLower() -in @('t', 'tak', 'y', 'yes')) {
    try {
      Set-Clipboard -Value $textToCopy
      Write-C '  [+] Skopiowano do schowka (Ctrl+V).' 'Cyan'
    } catch {
      Write-C '  [!] Nie udalo sie skopiowac do schowka.' 'Red'
    }
  }
}

function Run-BootAndInstall {
  Clear-Host
  Write-C '  [SYSTEM] Inicjalizacja srodowiska wykonawczego...' 'DarkGray'
  Start-Sleep -Milliseconds 350

  $steps = @(
    'Sprawdzanie architektury CPU i pamieci operacyjnej',
    'Pobieranie pakietu core_snowflake_parser.dll [v3.1.0]',
    'Konfiguracja bufora strumienia i kluczy sesji',
    'Montowanie modulu dekodowania ID',
    'Weryfikacja spojnosci plikow binarnych'
  )

  Write-Host ''
  Write-C '  === INSTALACJA PAKIETOW SYSTEMOWYCH ===' 'Cyan'
  Write-Host ''

  for ($s = 0; $s -lt $steps.Count; $s++) {
    Write-C ("  [{0}/{1}] {2}..." -f ($s + 1), $steps.Count, $steps[$s]) 'Gray'
    for ($p = 0; $p -le 20; $p++) {
      $pct = [Math]::Min(100, ($p * 5))
      $filled = '#' * $p
      $empty = '-' * (20 - $p)
      $bar = "        [{0}{1}] {2,3}%" -f $filled, $empty, $pct
      Write-Host ("`r" + $bar) -NoNewline -ForegroundColor Green
      Start-Sleep -Milliseconds 25
    }
    Write-Host ' [OK]' -ForegroundColor Cyan
  }

  Write-Host ''
  Write-C '  [+] Instalacja zakonczona pomyslnie. Uruchamianie interfejsu...' 'Yellow'
  Start-Sleep -Milliseconds 650

  Clear-Host
  $bannerLines = @(
    @{ Text = '  =================================================================================='; Color = 'DarkGreen' },
    @{ Text = '   ____  ____   ___  ____  _____  ____  _____   ____  _____ ____  ___  _   _ '; Color = 'Green' },
    @{ Text = '  |  _ \|  _ \ / _ \|  _ \| ____|/ ___||_   _| |  _ \| ____/ ___|/ _ \| \ | |'; Color = 'Green' },
    @{ Text = '  | | | | |_) | | | | |_) |  _| | |      | |   | |_) |  _|| |   | | | |  \| |'; Color = 'Green' },
    @{ Text = '  | |_| |  __/| |_| |  _ <| |___| |___   | |   |  _ <| |__| |___| |_| | |\  |'; Color = 'Green' },
    @{ Text = '  |____/|_|    \___/|_| \_\_____|\____|  |_|   |_| \_\_____\____|\___/|_| \_|'; Color = 'Green' },
    @{ Text = '  =================================================================================='; Color = 'DarkGreen' },
    @{ Text = '   [STATUS: ONLINE]  [MODULE: SNOWFLAKE/TOKEN]  [MODE: OSINT]'; Color = 'Cyan' }
  )

  foreach ($line in $bannerLines) {
    Write-C $line.Text $line.Color
    Start-Sleep -Milliseconds 90
  }
  Start-Sleep -Milliseconds 300

  # --- FLASH FACE: duza czaszka wysrodkowana, miga, znika po kliknieciu ---
  # Budujemy tylko lewa polowe, prawa powstaje z lustra -> idealna symetria.
  $left = @(
    '              .-============',
    "            .'",
    "          .'",
    '         /',
    '        /        /\',
    '       /        /  \',
    '      |        /    \',
    '      |        \    /',
    '       \        \  /',
    '        \        \/',
    '         \',
    '          \',
    '           \',
    '            \       /\/\/\/\',
    '             \       | | | |',
    '             \       | | | |',
    '              \     \/\/\/\/',
    '               \',
    '                \',
    '                 \',
    "                  '.",
    "                   '-.______"
  )

  $halfW = ($left | Measure-Object -Property Length -Maximum).Maximum
  $face = foreach ($line in $left) {
    $linePad = $line + (' ' * ($halfW - $line.Length))
    $mirror = ''
    for ($i = $linePad.Length - 1; $i -ge 0; $i--) {
      $c = $linePad[$i]
      if ($c -eq '/') { $mirror += '\' }
      elseif ($c -eq '\') { $mirror += '/' }
      else { $mirror += $c }
    }
    $linePad + $mirror
  }

  $winW = [Console]::WindowWidth
  if ($winW -le 0) { $winW = 80 }
  $faceW = ($face | Measure-Object -Property Length -Maximum).Maximum
  $padN = [Math]::Max(0, [int](($winW - $faceW) / 2))
  $indent = ' ' * $padN

  # miganie: czerwona -> znika -> czerwona ... az do nacisniecia klawisza
  Clear-Host
  $on = $true
  while ($true) {
    if ([Console]::KeyAvailable) { $null = [Console]::ReadKey($true); break }
    Clear-Host
    Write-Host ''
    if ($on) {
      foreach ($l in $face) { Write-Host ($indent + $l) -ForegroundColor Red }
    }
    $on = -not $on
    Start-Sleep -Milliseconds 320
  }
  Clear-Host
}

function Get-SystemStats {
  # Realne obciazenie CPU (_Total) - klasa wydajnosci jest niezalezna od jezyka systemu
  $cpuPct = 0
  try {
    $cpu = Get-CimInstance -ClassName Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'" -ErrorAction Stop
    if ($cpu -and $null -ne $cpu.PercentProcessorTime) {
      $cpuPct = [Math]::Round([double]$cpu.PercentProcessorTime, 0)
    }
  } catch {
    try {
      $cpuLoad = (Get-CimInstance -ClassName Win32_Processor -ErrorAction Stop | Measure-Object -Property LoadPercentage -Average).Average
      if ($null -ne $cpuLoad) { $cpuPct = [Math]::Round([double]$cpuLoad, 0) }
    } catch { $cpuPct = 0 }
  }

  $os = Get-CimInstance -ClassName Win32_OperatingSystem
  $totalRamGB = [Math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
  $freeRamGB = [Math]::Round($os.FreePhysicalMemory / 1MB, 1)
  $usedRamGB = [Math]::Round($totalRamGB - $freeRamGB, 1)
  $ramPct = if ($totalRamGB -gt 0) { [Math]::Round(($usedRamGB / $totalRamGB) * 100, 0) } else { 0 }

  return @{
    CpuPct = $cpuPct
    UsedRam = $usedRamGB
    TotalRam = $totalRamGB
    RamPct = $ramPct
  }
}

function Write-C {
  param([string]$Text, [string]$ForegroundColor = 'Gray', [switch]$NoNewline)
  if ($NoNewline) {
    Write-Host $Text -ForegroundColor $ForegroundColor -NoNewline
  } else {
    Write-Host $Text -ForegroundColor $ForegroundColor
  }
}

function Read-C {
  param([string]$Prompt)
  Write-Host "$Prompt`: " -ForegroundColor Gray -NoNewline
  return (Read-Host)
}

function Draw-Banner($stats) {
  Clear-Host
  Write-C '  ==================================================================================' 'DarkGreen'
  Write-C '   ____  ____   ___  ____  _____  ____  _____   ____  _____ ____  ___  _   _ ' 'Green'
  Write-C '  |  _ \|  _ \ / _ \|  _ \| ____|/ ___||_   _| |  _ \| ____/ ___|/ _ \| \ | |' 'Green'
  Write-C '  | | | | |_) | | | | |_) |  _| | |      | |   | |_) |  _|| |   | | | |  \| |' 'Green'
  Write-C '  | |_| |  __/| |_| |  _ <| |___| |___   | |   |  _ <| |__| |___| |_| | |\  |' 'Green'
  Write-C '  |____/|_|    \___/|_| \_\_____|\____|  |_|   |_| \_\_____\____|\___/|_| \_|' 'Green'
  Write-C '  ==================================================================================' 'DarkGreen'
  Write-C '   [STATUS: ONLINE]  [MODULE: SNOWFLAKE/TOKEN]  [MODE: OSINT]' 'Cyan'
  if ($null -ne $stats) {
    Write-C ("   [CPU: {0}%]  [RAM: {1}% ({2}/{3} GB)]" -f $stats.CpuPct, $stats.RamPct, $stats.UsedRam, $stats.TotalRam) 'Yellow'
  }
  Write-Host ''
}

function Draw-Screen($stats, $selectedIndex, $opts) {
  Clear-Host

  # naglowek (banner) na gorze
  Write-C '  ==================================================================================' 'DarkGreen'
  Write-C '   ____  ____   ___  ____  _____  ____  _____   ____  _____ ____  ___  _   _ ' 'Green'
  Write-C '  |  _ \|  _ \ / _ \|  _ \| ____|/ ___||_   _| |  _ \| ____/ ___|/ _ \| \ | |' 'Green'
  Write-C '  | | | | |_) | | | | |_) |  _| | |      | |   | |_) |  _|| |   | | | |  \| |' 'Green'
  Write-C '  | |_| |  __/| |_| |  _ <| |___| |___   | |   |  _ <| |__| |___| |_| | |\  |' 'Green'
  Write-C '  |____/|_|    \___/|_| \_\_____|\____|  |_|   |_| \_\_____\____|\___/|_| \_|' 'Green'
  Write-C '  ==================================================================================' 'DarkGreen'
  Write-C '   [STATUS: ONLINE]  [MODULE: SNOWFLAKE/TOKEN]  [MODE: OSINT]' 'Cyan'
  Write-Host ''

  Write-C '  Uzyj strzalek GORA / DOL aby wybrac modul i nacisnij ENTER:' 'Gray'
  Write-Host ''
  for ($i = 0; $i -lt $opts.Count; $i++) {
    if ($i -eq $selectedIndex) {
      Write-Host "   >> $($opts[$i]) <<" -ForegroundColor Black -BackgroundColor Green
    } else {
      Write-C "      $($opts[$i])" 'Green'
    }
  }

  # CPU/RAM zaraz pod opcjami (pod EXIT)
  if ($null -ne $stats) {
    Write-Host ''
    Write-C ("   [CPU: {0}%]  [RAM: {1}% ({2}/{3} GB)]" -f $stats.CpuPct, $stats.RamPct, $stats.UsedRam, $stats.TotalRam) 'Yellow'
  }
}

function Fake-Scan($msg) {
  Write-Host ''
  Write-Host "  [*] $msg" -NoNewline -ForegroundColor Yellow
  for ($i = 0; $i -lt 15; $i++) {
    Start-Sleep -Milliseconds 45
    Write-Host '.' -NoNewline -ForegroundColor Green
  }
  Write-Host ' [OK]' -ForegroundColor Cyan
  Start-Sleep -Milliseconds 150
}

function Get-AccountInfo($token) {
  return Invoke-DiscordApi -Method 'GET' -Endpoint '/users/@me' -Token $token
}

function Invoke-DiscordApi {
  param(
    [string]$Method,
    [string]$Endpoint,
    [string]$Token,
    $Body = $null
  )
  try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}
  $uri = "https://discord.com/api/v9$Endpoint"
  $headers = @{
    'Authorization' = $Token
    'User-Agent'    = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36'
  }

  $attempt = 0
  while ($true) {
    $attempt++
    try {
      $params = @{ Uri = $uri; Headers = $headers; Method = $Method; TimeoutSec = 30; UseBasicParsing = $true }
      if ($null -ne $Body) {
        # ConvertTo-Json sam escapuje znaki spoza ASCII (\uXXXX) - bajty UTF-8 sa bezpieczne
        $params['Body'] = [System.Text.Encoding]::UTF8.GetBytes(($Body | ConvertTo-Json -Depth 12 -Compress))
        $params['ContentType'] = 'application/json'
      }
      $resp = Invoke-WebRequest @params
      # PS 5.1 nie dostaje charset -> dekodujemy odpowiedz recznie jako UTF-8 (naprawa polskich znakow/emoji)
      $text = [System.Text.Encoding]::UTF8.GetString($resp.RawContentStream.ToArray())
      if ([string]::IsNullOrWhiteSpace($text)) { return }
      $data = $text | ConvertFrom-Json
      # nie uzywamy "return <tablica>" bo PS 5.1 zagniezdza ja jako 1 element
      if ($data -is [System.Array]) { $data } else { $data }
      return
    } catch {
      $resp = $_.Exception.Response
      $code = 0
      if ($resp) { try { $code = [int]$resp.StatusCode } catch { $code = 0 } }

      if ($code -eq 429 -and $attempt -lt 6) {
        $wait = 2.0
        try {
          $sr = New-Object System.IO.StreamReader($resp.GetResponseStream(), [System.Text.Encoding]::UTF8)
          $obj = $sr.ReadToEnd() | ConvertFrom-Json
          if ($obj.retry_after) { $wait = [double]$obj.retry_after }
        } catch {}
        Start-Sleep -Milliseconds ([int](($wait * 1000)) + 250)
        continue
      }
      throw
    }
  }
}

function Clone-DiscordServer {
  param(
    [string]$Token,
    [string]$SourceId,
    [string]$TargetId
  )

  $stats = @{ RolesCreated = 0; RolesSkipped = 0; CatsCreated = 0; ChansCreated = 0; RolesDeleted = 0; ChansDeleted = 0; Failed = 0 }

  Write-Host ''
  Write-C '  [1/7] Pobieranie danych serwera ZRODLOWEGO...' 'Gray'
  $srcGuild = Invoke-DiscordApi -Method 'GET' -Endpoint "/guilds/$SourceId" -Token $Token
  Write-C "        Zrodlo:  $($srcGuild.name)  ($SourceId)" 'DarkGray'

  Write-C '  [2/7] Pobieranie kanalow i rol zrodla...' 'Gray'
  $srcChannels = @(Invoke-DiscordApi -Method 'GET' -Endpoint "/guilds/$SourceId/channels" -Token $Token)
  $srcRoles    = @(Invoke-DiscordApi -Method 'GET' -Endpoint "/guilds/$SourceId/roles" -Token $Token)
  Write-C "        Znaleziono: $($srcChannels.Count) kanalow, $($srcRoles.Count) rol" 'DarkGray'

  Write-C '  [3/7] Pobieranie danych serwera DOCELOWEGO...' 'Gray'
  $tgtGuild = Invoke-DiscordApi -Method 'GET' -Endpoint "/guilds/$TargetId" -Token $Token
  $tgtRoles = @(Invoke-DiscordApi -Method 'GET' -Endpoint "/guilds/$TargetId/roles" -Token $Token)
  Write-C "        Cel:     $($tgtGuild.name)  ($TargetId)" 'DarkGray'

  # --- FAZA CZYSZCZENIA: usuwamy wszystkie istniejace kanaly i rangi na celu ---
  Write-C '  [4/7] CZYSZCZENIE serwera docelowego (usuwanie kanalow i rol)...' 'Gray'

  $tgtChannels = @(Invoke-DiscordApi -Method 'GET' -Endpoint "/guilds/$TargetId/channels" -Token $Token)
  foreach ($ch in $tgtChannels) {
    try {
      Invoke-DiscordApi -Method 'DELETE' -Endpoint "/channels/$($ch.id)" -Token $Token | Out-Null
      $stats.ChansDeleted++
      Write-C "        [-] usunieto kanal: $($ch.name)" 'DarkYellow'
    } catch {
      $stats.Failed++
      Write-C "        [!] nie usunieto kanalu: $($ch.name)" 'Yellow'
    }
    Start-Sleep -Milliseconds 300
  }

  foreach ($role in $tgtRoles) {
    # @everyone = id serwera (nie da sie usunac) oraz role botow/integracji
    if ($role.id -eq $TargetId -or $role.managed) { continue }
    try {
      Invoke-DiscordApi -Method 'DELETE' -Endpoint "/guilds/$TargetId/roles/$($role.id)" -Token $Token | Out-Null
      $stats.RolesDeleted++
      Write-C "        [-] usunieto range: $($role.name)" 'DarkYellow'
    } catch {
      $stats.Failed++
      Write-C "        [!] nie usunieto rangi: $($role.name)" 'Yellow'
    }
    Start-Sleep -Milliseconds 300
  }

  # wszystkie role na celu po czyszczeniu (zostaje praktycznie tylko @everyone)
  $tgtRoles = @(Invoke-DiscordApi -Method 'GET' -Endpoint "/guilds/$TargetId/roles" -Token $Token)
  $roleMap = @{}
  $tgtByName = @{}
  foreach ($r in $tgtRoles) { $tgtByName[$r.name] = $r.id }

  Write-C '  [5/7] Tworzenie RANG na serwerze docelowym...' 'Gray'
  foreach ($role in ($srcRoles | Sort-Object { [int]$_.position })) {
    # rola @everyone = id serwera
    if ($role.id -eq $SourceId) {
      $roleMap[$role.id] = $TargetId
      continue
    }
    # role zarzadzane przez integracje/boty - nie da sie sklonowac
    if ($role.managed) { continue }

    if ($tgtByName.ContainsKey($role.name)) {
      $roleMap[$role.id] = $tgtByName[$role.name]
      $stats.RolesSkipped++
      Write-C "        [=] istnieje: $($role.name)" 'DarkGray'
      continue
    }

    $body = @{
      name        = $role.name
      permissions = $role.permissions
      color       = [int]$role.color
      hoist       = [bool]$role.hoist
      mentionable = [bool]$role.mentionable
    }
    try {
      $newRole = Invoke-DiscordApi -Method 'POST' -Endpoint "/guilds/$TargetId/roles" -Token $Token -Body $body
      $roleMap[$role.id] = $newRole.id
      $stats.RolesCreated++
      Write-C "        [+] rola: $($role.name)" 'Green'
    } catch {
      $stats.Failed++
      Write-C "        [!] blad roli: $($role.name) ($($_.Exception.Message))" 'Yellow'
    }
    Start-Sleep -Milliseconds 350
  }

  # Uprawnienia @everyone
  $everyoneSrc = $srcRoles | Where-Object { $_.id -eq $SourceId } | Select-Object -First 1
  if ($everyoneSrc) {
    try {
      Invoke-DiscordApi -Method 'PATCH' -Endpoint "/guilds/$TargetId/roles/$TargetId" -Token $Token -Body @{ permissions = $everyoneSrc.permissions } | Out-Null
      Write-C '        [+] uprawnienia @everyone zaktualizowane' 'Green'
    } catch {
      Write-C '        [!] nie udalo sie ustawic @everyone' 'Yellow'
    }
  }

  $channelsSorted = @($srcChannels | Sort-Object { [int]$_.position })
  $channelMap = @{}

  Write-C '  [6/7] Tworzenie KATEGORII...' 'Gray'
  foreach ($ch in $channelsSorted) {
    if ([int]$ch.type -ne 4) { continue }
    $body = @{ name = $ch.name; type = 4; position = [int]$ch.position }
    try {
      $new = Invoke-DiscordApi -Method 'POST' -Endpoint "/guilds/$TargetId/channels" -Token $Token -Body $body
      $channelMap[$ch.id] = $new.id
      $stats.CatsCreated++
      Write-C "        [+] kategoria: $($ch.name)" 'Green'
    } catch {
      $stats.Failed++
      Write-C "        [!] blad kategorii: $($ch.name)" 'Yellow'
    }
    Start-Sleep -Milliseconds 350
  }

  Write-C '  [7/7] Tworzenie KANALOW...' 'Gray'
  $skipTypes = @(10, 11, 12)  # watki - pomin
  foreach ($ch in $channelsSorted) {
    $ctype = [int]$ch.type
    if ($ctype -eq 4 -or $skipTypes -contains $ctype) { continue }

    $body = @{ name = $ch.name; type = $ctype; position = [int]$ch.position }
    if ($ch.parent_id -and $channelMap.ContainsKey($ch.parent_id)) { $body['parent_id'] = $channelMap[$ch.parent_id] }
    if ($ch.topic) { $body['topic'] = $ch.topic }
    if ($ch.nsfw) { $body['nsfw'] = $true }
    if ($ch.bitrate) { $body['bitrate'] = [int]$ch.bitrate }
    if ($ch.user_limit) { $body['user_limit'] = [int]$ch.user_limit }
    if ($ch.rate_limit_per_user) { $body['rate_limit_per_user'] = [int]$ch.rate_limit_per_user }

    # przepisz permission_overwrites przeliczajac id rol na nowe
    if ($ch.permission_overwrites -and $ch.permission_overwrites.Count -gt 0) {
      $ow = @()
      foreach ($o in $ch.permission_overwrites) {
        if ([int]$o.type -eq 0 -and $roleMap.ContainsKey($o.id)) {
          $ow += @{ id = $roleMap[$o.id]; type = 0; allow = "$($o.allow)"; deny = "$($o.deny)" }
        }
        # type 1 = czlonek - pomijamy (inne serwery)
      }
      if ($ow.Count -gt 0) { $body['permission_overwrites'] = $ow }
    }

    try {
      Invoke-DiscordApi -Method 'POST' -Endpoint "/guilds/$TargetId/channels" -Token $Token -Body $body | Out-Null
      $stats.ChansCreated++
      Write-C "        [+] kanal: $($ch.name)" 'Green'
    } catch {
      $stats.Failed++
      Write-C "        [!] blad kanalu: $($ch.name) ($($_.Exception.Message))" 'Yellow'
    }
    Start-Sleep -Milliseconds 350
  }

  Write-Host ''
  Write-C '  +--------------------------------------------------------------------------+' 'DarkGreen'
  Write-C "  | USUNIETO na celu:     kanaly: $($stats.ChansDeleted), rangi: $($stats.RolesDeleted)" 'DarkYellow'
  Write-C "  | RANGI utworzone:      $($stats.RolesCreated)  (pominieto istniejace: $($stats.RolesSkipped))" 'Green'
  Write-C "  | KATEGORII utworzono:  $($stats.CatsCreated)" 'Green'
  Write-C "  | KANALOW utworzono:    $($stats.ChansCreated)" 'Green'
  Write-C "  | BLEDY:                $($stats.Failed)" 'Yellow'
  Write-C '  +--------------------------------------------------------------------------+' 'DarkGreen'
  Write-C '  [!] Uwaga: kolejnosci rol (position) i uprawnien czlonkow nie kopiuje sie 1:1.' 'DarkGray'
}

# --- SELFBOT: funkcje TYLKO DO ODCZYTU (bez wysylania i bez usuwania) ---
function Show-SelfCheck($token) {
  $me = Get-AccountInfo $token
  $idNum = [uint64]$me.id
  $timestampMs = ($idNum -shr 22) + 1420070400000
  $created = [DateTimeOffset]::FromUnixTimeMilliseconds($timestampMs).ToLocalTime()
  $ageDays = [Math]::Floor(((Get-Date) - $created.DateTime).TotalDays)

  $guilds = Invoke-DiscordApi -Method 'GET' -Endpoint '/users/@me/guilds' -Token $token
  $guildCount = if ($null -ne $guilds) { @($guilds).Count } else { 0 }

  $tag = if ($me.discriminator -and $me.discriminator -ne '0') { "$($me.username)#$($me.discriminator)" } else { $me.username }
  $premium = switch ([int]$me.premium_type) {
    1 { 'Nitro Classic' }
    2 { 'Nitro' }
    3 { 'Nitro Basic' }
    default { 'Brak' }
  }

  Write-Host ''
  Write-C '  +--------------------------------------------------------------------------+' 'DarkGreen'
  Write-C "  | NAZWA:           $tag" 'Green'
  Write-C "  | USER ID:         $($me.id)" 'Green'
  Write-C "  | DATA UTWORZENIA: $($created.ToString('yyyy-MM-dd HH:mm:ss')) ($ageDays dni)" 'Yellow'
  Write-C "  | EMAIL:           $(if ($me.email) { $me.email } else { 'brak (niedostepny)' })" 'Cyan'
  Write-C "  | WERYFIKACJA:     $(if ($me.verified) { 'TAK' } else { 'NIE' })" 'Yellow'
  Write-C "  | 2FA (MFA):       $(if ($me.mfa_enabled) { 'WLACZONE' } else { 'WYLACZONE' })" 'Yellow'
  Write-C "  | NITRO:           $premium" 'Magenta'
  Write-C "  | SERWERY:         $guildCount" 'Green'
  Write-C '  +--------------------------------------------------------------------------+' 'DarkGreen'
}

function Show-UserGuilds($token) {
  $guilds = Invoke-DiscordApi -Method 'GET' -Endpoint '/users/@me/guilds' -Token $token
  if ($null -eq $guilds -or @($guilds).Count -eq 0) {
    Write-C '  [i] Brak serwerow lub brak dostepu.' 'Yellow'
    return
  }
  Write-Host ''
  Write-C '  +--------------------------------------------------------------------------+' 'DarkGreen'
  foreach ($g in @($guilds)) {
    Write-C ("  | {0,-45} {1}" -f $g.name, $g.id) 'Green'
  }
  Write-C '  +--------------------------------------------------------------------------+' 'DarkGreen'
  Write-C "  [i] Razem serwerow: $(@($guilds).Count)" 'Cyan'
}

function Show-GuildInfo($token, $guildId) {
  $g = Invoke-DiscordApi -Method 'GET' -Endpoint "/guilds/$guildId" -Token $token
  if ($null -eq $g) { throw 'Brak dostepu do tego serwera (bledne ID lub brak uprawnien).' }
  $chans = Invoke-DiscordApi -Method 'GET' -Endpoint "/guilds/$guildId/channels" -Token $token
  $roles = Invoke-DiscordApi -Method 'GET' -Endpoint "/guilds/$guildId/roles" -Token $token
  $chanCount = if ($null -ne $chans) { @($chans).Count } else { 0 }
  $roleCount = if ($null -ne $roles) { @($roles).Count } else { 0 }

  Write-Host ''
  Write-C '  +--------------------------------------------------------------------------+' 'DarkGreen'
  Write-C "  | NAZWA SERWERA: $($g.name)" 'Green'
  Write-C "  | ID:            $($g.id)" 'Green'
  Write-C "  | WLASCICIEL ID: $($g.owner_id)" 'Cyan'
  Write-C "  | KANALY:        $chanCount" 'Yellow'
  Write-C "  | RANGI:         $roleCount" 'Yellow'
  Write-C "  | POZIOM NITRO:  $(if ($g.premium_tier) { $g.premium_tier } else { 0 })" 'Magenta'
  Write-C '  +--------------------------------------------------------------------------+' 'DarkGreen'
}

Run-BootAndInstall

while ($true) {
  $opts = if ($menuLevel -eq 1) { $optionsL1 } elseif ($menuLevel -eq 2) { $optionsL2 } else { $optionsL3 }
  $stats = Get-SystemStats
  Draw-Screen $stats $selected $opts

  $chosen = $false
  $lastRefresh = Get-Date

  while (-not $chosen) {
    if ([Console]::KeyAvailable) {
      $keyInfo = [Console]::ReadKey($true)
      switch ($keyInfo.Key) {
        'UpArrow' {
          $selected = ($selected - 1 + $opts.Count) % $opts.Count
          Draw-Screen $stats $selected $opts
        }
        'DownArrow' {
          $selected = ($selected + 1) % $opts.Count
          Draw-Screen $stats $selected $opts
        }
        'Enter' {
          $chosen = $true
        }
      }
    } else {
      if (((Get-Date) - $lastRefresh).TotalSeconds -ge 2) {
        $stats = Get-SystemStats
        $lastRefresh = Get-Date
        Draw-Screen $stats $selected $opts
      }
      Start-Sleep -Milliseconds 80
    }
  }

  # --- MENU 1 (glowne) ---
  if ($menuLevel -eq 1) {
    if ($selected -eq 2) { Clear-Host; exit }   # [3] EXIT SYSTEM
    if ($selected -eq 1) {                      # [2] SELFBOT -> MENU 3
      $menuLevel = 3
      $selected = 0
      continue
    }
    $menuLevel = 2                              # [1] TOKEN / ID -> MENU 2
    $selected = 0
    continue
  }

  # --- MENU 3 (selfbot - TYLKO ODCZYT) ---
  if ($menuLevel -eq 3) {
    if ($selected -eq 4) {                      # [5] POWROT DO MENU 1
      $menuLevel = 1
      $selected = 0
      continue
    }

    $stats = Get-SystemStats
    Draw-Banner $stats

    if ($selected -eq 0) {
      $tok = (Read-C '  [INPUT] Wklej CALY token').Trim()
      if ([string]::IsNullOrWhiteSpace($tok)) {
        Write-C '  [ERROR] Nie podano tokena!' 'Red'
      } else {
        Fake-Scan 'Pobieranie danych konta (tylko odczyt)'
        try { Show-SelfCheck $tok }
        catch {
          Write-C '  [ERROR] Zly/wygasly token lub brak sieci.' 'Red'
          Write-C "  [DETAIL] $($_.Exception.Message)" 'DarkGray'
        }
      }
    }
    elseif ($selected -eq 1) {
      $tok = (Read-C '  [INPUT] Wklej CALY token').Trim()
      if ([string]::IsNullOrWhiteSpace($tok)) {
        Write-C '  [ERROR] Nie podano tokena!' 'Red'
      } else {
        Fake-Scan 'Pobieranie listy serwerow (tylko odczyt)'
        try { Show-UserGuilds $tok }
        catch {
          Write-C '  [ERROR] Zly/wygasly token lub brak sieci.' 'Red'
          Write-C "  [DETAIL] $($_.Exception.Message)" 'DarkGray'
        }
      }
    }
    elseif ($selected -eq 2) {
      $tok = (Read-C '  [INPUT] Wklej CALY token').Trim()
      $gid = (Read-C '  [INPUT] ID serwera').Trim()
      if ([string]::IsNullOrWhiteSpace($tok) -or $gid -notmatch '^\d{15,21}$') {
        Write-C '  [ERROR] Brak tokena lub bledne ID serwera.' 'Red'
      } else {
        Fake-Scan 'Pobieranie info o serwerze (tylko odczyt)'
        try { Show-GuildInfo -token $tok -guildId $gid }
        catch {
          Write-C '  [ERROR] Brak dostepu (zly token / bledne ID / brak uprawnien).' 'Red'
          Write-C "  [DETAIL] $($_.Exception.Message)" 'DarkGray'
        }
      }
    }

    Write-Host ''
    Write-C '  Nacisnij dowolny klawisz, aby wrocic do menu...' 'DarkGray'
    $null = [Console]::ReadKey($true)
    continue
  }

  # --- MENU 2 (token/id) ---
  if ($selected -eq 5) {                        # [6] POWROT DO MENU 1
    $menuLevel = 1
    $selected = 0
    continue
  }

  $stats = Get-SystemStats
  Draw-Banner $stats

  if ($selected -eq 0) {
    $uid = Read-C '  [INPUT] Podaj User ID celu (same cyfry)'
    if ($uid -notmatch '^\d{15,21}$') {
      Write-C '  [ERROR] Nieprawidlowe ID! ID Discorda ma zazwyczaj 17-20 cyfr.' 'Red'
    } else {
      Fake-Scan 'Przetwarzanie ID i skladanie ciagu'
      $prefix = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($uid)).TrimEnd('=')
      $chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-'.ToCharArray()
      $p2 = -join (1..6 | ForEach-Object { $chars | Get-Random })
      $p3 = -join (1..27 | ForEach-Object { $chars | Get-Random })
      $dalszyToken = "$p2.$p3"
      $calosc = "$prefix.$dalszyToken"
      Write-Host ''
      Write-C '  +--------------------------------------------------------------------------+' 'DarkGreen'
      Write-C "  | POCZATEK TOKENA: $prefix" 'Green'
      Write-C "  | DALSZY TOKEN:    $dalszyToken" 'Cyan'
      Write-C "  | CALOSC:          $calosc" 'Yellow'
      Write-C '  +--------------------------------------------------------------------------+' 'DarkGreen'

      Write-Host ''
      Write-C '  Co chcesz skopiowac: [1] POCZATEK TOKENA, [2] CALOSC, [n] nic?' 'Gray'
      $pick = (Read-C '  [CLIPBOARD] Wybor (1/2/n)').Trim().ToLower()
      if ($pick -eq '1') {
        Set-Clipboard -Value $prefix
        Write-C '  [+] Skopiowano POCZATEK TOKENA do schowka.' 'Cyan'
      } elseif ($pick -eq '2') {
        Set-Clipboard -Value $calosc
        Write-C '  [+] Skopiowano CALOSC do schowka.' 'Cyan'
      }
    }
  }
  elseif ($selected -eq 1) {
    $uid = Read-C '  [INPUT] Podaj User ID do analizy daty utworzenia'
    if ($uid -notmatch '^\d{15,21}$') {
      Write-C '  [ERROR] Nieprawidlowe ID!' 'Red'
    } else {
      Fake-Scan 'Odczytywanie znacznika czasu konta'
      $idNum = [uint64]$uid
      $timestampMs = ($idNum -shr 22) + 1420070400000
      $date = [DateTimeOffset]::FromUnixTimeMilliseconds($timestampMs).ToLocalTime()
      $ageDays = [Math]::Floor(((Get-Date) - $date.DateTime).TotalDays)
      $formattedDate = $date.ToString('yyyy-MM-dd HH:mm:ss')
      Write-Host ''
      Write-C '  +--------------------------------------------------------------------------+' 'DarkGreen'
      Write-C "  | USER ID:         $uid" 'Green'
      Write-C "  | DATA UTWORZENIA: $formattedDate (czas lokalny)" 'Cyan'
      Write-C "  | WIEK KONTA:      $ageDays dni" 'Yellow'
      Write-C '  +--------------------------------------------------------------------------+' 'DarkGreen'
      Ask-CopyToClipboard $formattedDate 'DATA UTWORZENIA'
    }
  }
  elseif ($selected -eq 2) {
    $tok = Read-C '  [INPUT] Wklej poczatek tokena (przed pierwsza kropka)'
    $part = ($tok -split '\.')[0].Trim()
    $mod = $part.Length % 4
    if ($mod -gt 0) { $part += '=' * (4 - $mod) }
    try {
      Fake-Scan 'Odczytywanie User ID z poczatku tokena'
      $decoded = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($part))
      Write-Host ''
      Write-C '  +--------------------------------------------------------------------------+' 'DarkGreen'
      Write-C "  | ODKODOWANE USER ID: $decoded" 'Cyan'
      Write-C '  +--------------------------------------------------------------------------+' 'DarkGreen'
      Ask-CopyToClipboard $decoded 'ODKODOWANE USER ID'
    } catch {
      Write-C '  [ERROR] Nie udalo sie odczytac tego ciagu.' 'Red'
    }
  }
  elseif ($selected -eq 3) {
    $tok = (Read-C '  [INPUT] Wklej CALY token konta').Trim()
    if ([string]::IsNullOrWhiteSpace($tok)) {
      Write-C '  [ERROR] Nie podano tokena!' 'Red'
    } else {
      Fake-Scan 'Laczenie z API Discorda i pobieranie danych konta'
      try {
        $me = Get-AccountInfo $tok

        $idNum = [uint64]$me.id
        $timestampMs = ($idNum -shr 22) + 1420070400000
        $created = [DateTimeOffset]::FromUnixTimeMilliseconds($timestampMs).ToLocalTime()
        $ageDays = [Math]::Floor(((Get-Date) - $created.DateTime).TotalDays)

        $tag = if ($me.discriminator -and $me.discriminator -ne '0') { "$($me.username)#$($me.discriminator)" } else { $me.username }
        $dispName = if ($me.global_name) { $me.global_name } else { '-' }
        $email = if ($me.email) { $me.email } else { 'brak (nie zweryfikowany / niedostepny)' }
        $phone = if ($me.phone) { $me.phone } else { 'brak' }
        $premium = switch ([int]$me.premium_type) {
          1 { 'Nitro Classic' }
          2 { 'Nitro' }
          3 { 'Nitro Basic' }
          default { 'Brak' }
        }
        $avatarUrl = if ($me.avatar) { "https://cdn.discordapp.com/avatars/$($me.id)/$($me.avatar).png?size=256" } else { 'https://cdn.discordapp.com/embed/avatars/0.png' }

        Write-Host ''
        Write-C '  +--------------------------------------------------------------------------+' 'DarkGreen'
        Write-C "  | NAZWA UZYTKOWNIKA: $tag" 'Green'
        Write-C "  | WYSWIETLANA NAZWA: $dispName" 'Cyan'
        Write-C "  | EMAIL:             $email" 'Cyan'
        Write-C "  | TELEFON:           $phone" 'Cyan'
        Write-C "  | USER ID:           $($me.id)" 'Green'
        Write-C "  | DATA UTWORZENIA:   $($created.ToString('yyyy-MM-dd HH:mm:ss')) ($ageDays dni)" 'Yellow'
        Write-C "  | WERYFIKACJA:       $(if ($me.verified) { 'TAK' } else { 'NIE' })" 'Yellow'
        Write-C "  | 2FA (MFA):         $(if ($me.mfa_enabled) { 'WLACZONE' } else { 'WYLACZONE' })" 'Yellow'
        Write-C "  | NITRO:             $premium" 'Magenta'
        Write-C "  | JEZYK:             $($me.locale)" 'Gray'
        Write-C "  | AVATAR:            $avatarUrl" 'Gray'
        Write-C '  +--------------------------------------------------------------------------+' 'DarkGreen'

        $dump = "NAZWA: $tag`nWYSWIETLANA: $dispName`nEMAIL: $email`nID: $($me.id)"
        Ask-CopyToClipboard $dump 'DANE KONTA'
      } catch {
        Write-C '  [ERROR] Nie udalo sie pobrac danych (zly/wygasly token, brak sieci lub blokada).' 'Red'
        Write-C "  [DETAIL] $($_.Exception.Message)" 'DarkGray'
      }
    }
  }
  elseif ($selected -eq 4) {
    Write-C '  [SERVER CLONER] Ten token musi byc na OBU serwerach i miec uprawnienia' 'DarkGray'
    Write-C '  (na serwerze docelowym: "Zarzadzaj rolami" + "Zarzadzaj kanalami").' 'DarkGray'
    Write-Host ''
    $tok = (Read-C '  [INPUT] Wklej CALY token (konto z dostepem do obu serwerow)').Trim()
    $srcId = (Read-C '  [INPUT] ID serwera ZRODLOWEGO (co kopiujemy)').Trim()
    $tgtId = (Read-C '  [INPUT] ID serwera DOCELOWEGO (gdzie wklejamy)').Trim()

    if ([string]::IsNullOrWhiteSpace($tok) -or $srcId -notmatch '^\d{15,21}$' -or $tgtId -notmatch '^\d{15,21}$') {
      Write-C '  [ERROR] Brak tokena lub bledne ID serwera (ID to same cyfry).' 'Red'
    } elseif ($srcId -eq $tgtId) {
      Write-C '  [ERROR] ID zrodla i celu sa takie same!' 'Red'
    } else {
      Write-Host ''
      Write-C '  [!] UWAGA: Cloner USUNIE wszystkie istniejace kanaly i rangi na serwerze' 'Red'
      Write-C '      DOCELOWYM, a nastepnie utworzy wszystko od nowa ze zrodla.' 'Red'
      Write-C '  [!] Rangi botow (@everyone/integracje) i tak zostana na celu.' 'Yellow'
      $go = (Read-C '  Kontynuowac? (t/n)').Trim().ToLower()
      if ($go -in @('t', 'tak', 'y', 'yes')) {
        Fake-Scan 'Autoryzacja tokena i ladowanie modulu clonera'
        try {
          $cloneResult = Clone-DiscordServer -Token $tok -SourceId $srcId -TargetId $tgtId
        } catch {
          Write-C '  [ERROR] Cloner przerwany: bledny token / brak dostepu / brak uprawnien.' 'Red'
          Write-C "  [DETAIL] $($_.Exception.Message)" 'DarkGray'
        }
      } else {
        Write-C '  [i] Anulowano.' 'DarkGray'
      }
    }
  }

  Write-Host ''
  Write-C '  Nacisnij dowolny klawisz, aby wrocic do menu...' 'DarkGray'
  $null = [Console]::ReadKey($true)
}