# PowerShell Setup

PowerShell profile, scripts, and Oh My Posh theme configuration for Windows and macOS.

## Directory Structure

```text
powershell/
├── install/
│   ├── install-1-bootstrap.ps1  # Phase 1: Windows prereq installer (winget)
│   ├── install-1-bootstrap.sh   # Phase 1: macOS prereq installer (Homebrew)
│   ├── install-2-profile.ps1    # Phase 2: configure PowerShell profile (cross-platform)
│   ├── install-3-apps.ps1       # Phase 3: app installs via winget (Windows only)
│   └── install-4-system.ps1     # Phase 4: WSL, shared modules, optional Defender config (Admin)
├── profile/
│   ├── global.ps1       # Shared profile: OMP prompt, aliases, PATH
│   └── local_*.ps1      # Per-machine overrides (optional)
├── scripts/
│   ├── demo-omp-prompt-legend.ps1  # Prompt glyph legend helper
│   ├── jit.ps1                     # Azure VM Just-In-Time access
│   └── show-omp-themes.ps1         # Oh My Posh theme previewer
└── themes/
    ├── mytheme-v1.omp.json
    ├── mytheme-v2.omp.json
    └── mytheme-v3.omp.json  # Current active theme
```

## Windows Setup (Two-Phase Install)

### Phase 1: Bootstrap a Fresh PC

On a new Windows machine with no tools installed, open PowerShell **as Administrator**,
then either download and inspect first:

```powershell
irm https://raw.githubusercontent.com/woitaszek/dotmatthew/main/powershell/install/install-1-bootstrap.ps1 -OutFile install-1-bootstrap.ps1
cat install-1-bootstrap.ps1   # review the script
.\install-1-bootstrap.ps1    # run it
```

Or run directly (if you trust the source):

```powershell
iex (irm https://raw.githubusercontent.com/woitaszek/dotmatthew/main/powershell/install/install-1-bootstrap.ps1)
```

This installs:

- Git
- Windows Terminal
- Oh My Posh
- CascadiaCode Nerd Font

Then clones this repo to `~/.matthew`.

### Phase 2: Configure Windows PowerShell Profile

After the repo is cloned, run:

```powershell
& "$HOME\.matthew\powershell\install\install-2-profile.ps1"
```

This writes a shim to `$PROFILE` that dot-sources `profile/global.ps1`. The shim
includes a guard so that if OneDrive syncs the profile to a machine where the repo
isn't cloned yet, you get a friendly message instead of errors.

Restart PowerShell or reload:

```powershell
. $PROFILE
```

### Phase 3: Install Apps (Windows Only)

Install common development tools and productivity apps via winget (no admin required):

```powershell
& "$HOME\.matthew\powershell\install\install-3-apps.ps1"
```

This installs:

- **Development**: GitHub CLI, VS Code Insiders, Python 3, PowerShell Preview, Docker Desktop, Azure Developer CLI
- **Security**: 1Password, 1Password CLI
- **Productivity**: PowerToys, Pandoc

The Work section (VS 2022 Enterprise) is commented out by default. Uncomment if needed.

### Phase 4: System Config (Admin)

Open PowerShell **as Administrator**, then run:

```powershell
& "$HOME\.matthew\powershell\install\install-4-system.ps1"
```

This configures:

- Windows Subsystem for Linux (WSL)
- CompletionPredictor and Azure PowerShell (`Az`), installed for all users
- Optional Defender exclusions for dev folders (commented out by default; consider a Dev Drive instead)

The script does not register repositories or change their trust settings. Module
installation uses the existing PowerShellGet repository configuration. On managed
computers, keep the company-provided sources rather than adding PSGallery to work
around an installation error.

### Updating Azure PowerShell (Admin)

The shared modules require administrator rights to update. Open a fresh
**PowerShell 7 as Administrator**, then inspect the configured repositories:

```powershell
Get-PSRepository | Select-Object Name, SourceLocation, InstallationPolicy
```

Choose the approved repository by its **Name**, not its URL. For example, if
`azure-powershell` is listed:

```powershell
$repository = 'azure-powershell' # Replace with the approved registered name
Find-Module -Name Az -Repository $repository |
    Select-Object Name, Version
```

Review the available version before installing, especially for major-version
changes. To install it for all users:

```powershell
Install-Module -Name Az -Repository $repository -Scope AllUsers -Force
```

Using `Install-Module` with an explicit repository also handles existing installs
whose saved repository metadata still points to an old source. If `Update-Module`
reports that a repository URL cannot be found, this avoids following that stale
metadata without changing repository configuration.

Older versions remain installed. After installation, restart any PowerShell
sessions using Az and verify from a fresh, non-administrator PowerShell:

```powershell
Get-Module -ListAvailable Az |
    Sort-Object Version -Descending |
    Select-Object Name, Version
```

### Configure Windows Terminal Font

Set your terminal font to **CascadiaCode Nerd Font** (required for prompt glyphs):

- **Windows Terminal**: Settings → Profiles → Appearance → Font face
- **VS Code**: Settings → Terminal › Integrated: Font Family → `'CascadiaCode Nerd Font'`

## macOS Setup (Two-Phase Install)

### Phase 1: Bootstrap a Fresh Mac

Download and inspect first:

```bash
curl -fsSL https://raw.githubusercontent.com/woitaszek/dotmatthew/main/powershell/install/install-1-bootstrap.sh -o install-1-bootstrap.sh
cat install-1-bootstrap.sh        # review the script
bash install-1-bootstrap.sh       # run it
```

Or run directly (if you trust the source):

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/woitaszek/dotmatthew/main/powershell/install/install-1-bootstrap.sh)
```

This installs:

- Xcode Command Line Tools (includes Git)
- Homebrew (if not present)
- Oh My Posh
- PowerShell
- MesloLGS Nerd Font

Then clones this repo to `~/.matthew`.

### Phase 2: Configure macOS PowerShell Profile

Run the same cross-platform install script:

```powershell
& (Join-Path $HOME ".matthew" "powershell" "install" "install-2-profile.ps1")
```

### Configure macOS Terminal Font

Set your terminal font to **MesloLGS Nerd Font** (required for prompt glyphs):

- **Terminal.app**: Preferences → Profiles → Font
- **iTerm2**: Preferences → Profiles → Text → Font
- **VS Code**: Settings → Terminal › Integrated: Font Family → `'MesloLGS Nerd Font'`

## Per-Machine Customization

Create a file named `profile/local_MACHINENAME.ps1` (lowercase) for machine-specific
overrides. It will be dot-sourced automatically by `global.ps1` if present. For example,
`profile/local_vectorvictor.ps1` for a machine named VectorVictor.
