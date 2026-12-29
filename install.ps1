# Windows setup: irm https://raw.githubusercontent.com/ibarra000/nvim-config/main/install.ps1 | iex
# Safe to re-run: updates this config, and backs up any other existing Neovim config.
& {
  $repo = 'https://github.com/ibarra000/nvim-config'
  $conf = Join-Path $env:LOCALAPPDATA 'nvim'
  $fontDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'

  function Say($msg) { Write-Host "==> $msg" -ForegroundColor Blue }
  function Have($cmd) { [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }
  function Update-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
      [Environment]::GetEnvironmentVariable('Path', 'User')
  }

  # Returns the chosen font, or nothing to skip. $env:NERD_FONT = 'Hack' (or 'none') answers in advance.
  function Select-NerdFont {
    $pick = $env:NERD_FONT
    if (-not $pick -and (Get-ChildItem $fontDir, "$env:WINDIR\Fonts" -Filter '*NerdFont*' -ErrorAction SilentlyContinue)) { return }
    if ($pick -eq 'none') { return }
    try {
      $url = 'https://raw.githubusercontent.com/ryanoasis/nerd-fonts/master/bin/scripts/lib/fonts.json'
      # Only the ones made for terminals
      $fonts = @((Invoke-RestMethod $url -UseBasicParsing -ErrorAction Stop).fonts |
        Where-Object { $_.isMonospaced -and $_.folderName -ne 'NerdFontsSymbolsOnly' })
    } catch {
      $fonts = @([pscustomobject]@{ folderName = 'CascadiaMono'; patchedName = 'CaskaydiaMono'; unpatchedName = 'Cascadia Mono' })
    }

    $ask = -not $pick
    if ($ask) {
      Say 'Choose a Nerd Font (previews: https://www.nerdfonts.com/font-downloads)'
      for ($i = 0; $i -lt $fonts.Count; $i += 3) {
        $row = foreach ($n in $i..([Math]::Min($i + 2, $fonts.Count - 1))) { '{0,3}) {1,-22}' -f ($n + 1), $fonts[$n].patchedName }
        Write-Host (-join $row)
      }
    }
    while ($true) {
      if ($ask) { $pick = "$(Read-Host 'Number or name, s to skip [CaskaydiaMono]')".Trim() }
      if ($pick -eq 's') { return }
      if (-not $pick) { $pick = 'CaskaydiaMono' }
      $name = $pick -replace ' '
      for ($i = 0; $i -lt $fonts.Count; $i++) {
        $f = $fonts[$i]
        if ($name -in "$($i + 1)", $f.folderName, $f.patchedName, ($f.unpatchedName -replace ' ')) { return $f }
      }
      Write-Warning "No font called '$pick'"
      if (-not $ask) { return }
    }
  }

  # Installs for the current user only, so it needs no admin rights. Returns the font's name if it worked.
  function Install-NerdFont($font) {
    Say "Installing $($font.patchedName) Nerd Font"
    $ProgressPreference = 'SilentlyContinue' # the progress bar makes downloads much slower
    $tmp = Join-Path ([IO.Path]::GetTempPath()) "nerdfont-$PID"
    try {
      New-Item -ItemType Directory -Force $tmp, $fontDir -ErrorAction Stop | Out-Null
      $url = "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$($font.folderName).zip"
      Invoke-WebRequest $url -OutFile "$tmp\font.zip" -UseBasicParsing -ErrorAction Stop
      Expand-Archive "$tmp\font.zip" $tmp -Force -ErrorAction Stop
      $files = @(Get-ChildItem $tmp -Recurse | Where-Object { $_.Name -match 'NerdFont-(Regular|Bold|Italic|BoldItalic|Oblique|BoldOblique)\.(ttf|otf)$' })
      if (-not $files) { throw 'no font files in the download' }
      $gdi = Add-Type -Name Gdi -Namespace NerdFont -PassThru -MemberDefinition '[DllImport("gdi32.dll", CharSet = CharSet.Unicode)] public static extern int AddFontResource(string path);'
      foreach ($file in $files) {
        $dest = Join-Path $fontDir $file.Name
        Copy-Item $file.FullName $dest -Force -ErrorAction Stop
        Set-ItemProperty 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts' "$($file.BaseName) (TrueType)" $dest -ErrorAction Stop
        [void]$gdi::AddFontResource($dest)
      }
      return $font.patchedName
    } catch {
      Write-Warning "Could not install the font ($_). Get it from https://www.nerdfonts.com"
    } finally {
      Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
  }

  if (-not (Have winget)) { throw 'winget is missing. Install "App Installer" from the Microsoft Store.' }

  $font = Select-NerdFont

  # Tools you already have are left alone (python is a Store shortcut on a fresh Windows, so test it)
  $packages = [ordered]@{
    nvim = 'Neovim.Neovim'; git = 'Git.Git'; rg = 'BurntSushi.ripgrep.MSVC'; fd = 'sharkdp.fd'
    fzf = 'junegunn.fzf'; lazygit = 'JesseDuffield.lazygit'; node = 'OpenJS.NodeJS.LTS'
    python = 'Python.Python.3.13'; rustup = 'Rustlang.Rustup'
    gcc = 'BrechtSanders.WinLibs.POSIX.UCRT' # builds syntax parsers
  }
  foreach ($cmd in $packages.Keys) {
    $ready = Have $cmd
    if ($ready -and $cmd -eq 'python') { $ready = [bool](python --version 2>$null) }
    if ($ready) { continue }
    Say "Installing $($packages[$cmd])"
    winget install -e --id $packages[$cmd] --source winget --accept-package-agreements --accept-source-agreements
  }
  Update-Path

  $missing = @($packages.Keys) | Where-Object { -not (Have $_) }
  if ($missing) { throw "Not found on PATH: $($missing -join ', '). Open a new terminal and run this again." }

  nvim --headless --clean '+lua if vim.fn.has([[nvim-0.12]]) == 0 then vim.cmd([[cq]]) end' +qa
  if ($LASTEXITCODE -ne 0) { throw 'Neovim 0.12 or newer is needed. Run: winget upgrade Neovim.Neovim' }

  rustup component add rust-analyzer
  if ($LASTEXITCODE -ne 0) { throw 'Could not install rust-analyzer.' }

  $origin = if (Test-Path (Join-Path $conf '.git')) { git -C $conf remote get-url origin }
  if ($origin -match 'ibarra000/nvim-config') {
    Say 'Updating config'
    git -C $conf pull --ff-only
  } else {
    if (Test-Path $conf) {
      $backup = "$conf.bak.$(Get-Date -Format yyyyMMddHHmmss)"
      Say "Backing up existing config to $backup"
      Move-Item $conf $backup -ErrorAction Stop
    }
    Say 'Cloning config'
    git clone $repo $conf
    $fresh = $true
  }
  if ($LASTEXITCODE -ne 0) { throw 'Could not download the config.' }

  if ($fresh) {
    Say 'Downloading plugins'
    nvim --headless +qa
    # The first launch rewrites the lockfile with the latest versions: go back to the pinned ones
    git -C $conf checkout -q -- lazy-lock.json
  }

  Say 'Installing pinned plugin versions'
  nvim --headless '+Lazy! restore' +qa

  if ($font) { $fontName = Install-NerdFont $font }

  # Rust on Windows normally links with Microsoft's tools, which rustup does not install
  $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
  $msvc = if (Test-Path $vswhere) {
    & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
  }
  if (-not $msvc -and (rustup show active-toolchain) -match 'msvc') {
    Write-Warning 'Visual Studio C++ Build Tools not found, so Rust projects will not build. Install them with:'
    Write-Host '  winget install -e --id Microsoft.VisualStudio.2022.BuildTools --override "--wait --passive --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"'
  }

  Write-Host ''
  if ($fontName) { Say "Set your terminal font to '$fontName NF' (Windows Terminal: Ctrl+, > your profile > Appearance)." }
  Say "Done. Open a new terminal, run 'nvim', and leave it open until language servers and parsers finish installing."
}
