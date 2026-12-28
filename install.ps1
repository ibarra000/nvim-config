# Windows setup: irm https://raw.githubusercontent.com/ibarra000/nvim-config/main/install.ps1 | iex
# Safe to re-run: updates this config, and backs up any other existing Neovim config.
& {
  $repo = 'https://github.com/ibarra000/nvim-config'
  $conf = Join-Path $env:LOCALAPPDATA 'nvim'

  function Say($msg) { Write-Host "==> $msg" -ForegroundColor Blue }
  function Have($cmd) { [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }
  function Update-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
      [Environment]::GetEnvironmentVariable('Path', 'User')
  }

  if (-not (Have winget)) { throw 'winget is missing. Install "App Installer" from the Microsoft Store.' }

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
  Say "Done. Open a new terminal, run 'nvim', and leave it open until language servers and parsers finish installing."
}
