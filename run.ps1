[CmdletBinding()]
param
(
    [Parameter(HelpMessage = 'Latest recommended Spotify version for Windows 10+.')]
    [string]$latest_full = "1.3.13",

    [Parameter(HelpMessage = 'Latest supported Spotify version for Windows 7-8.1')]
    [string]$last_win7_full = "1.2.5.1006.g22820f93",

    [Parameter(HelpMessage = 'Latest supported Spotify version for x86')]
    [string]$last_x86_full = "1.2.53.440.g7b2f582a",


    [Parameter(HelpMessage = 'Force a specific download method. Default is automatic selection.')]
    [Alias('dm')]
    [ValidateSet('curl', 'webclient')]
    [string]$download_method,

    [Parameter(HelpMessage = "Change recommended Spotify version. Example: 1.2.88 or 1.2.88.485.g1012a6e0.")]
    [Alias("v")]
    [string]$version,

    [Parameter(HelpMessage = 'Custom path to Spotify installation directory. Default is %APPDATA%\Spotify.')]
    [string]$SpotifyPath,

    [Parameter(HelpMessage = 'Custom local path to patches.json')]
    [Alias('cp')]
    [string]$CustomPatchesPath,

    [Parameter(HelpMessage = 'Skip pause before exit')]
    [switch]$no_pause,

    [Parameter(HelpMessage = 'Skip Microsoft Defender exclusions')]
    [switch]$defender_exclusions_off,

    [Parameter(HelpMessage = "Use github.io mirror instead of raw.githubusercontent.")]
    [Alias("m")]
    [switch]$mirror,

    [Parameter(HelpMessage = "Developer mode activation.")]
    [Alias("dev")]
    [switch]$devtools,

    [Parameter(HelpMessage = 'Disable podcasts/episodes/audiobooks from homepage.')]
    [switch]$podcasts_off,

    [Parameter(HelpMessage = 'Disable Ad-like sections from homepage')]
    [switch]$adsections_off,

    [Parameter(HelpMessage = 'Disable canvas from homepage')]
    [switch]$canvashome_off,

    [Parameter(HelpMessage = 'Do not disable podcasts/episodes/audiobooks from homepage.')]
    [switch]$podcasts_on,

    [Parameter(HelpMessage = 'Block Spotify automatic updates.')]
    [switch]$block_update_on,

    [Parameter(HelpMessage = 'Do not block Spotify automatic updates.')]
    [switch]$block_update_off,

    [Parameter(HelpMessage = 'Change limit for clearing audio cache.')]
    [Alias('cl')]
    [int]$cache_limit,

    [Parameter(HelpMessage = 'Automatic uninstallation of Spotify MS if it was found.')]
    [switch]$confirm_uninstall_ms_spoti,

    [Parameter(HelpMessage = 'Overwrite outdated or unsupported version of Spotify with the recommended version.')]
    [Alias('sp-over')]
    [switch]$confirm_spoti_recomended_over,

    [Parameter(HelpMessage = 'Uninstall outdated or unsupported version of Spotify and install the recommended version.')]
    [Alias('sp-uninstall')]
    [switch]$confirm_spoti_recomended_uninstall,

    [Parameter(HelpMessage = 'Installation without ad blocking for premium accounts.')]
    [switch]$premium,

    [Parameter(HelpMessage = 'Disable Spotify autostart on Windows boot.')]
    [switch]$DisableStartup,

    [Parameter(HelpMessage = 'Automatic launch of Spotify after installation is complete.')]
    [switch]$start_spoti,

    [Parameter(HelpMessage = 'Experimental features operated by Spotify.')]
    [switch]$exp_spotify,

    [Parameter(HelpMessage = 'Enable top search bar.')]
    [switch]$topsearchbar,

    [Parameter(HelpMessage = 'Enable new fullscreen mode (Experimental)')]
    [switch]$newFullscreenMode,

    [Parameter(HelpMessage = 'disable subfeed filter chips on home.')]
    [switch]$homesub_off,

    [Parameter(HelpMessage = 'Do not hide the icon of collaborations in playlists.')]
    [switch]$hide_col_icon_off,

    [Parameter(HelpMessage = 'Disable new right sidebar.')]
    [switch]$rightsidebar_off,

    [Parameter(HelpMessage = 'it`s killing the heart icon, you`re able to save and choose the destination for any song, playlist, or podcast')]
    [switch]$plus,

    [Parameter(HelpMessage = 'Enable funny progress bar.')]
    [switch]$funnyprogressBar,

    [Parameter(HelpMessage = 'New theme activated (new right and left sidebar, some cover change)')]
    [switch]$new_theme,

    [Parameter(HelpMessage = 'Enable right sidebar coloring to match cover color)')]
    [switch]$rightsidebarcolor,

    [Parameter(HelpMessage = 'Disable native lyrics')]
    [switch]$lyrics_block,

    [Parameter(HelpMessage = 'Do not create desktop shortcut.')]
    [switch]$no_shortcut,

    [Parameter(HelpMessage = 'Disable sending new versions')]
    [switch]$sendversion_off,

    [Parameter(HelpMessage = 'Static color for lyrics.')]
    [ArgumentCompleter({ param($cmd, $param, $wordToComplete)
            [array] $validValues = @('blue', 'blueberry', 'discord', 'drot', 'default', 'forest', 'fresh', 'github', 'lavender', 'orange', 'postlight', 'pumpkin', 'purple', 'radium', 'relish', 'red', 'sandbar', 'spotify', 'spotify#2', 'strawberry', 'turquoise', 'yellow', 'zing', 'pinkle', 'krux', 'royal', 'oceano')
            $validValues -like "*$wordToComplete*"
        })]
    [string]$lyrics_stat,

    [Parameter(HelpMessage = 'Accumulation of track listening history with Goofy.')]
    [string]$urlform_goofy = $null,

    [Parameter(HelpMessage = 'Accumulation of track listening history with Goofy.')]
    [string]$idbox_goofy = $null,

    [Parameter(HelpMessage = 'Error log ru string.')]
    [switch]$err_ru,

    [Parameter(HelpMessage = 'Select the desired language to use for installation. Default is the detected system language.')]
    [Alias('l')]
    [string]$language,

    # Deprecated parameters
    [Parameter(HelpMessage = 'Deprecated, old lyrics are enabled by default')]
    [switch]$old_lyrics
)

# Ignore errors from `Stop-Process`
$PSDefaultParameterValues['Stop-Process:ErrorAction'] = [System.Management.Automation.ActionPreference]::SilentlyContinue

function Format-LanguageCode {

    # Normalizes and confirms support of the selected language.
    [CmdletBinding()]
    [OutputType([string])]
    param
    (
        [string]$LanguageCode
    )

    $supportLanguages = @(
        'be', 'bn', 'cs', 'de', 'el', 'en', 'es', 'fa', 'fi', 'fil', 'fr', 'hi', 'hr', 'hu',
        'id', 'it', 'ja', 'ka', 'ko', 'lv', 'pl', 'pt', 'ro', 'ru', 'sk', 'sr', 'sr-Latn',
        'sv', 'ta', 'tr', 'uk', 'vi', 'zh', 'zh-TW'
    )

    # Trim the language code down to two letter code.
    switch -Regex ($LanguageCode) {
        '^be' {
            $returnCode = 'be'
            break
        }
        '^bn' {
            $returnCode = 'bn'
            break
        }
        '^cs' {
            $returnCode = 'cs'
            break
        }
        '^de' {
            $returnCode = 'de'
            break
        }
        '^el' {
            $returnCode = 'el'
            break
        }
        '^en' {
            $returnCode = 'en'
            break
        }
        '^es' {
            $returnCode = 'es'
            break
        }
        '^fa' {
            $returnCode = 'fa'
            break
        }
        '^fi$' {
            $returnCode = 'fi'
            break
        }
        '^fil' {
            $returnCode = 'fil'
            break
        }
        '^fr' {
            $returnCode = 'fr'
            break
        }
        '^hi' {
            $returnCode = 'hi'
            break
        }
        '^hr' {
            $returnCode = 'hr'
            break
        }
        '^hu' {
            $returnCode = 'hu'
            break
        }
        '^id' {
            $returnCode = 'id'
            break
        }
        '^it' {
            $returnCode = 'it'
            break
        }
        '^ja' {
            $returnCode = 'ja'
            break
        }
        '^ka' {
            $returnCode = 'ka'
            break
        }
        '^ko' {
            $returnCode = 'ko'
            break
        }
        '^lv' {
            $returnCode = 'lv'
            break
        }
        '^pl' {
            $returnCode = 'pl'
            break
        }
        '^pt' {
            $returnCode = 'pt'
            break
        }
        '^ro' {
            $returnCode = 'ro'
            break
        }
        '^(ru|py)' {
            $returnCode = 'ru'
            break
        }
        '^sk' {
            $returnCode = 'sk'
            break
        }
        '^(sr|sr-Cyrl)$' {
            $returnCode = 'sr'
            break
        }
        '^sr-Latn' {
            $returnCode = 'sr-Latn'
            break
        }
        '^sv' {
            $returnCode = 'sv'
            break
        }
        '^ta' {
            $returnCode = 'ta'
            break
        }
        '^tr' {
            $returnCode = 'tr'
            break
        }
        '^uk' {
            $returnCode = 'uk'
            break
        }
        '^vi' {
            $returnCode = 'vi'
            break
        }
        '^(zh|zh-CN)$' {
            $returnCode = 'zh'
            break
        }
        '^zh-TW' {
            $returnCode = 'zh-TW'
            break
        }
        Default {
            $returnCode = $PSUICulture
            $long_code = $true
            break
        }
    }

    # Checking the long language code
    if ($long_code -and $returnCode -NotIn $supportLanguages) {
        if ($returnCode -match '-') {
            $intermediateCode = $returnCode.Substring(0, $returnCode.LastIndexOf('-'))

            if ($intermediateCode -in $supportLanguages) {
                $returnCode = $intermediateCode
            }
            else {
                $returnCode = $returnCode -split "-" | Select-Object -First 1
            }
        }
    }

    if ($returnCode -NotIn $supportLanguages) {

        $returnCode = 'en'
    }
    return $returnCode
}

$spotifyRoamingDirectory = Join-Path $env:APPDATA 'Spotify'
$spotifyDirectory = $spotifyRoamingDirectory
$spotifyDirectory2 = Join-Path $env:LOCALAPPDATA 'Spotify'

# Использовать кастомный путь если указан параметр -SpotifyPath
if ($SpotifyPath) {
    $spotifyDirectory = $SpotifyPath
}
$spotifyExecutable = Join-Path $spotifyDirectory 'Spotify.exe'
$spotifyUninstaller = Join-Path $spotifyDirectory 'uninstall.exe'
$spotifyDll = Join-Path $spotifyDirectory 'Spotify.dll'
$chrome_elf = Join-Path $spotifyDirectory 'chrome_elf.dll'
$exe_bak = Join-Path $spotifyDirectory 'Spotify.bak'
$dll_bak = Join-Path $spotifyDirectory 'Spotify.dll.bak'
$chrome_elf_bak = Join-Path $spotifyDirectory 'chrome_elf.dll.bak'
$spotifyUninstall = Join-Path ([System.IO.Path]::GetTempPath()) 'SpotifyUninstall.exe'
$start_menu = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Spotify.lnk'
$xpui_spa_patch = Join-Path (Join-Path $spotifyDirectory 'Apps') 'xpui.spa'

$upgrade_client = $false
$downgrading = $false
$uninstallSpotify = $false
$uninstallStoreSpotify = $false
$installedVersion = $null
$ru = $false
$podcast_off = $false
$css = $null
$calltype = $null
$tempDirectory = $null
$script:curlSupportsFailWithBody = $null

# Check version Powershell
$psv = $PSVersionTable.PSVersion.major
if ($psv -ge 7) {
    Import-Module Appx -UseWindowsPowerShell -WarningAction:SilentlyContinue
}

# add Tls12
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12;

function Start-ConsoleStage {
    param([string]$Message, [string]$Version)

    $animate = $Host.Name -eq 'ConsoleHost' -and ![Console]::IsOutputRedirected
    if ($animate -and !('SpotX.ConsoleStage' -as [type])) {
        try {
            Add-Type -ErrorAction Stop -TypeDefinition @'
using System;
using System.IO;
using System.Runtime.InteropServices;
using System.Threading;

namespace SpotX
{
    public sealed class ConsoleStage : IDisposable
    {
        [StructLayout(LayoutKind.Sequential)]
        private struct Coord
        {
            public short X;
            public short Y;

            public Coord(int x, int y)
            {
                X = (short)x;
                Y = (short)y;
            }
        }

        [DllImport("kernel32.dll")]
        private static extern IntPtr GetStdHandle(int handle);

        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
        private static extern bool ReadConsoleOutputCharacterW(
            IntPtr output, [Out] char[] text, int length, Coord position, out int read);

        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
        private static extern bool WriteConsoleOutputCharacterW(
            IntPtr output, string text, int length, Coord position, out int written);

        private const int DotCount = 3;
        private readonly object sync = new object();
        private readonly IntPtr output = GetStdHandle(-11);
        private readonly int width;
        private readonly Coord anchor;
        private readonly Coord dots;
        private readonly string labelSuffix;
        private readonly Timer timer;
        private string frame = new string(' ', DotCount);
        private int visibleDots;
        private bool paused;
        private bool stopped;

        public ConsoleStage(int column, int row, int bufferWidth)
        {
            width = bufferWidth;
            dots = new Coord(column, row);
            anchor = new Coord(Math.Max(0, column - 16), row);
            labelSuffix = Read(anchor, dots.X - anchor.X);
            if (!String.IsNullOrWhiteSpace(labelSuffix) && Read(dots, DotCount) == frame)
            {
                timer = new Timer(Tick, null, Timeout.Infinite, Timeout.Infinite);
                timer.Change(350, 350);
            }
        }

        private string Read(Coord position, int length)
        {
            var text = new char[length];
            int read;
            return ReadConsoleOutputCharacterW(output, text, length, position, out read) && read == length
                ? new string(text)
                : null;
        }

        private bool Draw(string nextFrame)
        {
            // Leave concurrent console output alone if the status row has moved or been overwritten
            try
            {
                if (Console.BufferWidth != width || Read(anchor, dots.X - anchor.X) != labelSuffix ||
                    Read(dots, DotCount) != frame)
                    return false;
            }
            catch (IOException)
            {
                return false;
            }

            int written;
            if (!WriteConsoleOutputCharacterW(output, nextFrame, DotCount, dots, out written) || written != DotCount)
                return false;

            frame = nextFrame;
            return true;
        }

        private void Tick(object state)
        {
            lock (sync)
            {
                if (stopped || paused)
                    return;

                visibleDots = (visibleDots + 1) % (DotCount + 1);
                if (!Draw(new string('.', visibleDots).PadRight(DotCount)))
                    Dispose();
            }
        }

        public void Pause()
        {
            lock (sync)
            {
                if (stopped || paused || timer == null)
                    return;

                paused = true;
                timer.Change(Timeout.Infinite, Timeout.Infinite);
                if (frame[0] == '.' && !Draw(new string(' ', DotCount)))
                    Dispose();
                visibleDots = 0;
            }
        }

        public void Resume()
        {
            lock (sync)
            {
                if (stopped || !paused || timer == null)
                    return;

                paused = false;
                timer.Change(350, 350);
            }
        }

        public void Dispose()
        {
            lock (sync)
            {
                if (stopped)
                    return;

                stopped = true;
                if (timer != null)
                {
                    timer.Dispose();
                    if (frame[0] == '.')
                        Draw(new string(' ', DotCount));
                }
            }
        }
    }
}
'@
        }
        catch {
            $animate = $false
        }
    }

    if ($Version) {
        Write-Host "$Message " -NoNewline
        Write-Host $Version -ForegroundColor Green -NoNewline:$animate
    }
    else {
        Write-Host $Message -NoNewline:$animate
    }

    if ($animate) {
        $rawUI = $Host.UI.RawUI
        try { $column = $rawUI.CursorPosition.X }
        catch { return }
        finally { Write-Host }

        try {
            $row = $rawUI.CursorPosition.Y - 1
            $width = $rawUI.BufferSize.Width
            if ($column -gt 0 -and ($column + 3) -le $width -and $row -ge 0) {
                return [SpotX.ConsoleStage]::new($column, $row, $width)
            }
        }
        catch { return }
    }
}

function Stop-ConsoleStage {
    if ($stageStatus) { $stageStatus.Dispose() }
}

function Stop-Script {
    param(
        [string]$Message = ($lang).StopScript
    )

    Stop-ConsoleStage
    Write-Host $Message

    if (-not $no_pause) {
        switch ($Host.Name) {
            "Windows PowerShell ISE Host" {
                pause
                break
            }
            default {
                Write-Host ($lang).PressAnyKey
                [void][System.Console]::ReadKey($true)
                break
            }
        }
    }
    Exit
}

function Stop-BrokenSpotifyFiles {
    param(
        [string]$Details
    )

    if ($Details) { Write-Warning $Details }
    Write-Host ($lang).Error -ForegroundColor Red
    Write-Host ($lang).FileLocBroken
    Stop-Script
}

function Get-Link {
    param (
        [Alias("e")]
        [string]$endlink,
        [string]$Owner = "SpotX-Official",
        [string]$Repository = "SpotX"
    )

    $pagesOwner = $Owner.ToLowerInvariant()
    switch ($mirror) {
        $true { return "https://$pagesOwner.github.io/$Repository" + $endlink }
        default { return "https://raw.githubusercontent.com/$Owner/$Repository/main" + $endlink }
    }
}

function CallLang($clg) {

    $ProgressPreference = 'SilentlyContinue'

    try {
        $response = (iwr -Uri (Get-Link -e "/scripts/installer-lang/$clg.ps1") -UseBasicParsing).Content
        if ($mirror) { $response = [System.Text.Encoding]::UTF8.GetString($response) }
        Invoke-Expression $response
    }
    catch {
        Write-Host "Error loading $clg language"
        if (-not $no_pause) { Pause }
        Exit
    }
}

# Set language code for script.
$langCode = Format-LanguageCode -LanguageCode $Language

$lang = CallLang -clg $langCode

Write-Host ($lang).Welcome
Write-Host

if ($old_lyrics) {
    Write-Warning @"
-old_lyrics is deprecated
    Old lyrics are enabled by default
    Remove this parameter from your command line
"@
    Write-Host
}

# Check version Windows
$os = Get-CimInstance -ClassName "Win32_OperatingSystem" -ErrorAction SilentlyContinue
if ($os) {
    $osCaption = $os.Caption
}
else {
    $osCaption = (Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion" -Name ProductName).ProductName
}
$pattern = "\bWindows (7|8(\.1)?|10|11|12)\b"
$reg = [regex]::Matches($osCaption, $pattern)
$win_os = $reg.Value

$win12 = $win_os -match "\windows 12\b"
$win11 = $win_os -match "\windows 11\b"
$win10 = $win_os -match "\windows 10\b"
$win8_1 = $win_os -match "\windows 8.1\b"
$win8 = $win_os -match "\windows 8\b"
$win7 = $win_os -match "\windows 7\b"

function Get-SystemArchitecture {
    $archNames = @($env:PROCESSOR_ARCHITEW6432, $env:PROCESSOR_ARCHITECTURE) | Where-Object { $_ }

    foreach ($archName in $archNames) {
        switch ($archName.ToUpperInvariant()) {
            'ARM64' { return 'arm64' }
            'AMD64' { return 'x64' }
            'X86' { return 'x86' }
        }
    }

    return 'x64'
}

function Get-SpotifyVersionNumber {
    param(
        [Parameter(Mandatory = $true)]
        [string]$SpotifyVersion
    )

    return [Version]($SpotifyVersion -replace '\.g[0-9a-f]+$', '')
}

function Get-SpotifyInstallerArchitecture {
    param(
        [Parameter(Mandatory = $true)]
        [string]$SystemArchitecture,
        [Parameter(Mandatory = $true)]
        [version]$SpotifyVersion,
        [Parameter(Mandatory = $true)]
        [version]$LastX86SupportedVersion
    )

    switch ($SystemArchitecture) {
        'arm64' { return 'arm64' }
        'x64' {
            if ($SpotifyVersion -le $LastX86SupportedVersion) {
                return 'x86'
            }

            return 'x64'
        }
        'x86' {
            if ($SpotifyVersion -le $LastX86SupportedVersion) {
                return 'x86'
            }

            throw "Version $SpotifyVersion is not supported on x86 systems"
        }
        default { return 'x64' }
    }
}

function Test-SpotifyVersionRequiresResolution {
    param(
        [Parameter(Mandatory = $true)]
        [string]$SpotifyVersion
    )

    return $SpotifyVersion -match '^\d+\.\d+\.\d+(?:\.\d+)?$'
}

function Get-SpotifyVersionsManifest {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Url
    )

    $previousProgressPreference = $ProgressPreference
    try {
        $ProgressPreference = 'SilentlyContinue'
        return Invoke-RestMethod -Uri $Url -UseBasicParsing -TimeoutSec 15
    }
    catch {
        throw "Failed to load Spotify versions manifest`nURL: $Url`n$($_.Exception.Message)"
    }
    finally {
        $ProgressPreference = $previousProgressPreference
    }
}

function Resolve-SpotifyInstallerVersionFromManifest {
    param(
        [Parameter(Mandatory = $true)]
        [object]$VersionsManifest,
        [Parameter(Mandatory = $true)]
        [string]$SpotifyVersion,
        [Parameter(Mandatory = $true)]
        [string]$Architecture
    )

    $versions = @($VersionsManifest.PSObject.Properties)

    if ($SpotifyVersion -match '^\d+\.\d+\.\d+$') {
        $versionPrefix = "$SpotifyVersion."
        $selectedVersion = $versions |
        Where-Object { $_.Name.StartsWith($versionPrefix, [System.StringComparison]::Ordinal) } |
        Sort-Object { [version]$_.Name } -Descending |
        Select-Object -First 1
    }
    else {
        $selectedVersion = $versions | Where-Object { $_.Name -eq $SpotifyVersion } | Select-Object -First 1
    }

    if (!$selectedVersion) {
        throw "Spotify version $SpotifyVersion was not found in versions manifest"
    }

    $entry = $selectedVersion.Value
    $fullVersion = [string]$entry.fullversion
    if ($fullVersion -notmatch '^\d+\.\d+\.\d+\.\d+\.g[0-9a-f]+$') {
        throw "Spotify version $($selectedVersion.Name) has invalid fullversion in versions manifest"
    }

    $windowsAssets = $entry.win
    $architectureAsset = if ($windowsAssets) {
        $windowsAssets.PSObject.Properties[$Architecture]
    }
    else {
        $null
    }

    if (!$architectureAsset) {
        throw "Spotify version $($selectedVersion.Name) does not have Windows $Architecture asset in versions manifest"
    }

    $assetUrl = [string]$architectureAsset.Value.url
    if (!$assetUrl) {
        throw "Spotify version $($selectedVersion.Name) does not have Windows $Architecture URL in versions manifest"
    }

    $expectedAssetName = "spotify_installer-$fullVersion-$Architecture.exe"
    try {
        $assetFileName = [System.IO.Path]::GetFileName(([Uri]$assetUrl).AbsolutePath)
    }
    catch {
        $assetFileName = ''
    }

    if ($assetFileName -ne $expectedAssetName) {
        throw "Spotify version $($selectedVersion.Name) has unexpected Windows $Architecture asset in versions manifest"
    }

    return $fullVersion
}

$spotifyDownloadBaseUrl = "https://loadspot.amd64fox1.workers.dev/download"
$spotifyTemporaryDownloadBaseUrl = "https://loadspot.amd64fox1.workers.dev/temporary-download"
$spotifyTemporaryDownloadVersion = "1.2.86.502.g8cd7fb22"
$spotifyVersionsManifestUrl = Get-Link -e "/table/versions.json" -Owner "LoaderSpot" -Repository "table"
$systemArchitecture = Get-SystemArchitecture

$match_v = "^(?<version>\d+\.\d+\.\d+(?:\.\d+(?:\.g[0-9a-f]+)?)?)(?:-\d+)?$"
$versionIsSupported = $false
if ($version) {
    if ($version -match $match_v) {
        $onlineFull = $Matches.version
        $versionIsSupported = $true
    }
    else {
        Write-Warning "Invalid $($version) format. Example: 1.2.88 or 1.2.88.485.g1012a6e0 (legacy -4064 suffix is optional)"
        Write-Host
    }
}

$old_os = $win7 -or $win8 -or $win8_1

$last_win7 = Get-SpotifyVersionNumber -SpotifyVersion $last_win7_full

$last_x86 = Get-SpotifyVersionNumber -SpotifyVersion $last_x86_full

if (-not $versionIsSupported) {
    if ($old_os) {
        $onlineFull = $last_win7_full
    }
    elseif ($systemArchitecture -eq 'x86') {
        $onlineFull = $last_x86_full
    }
    else {
        # latest tested version for Win 10-12
        $onlineFull = $latest_full
    }
}
else {
    $requestedOnlineVersion = Get-SpotifyVersionNumber -SpotifyVersion $onlineFull

    if ($old_os) {
        if ($requestedOnlineVersion -gt $last_win7) {

            Write-Warning ("Version {0} is only supported on Windows 10 and above" -f $requestedOnlineVersion)
            Write-Warning ("The recommended version has been automatically changed to {0}, the latest supported version for Windows 7-8.1" -f $last_win7)
            Write-Host
            $onlineFull = $last_win7_full
            $requestedOnlineVersion = $last_win7
        }
    }

    if ($systemArchitecture -eq 'x86' -and $requestedOnlineVersion -gt $last_x86) {
        Write-Warning ("Version {0} is not supported on 32-bit (x86) Windows systems" -f $requestedOnlineVersion)
        Write-Warning ("The recommended version has been automatically changed to {0}, the latest supported version for x86 systems" -f $last_x86)
        Write-Host
        $onlineFull = $last_x86_full
        $requestedOnlineVersion = $last_x86
    }
}

$onlineDownloadVersion = $onlineFull

if (Test-SpotifyVersionRequiresResolution -SpotifyVersion $onlineFull) {
    try {
        $onlineInstallerArchitecture = Get-SpotifyInstallerArchitecture `
            -SystemArchitecture $systemArchitecture `
            -SpotifyVersion (Get-SpotifyVersionNumber -SpotifyVersion $onlineFull) `
            -LastX86SupportedVersion $last_x86

        $spotifyVersionsManifest = Get-SpotifyVersionsManifest -Url $spotifyVersionsManifestUrl

        $onlineFull = Resolve-SpotifyInstallerVersionFromManifest `
            -VersionsManifest $spotifyVersionsManifest `
            -SpotifyVersion $onlineFull `
            -Architecture $onlineInstallerArchitecture
    }
    catch {
        Write-Warning $_.Exception.Message
        Stop-Script
    }
}

$online = (Get-SpotifyVersionNumber -SpotifyVersion $onlineFull).ToString()


function Get {
    param (
        [Parameter(Mandatory = $true)]
        [string]$Url,
        [int]$MaxRetries = 3,
        [int]$RetrySeconds = 3,
        [string]$OutputPath
    )

    $params = @{
        Uri        = $Url
        TimeoutSec = 15
    }

    if ($OutputPath) {
        $params['OutFile'] = $OutputPath
    }

    for ($i = 0; $i -lt $MaxRetries; $i++) {
        try {
            $response = Invoke-RestMethod @params
            return $response
        }
        catch {
            Write-Warning "Attempt $($i+1) of $MaxRetries failed: $_"
            if ($i -lt $MaxRetries - 1) {
                Start-Sleep -Seconds $RetrySeconds
            }
        }
    }

    Write-Host
    Write-Host "ERROR: " -ForegroundColor Red -NoNewline; Write-Host "Failed to retrieve data from $Url" -ForegroundColor White
    Write-Host
    return $null
}

function Get-PatchesJson {
    param (
        [string]$LocalPath
    )

    if ($LocalPath) {
        try {
            $resolvedPath = Resolve-Path -LiteralPath $LocalPath -ErrorAction Stop | Select-Object -ExpandProperty Path

            if (-not (Test-Path -LiteralPath $resolvedPath -PathType Leaf)) {
                throw "File not found: $resolvedPath"
            }

            Write-Host ("Using a local file for patches: {0}" -f $resolvedPath)
            Write-Host

            $jsonContent = [System.IO.File]::ReadAllText($resolvedPath, [System.Text.Encoding]::UTF8)
            return $jsonContent | ConvertFrom-Json -ErrorAction Stop
        }
        catch {
            Write-Host
            Write-Host "Failed to load local patches.json" -ForegroundColor Red
            Write-Host $_.Exception.Message -ForegroundColor Red
            Write-Host
            return $null
        }
    }

    return Get -Url (Get-Link -e "/patches/patches.json") -RetrySeconds 5
}


function incorrectValue {
    Write-Host "$($lang.Incorrect.TrimEnd()) " -ForegroundColor Red -NoNewline
    Write-Host "$($lang.Incorrect2.TrimEnd()) " -NoNewline

    $consoleHost = $Host.Name -eq 'ConsoleHost'
    $redirected = $consoleHost -and [Console]::IsOutputRedirected
    $position = $null
    if ($consoleHost -and !$redirected) {
        try { $position = $Host.UI.RawUI.CursorPosition }
        catch { }
    }

    Write-Host '3' -NoNewline:($null -ne $position)
    foreach ($seconds in 2, 1) {
        Start-Sleep -Seconds 1
        if ($null -ne $position) {
            try {
                $Host.UI.RawUI.CursorPosition = $position
                Write-Host $seconds -NoNewline
            }
            catch { $position = $null }
        }
    }
    Start-Sleep -Seconds 1
    if (!$redirected) { Clear-Host }
}

function Unlock-Folder {
    $blockFileUpdate = Join-Path $env:LOCALAPPDATA 'Spotify\Update'

    if (Test-Path $blockFileUpdate -PathType Container) {
        $folderUpdateAccess = Get-Acl $blockFileUpdate
        $hasDenyAccessRule = $false

        foreach ($accessRule in $folderUpdateAccess.Access) {
            if ($accessRule.AccessControlType -eq 'Deny') {
                $hasDenyAccessRule = $true
                $folderUpdateAccess.RemoveAccessRule($accessRule)
            }
        }

        if ($hasDenyAccessRule) {
            Set-Acl $blockFileUpdate $folderUpdateAccess
        }
    }
}

function Invoke-SpotifyUninstall {
    param(
        [Parameter(Mandatory = $true)]
        [string]$InstalledVersion
    )

    $installedVersionObject = [version]$InstalledVersion

    if ($installedVersionObject -ge [version]'1.2.84.476') {
        if (-not (Test-Path -LiteralPath $spotifyUninstaller)) {
            Write-Host "ERROR: " -ForegroundColor Red -NoNewline
            Write-Host ("Spotify uninstall.exe was not found for version {0}. Aborting reinstall" -f $InstalledVersion) -ForegroundColor White
            Stop-Script
        }

        try {
            $launcher = Start-Process -FilePath $spotifyUninstaller `
                -ArgumentList '/silent' `
                -PassThru `
                -WindowStyle Hidden `
                -ErrorAction Stop

            $launcher.WaitForExit()

            $pollIntervalMs = 200
            $pollMaxMs = 10000
            $elapsedMs = 0

            while ($elapsedMs -lt $pollMaxMs) {
                $uninstallProcess = Get-Process -Name SpotifyUninstall -ErrorAction SilentlyContinue | Select-Object -First 1
                if ($uninstallProcess) {
                    Wait-Process -Name SpotifyUninstall -ErrorAction SilentlyContinue
                    break
                }

                if (-not (Test-Path -LiteralPath $spotifyExecutable) -or -not (Test-Path -LiteralPath $spotifyDirectory)) {
                    break
                }

                Start-Sleep -Milliseconds $pollIntervalMs
                $elapsedMs += $pollIntervalMs
            }
        }
        catch {
            Write-Host "ERROR: " -ForegroundColor Red -NoNewline
            Write-Host ("Failed to launch Spotify uninstaller for version {0}. {1}" -f $InstalledVersion, $_.Exception.Message) -ForegroundColor White
            Stop-Script
        }
    }
    else {
        cmd /c $spotifyExecutable /UNINSTALL /SILENT
        Wait-Process -Name SpotifyUninstall
    }

    Start-Sleep -Milliseconds 200

    if (Test-Path -LiteralPath $spotifyDirectory) { Remove-Item -Recurse -Force -LiteralPath $spotifyDirectory -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath $spotifyDirectory2) { Remove-Item -Recurse -Force -LiteralPath $spotifyDirectory2 -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath $spotifyUninstall) { Remove-Item -Recurse -Force -LiteralPath $spotifyUninstall -ErrorAction SilentlyContinue }

    $spotifyRemoved = (-not (Test-Path -LiteralPath $spotifyExecutable)) -or (-not (Test-Path -LiteralPath $spotifyDirectory))
    if (-not $spotifyRemoved) {
        Write-Host "ERROR: " -ForegroundColor Red -NoNewline
        Write-Host ("Spotify uninstall failed for version {0}. Spotify is still installed" -f $InstalledVersion) -ForegroundColor White
        Stop-Script
    }
}

function Mod-F {
    param(
        [string] $template,
        [object[]] $arguments
    )

    $result = $template
    for ($i = 0; $i -lt $arguments.Length; $i++) {
        $placeholder = "{${i}}"
        $value = $arguments[$i]
        $result = $result -replace [regex]::Escape($placeholder), $value
    }

    return $result
}

function Test-CurlAvailability {
    try {
        if (curl.exe -V) {
            return $true
        }
    }
    catch { }

    return $false
}

function Resolve-SpotifyDownloadMethod {
    param(
        [string]$ForcedMethod
    )

    if ($ForcedMethod) {
        switch ($ForcedMethod) {
            'curl' {
                if (Test-CurlAvailability) {
                    return 'curl'
                }

                throw "Forced download method 'curl' is not available on this system"
            }
            'webclient' {
                return 'webclient'
            }
        }
    }

    if (Test-CurlAvailability) {
        return 'curl'
    }

    return 'webclient'
}

function Format-DownloadSizeMb {
    param(
        [long]$Bytes
    )

    return ('{0:N2} MB' -f ($Bytes / 1MB))
}

function Convert-CommandOutputToString {
    param(
        [object[]]$Output
    )

    if ($null -eq $Output) {
        return ''
    }

    $lines = foreach ($item in @($Output)) {
        if ($null -eq $item) {
            continue
        }

        if ($item -is [System.Management.Automation.ErrorRecord]) {
            $item.Exception.Message.TrimEnd()
            continue
        }

        $item.ToString().TrimEnd()
    }

    return (@($lines) -join [Environment]::NewLine).Trim()
}

function Get-CurlHttpStatus {
    param(
        [string]$Output
    )

    $match = [regex]::Match([string]$Output, 'HTTP_STATUS:(\d{3})')
    if ($match.Success) {
        return $match.Groups[1].Value
    }

    return ''
}

function Get-CurlDiagnosticDetails {
    param(
        [string]$Output
    )

    if ([string]::IsNullOrWhiteSpace($Output)) {
        return ''
    }

    $cleanLines = foreach ($line in ($Output -split '\r?\n')) {
        $currentLine = [string]$line

        if ([string]::IsNullOrWhiteSpace($currentLine)) {
            continue
        }

        if ($currentLine -match '^\s*HTTP_STATUS:\d{3}\s*$') {
            continue
        }

        if ($currentLine -match '^\s*[#O=\-]+\s*$') {
            continue
        }

        $curlMessageIndex = $currentLine.IndexOf('curl:')
        if ($curlMessageIndex -gt 0) {
            $currentLine = $currentLine.Substring($curlMessageIndex)
        }

        $currentLine = $currentLine.Trim()

        if ($currentLine) {
            $currentLine
        }
    }

    return (@($cleanLines) -join [Environment]::NewLine).Trim()
}

function Format-CurlFailureMessage {
    param(
        [string]$Url,
        [string]$Stage,
        [int]$ExitCode,
        [string]$HttpStatus,
        [string]$Details,
        [string]$ResponseText
    )

    $lines = @(
        "curl $Stage failed",
        "URL: $Url"
    )

    if ($ExitCode -ne 0) {
        $lines += "Exit code: $ExitCode"
    }

    if ($HttpStatus) {
        $lines += "HTTP status: $HttpStatus"
    }

    if ($Details) {
        $lines += "Details: $Details"
    }

    if ($ResponseText) {
        $lines += "Server response: $ResponseText"
    }

    return ($lines -join [Environment]::NewLine)
}

function New-DownloadFailureException {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Message,
        [string]$DownloadMethod,
        [string]$FailureKind,
        [string]$HttpStatus,
        [int]$ExitCode = 0,
        [System.Exception]$InnerException
    )

    if ($InnerException) {
        $exception = New-Object System.Exception($Message, $InnerException)
    }
    else {
        $exception = New-Object System.Exception($Message)
    }

    if ($DownloadMethod) {
        $exception.Data['DownloadMethod'] = $DownloadMethod
    }
    if ($FailureKind) {
        $exception.Data['FailureKind'] = $FailureKind
    }
    if ($HttpStatus) {
        $exception.Data['HttpStatus'] = $HttpStatus
    }
    if ($ExitCode -ne 0) {
        $exception.Data['ExitCode'] = $ExitCode
    }

    return $exception
}

function Write-DownloadFailureDetails {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Method,
        [System.Exception]$Exception,
        [string]$Title
    )

    if ($Title) {
        Write-Host $Title -ForegroundColor Red
    }

    Write-Host "Download method: $Method" -ForegroundColor Yellow
    if ($Exception) {
        Write-Host $Exception.Message -ForegroundColor Yellow
    }
    Write-Host
}

function Invoke-DownloadMethodWithRetries {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Url,
        [Parameter(Mandatory = $true)]
        [string]$DestinationPath,
        [Parameter(Mandatory = $true)]
        [System.Net.WebClient]$WebClient,
        [Parameter(Mandatory = $true)]
        [ValidateSet('curl', 'webclient')]
        [string]$DownloadMethod,
        [Parameter(Mandatory = $true)]
        [string]$FileName
    )

    $lastError = $null

    for ($attempt = 1; $attempt -le 2; $attempt++) {
        try {
            if ($attempt -gt 1) {
                Write-Host ("Download method: {0} (attempt {1}/2)" -f $DownloadMethod, $attempt) -ForegroundColor Yellow
            }

            Invoke-SpotifyDownloadAttempt `
                -Url $Url `
                -DestinationPath $DestinationPath `
                -WebClient $WebClient `
                -DownloadMethod $DownloadMethod

            return [PSCustomObject]@{
                Success = $true
                Error   = $null
                Method  = $DownloadMethod
            }
        }
        catch {
            $lastError = $_.Exception
            Write-Host

            if ($attempt -eq 1) {
                Write-Host ($lang).Download $FileName -ForegroundColor RED
                Write-DownloadFailureDetails -Method $DownloadMethod -Exception $lastError
                if ($stageStatus) { $stageStatus.Pause() }
                $retryStatus = Start-ConsoleStage -Message ([string]$lang.Download2).TrimEnd('.', [char]0x2026)
                try {
                    Write-Host
                    Start-Sleep -Seconds 5
                }
                finally {
                    if ($retryStatus) { $retryStatus.Dispose() }
                    if ($stageStatus) { $stageStatus.Resume() }
                }
            }
        }
    }

    return [PSCustomObject]@{
        Success = $false
        Error   = $lastError
        Method  = $DownloadMethod
    }
}

function Invoke-WebClientDownloadWithProgress {
    param(
        [Parameter(Mandatory = $true)]
        [System.Net.WebClient]$WebClient,
        [Parameter(Mandatory = $true)]
        [string]$Url,
        [Parameter(Mandatory = $true)]
        [string]$DestinationPath
    )

    $fileName = Split-Path -Path $DestinationPath -Leaf
    $previousProgressPreference = $ProgressPreference
    $responseStream = $null
    $fileStream = $null
    $stopwatch = $null

    try {
        $ProgressPreference = 'Continue'
        $responseStream = $WebClient.OpenRead($Url)

        if ($null -eq $responseStream) {
            throw "Failed to open response stream for $Url"
        }

        $totalBytes = 0L
        $contentLength = $WebClient.ResponseHeaders['Content-Length']
        if ($contentLength) {
            $null = [long]::TryParse($contentLength, [ref]$totalBytes)
        }

        $fileStream = [System.IO.File]::Open($DestinationPath, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)

        $buffer = New-Object byte[] 262144
        $bytesReceived = 0L
        $progressUpdateIntervalMs = 200
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        $lastProgressUpdateMs = - $progressUpdateIntervalMs

        while (($bytesRead = $responseStream.Read($buffer, 0, $buffer.Length)) -gt 0) {
            $fileStream.Write($buffer, 0, $bytesRead)
            $bytesReceived += $bytesRead

            if (($stopwatch.ElapsedMilliseconds - $lastProgressUpdateMs) -ge $progressUpdateIntervalMs) {
                if ($totalBytes -gt 0) {
                    $percentComplete = [Math]::Min([int][Math]::Floor(($bytesReceived / $totalBytes) * 100), 100)
                    $status = "{0} / {1} ({2}%)" -f (Format-DownloadSizeMb -Bytes $bytesReceived), (Format-DownloadSizeMb -Bytes $totalBytes), $percentComplete
                    Write-Progress -Activity "Downloading $fileName" -Status $status -PercentComplete $percentComplete
                }
                else {
                    $status = "{0} downloaded" -f (Format-DownloadSizeMb -Bytes $bytesReceived)
                    Write-Progress -Activity "Downloading $fileName" -Status $status -PercentComplete 0
                }

                $lastProgressUpdateMs = $stopwatch.ElapsedMilliseconds
            }
        }

        if ($totalBytes -gt 0) {
            $completedStatus = "{0} / {1} (100%)" -f (Format-DownloadSizeMb -Bytes $bytesReceived), (Format-DownloadSizeMb -Bytes $totalBytes)
            Write-Progress -Activity "Downloading $fileName" -Status $completedStatus -PercentComplete 100
        }

        Write-Progress -Activity "Downloading $fileName" -Completed
    }
    finally {
        if ($null -ne $stopwatch) {
            $stopwatch.Stop()
        }
        if ($null -ne $fileStream) {
            $fileStream.Dispose()
        }
        if ($null -ne $responseStream) {
            $responseStream.Dispose()
        }

        Write-Progress -Activity "Downloading $fileName" -Completed
        $ProgressPreference = $previousProgressPreference
    }
}

function Invoke-SpotifyDownloadAttempt {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Url,
        [Parameter(Mandatory = $true)]
        [string]$DestinationPath,
        [Parameter(Mandatory = $true)]
        [System.Net.WebClient]$WebClient,
        [Parameter(Mandatory = $true)]
        [ValidateSet('curl', 'webclient')]
        [string]$DownloadMethod
    )

    switch ($DownloadMethod) {
        'curl' {
            if (Test-Path -LiteralPath $DestinationPath) {
                Remove-Item -LiteralPath $DestinationPath -Force -ErrorAction SilentlyContinue
            }

            if ($null -eq $script:curlSupportsFailWithBody) {
                try {
                    $helpOutput = curl.exe --help all 2>$null
                    $script:curlSupportsFailWithBody = [bool]($helpOutput -match '--fail-with-body')
                }
                catch {
                    $script:curlSupportsFailWithBody = $false
                }
            }

            $curlFailOption = if ($script:curlSupportsFailWithBody) { '--fail-with-body' } else { '--fail' }
            $curlOutput = & curl.exe `
                -q `
                -L `
                -k `
                $curlFailOption `
                --connect-timeout 15 `
                --ssl-no-revoke `
                --progress-bar `
                -o $DestinationPath `
                -w "`nHTTP_STATUS:%{http_code}`n" `
                $Url
            $curlExitCode = $LASTEXITCODE

            $curlOutputText = Convert-CommandOutputToString -Output $curlOutput
            $httpStatus = Get-CurlHttpStatus -Output $curlOutputText
            $curlDetails = Get-CurlDiagnosticDetails -Output $curlOutputText
            $responseText = ''

            if ([string]::IsNullOrWhiteSpace($curlDetails)) {
                $curlDetails = "curl exited with code $curlExitCode"
            }

            if ($httpStatus) {
                try {
                    if (Test-Path -LiteralPath $DestinationPath) {
                        $responseFile = Get-Item -LiteralPath $DestinationPath -ErrorAction Stop
                        if ($responseFile.Length -gt 0) {
                            $bytesToRead = [Math]::Min([int]$responseFile.Length, 4096)
                            $stream = [System.IO.File]::OpenRead($DestinationPath)
                            try {
                                $buffer = New-Object byte[] $bytesToRead
                                $bytesRead = $stream.Read($buffer, 0, $buffer.Length)
                            }
                            finally {
                                $stream.Dispose()
                            }

                            if ($bytesRead -gt 0) {
                                $responseText = [System.Text.Encoding]::UTF8.GetString($buffer, 0, $bytesRead)
                                $responseText = $responseText -replace "[`0-\b\v\f\x0E-\x1F]", " "
                                $responseText = ($responseText -replace '\s+', ' ').Trim()
                            }
                        }
                    }
                }
                catch {
                    $responseText = ''
                }
            }

            $curlFailureKind = if ($httpStatus) { 'http' } else { 'network' }

            if ($curlExitCode -ne 0) {
                $message = Format-CurlFailureMessage -Url $Url -Stage 'download request' -ExitCode $curlExitCode -HttpStatus $httpStatus -Details $curlDetails -ResponseText $responseText
                throw (New-DownloadFailureException -Message $message -DownloadMethod 'curl' -FailureKind $curlFailureKind -HttpStatus $httpStatus -ExitCode $curlExitCode)
            }

            if ($httpStatus -ne '200') {
                $message = Format-CurlFailureMessage -Url $Url -Stage 'download request' -ExitCode $curlExitCode -HttpStatus $httpStatus -Details $curlDetails -ResponseText $responseText
                throw (New-DownloadFailureException -Message $message -DownloadMethod 'curl' -FailureKind 'http' -HttpStatus $httpStatus -ExitCode $curlExitCode)
            }

            if (!(Test-Path -LiteralPath $DestinationPath)) {
                throw "curl download failed`nURL: $Url`nDestination file was not created: $DestinationPath"
            }

            $downloadedFile = Get-Item -LiteralPath $DestinationPath -ErrorAction SilentlyContinue
            if ($null -eq $downloadedFile -or $downloadedFile.Length -le 0) {
                throw "curl download failed`nURL: $Url`nDownloaded file is empty: $DestinationPath"
            }

            return
        }
        'webclient' {
            try {
                Invoke-WebClientDownloadWithProgress -WebClient $WebClient -Url $Url -DestinationPath $DestinationPath
            }
            catch {
                $webException = $_.Exception
                $httpStatus = ''
                $details = $webException.Message
                $failureKind = 'network'

                if ($webException -is [System.Net.WebException]) {
                    $details = "WebException status: $($webException.Status)"

                    $httpResponse = $webException.Response -as [System.Net.HttpWebResponse]
                    if ($httpResponse) {
                        $httpStatus = [string][int]$httpResponse.StatusCode
                        $statusDescription = [string]$httpResponse.StatusDescription
                        $failureKind = 'http'
                        if ([string]::IsNullOrWhiteSpace($statusDescription)) {
                            $details = $webException.Message
                        }
                        else {
                            $details = $statusDescription
                        }
                    }
                    elseif ($webException.Message) {
                        $details = "WebException status: $($webException.Status)`n$($webException.Message)"
                    }
                }

                $lines = @(
                    'webclient download request failed',
                    "URL: $Url"
                )

                if ($httpStatus) {
                    $lines += "HTTP status: $httpStatus"
                }

                if ($details) {
                    $lines += "Details: $details"
                }

                $message = $lines -join [Environment]::NewLine
                throw (New-DownloadFailureException -Message $message -DownloadMethod 'webclient' -FailureKind $failureKind -HttpStatus $httpStatus -InnerException $webException)
            }

            return
        }
    }
}

function downloadSp([string]$DownloadFolder) {

    $webClient = New-Object -TypeName System.Net.WebClient

    $spotifyVersion = Get-SpotifyVersionNumber -SpotifyVersion $onlineFull
    $downloadVersion = if ($onlineDownloadVersion) { $onlineDownloadVersion } else { $onlineFull }
    $arch = Get-SpotifyInstallerArchitecture `
        -SystemArchitecture $systemArchitecture `
        -SpotifyVersion $spotifyVersion `
        -LastX86SupportedVersion $last_x86

    $downloadBaseUrl = $spotifyDownloadBaseUrl
    if ($downloadVersion -eq $spotifyTemporaryDownloadVersion -and $arch -eq 'x64') {
        $downloadBaseUrl = $spotifyTemporaryDownloadBaseUrl
    }

    $web_Url = "$downloadBaseUrl/spotify_installer-$downloadVersion-$arch.exe"
    $local_Url = Join-Path $DownloadFolder 'SpotifySetup.exe'
    $web_name_file = "SpotifySetup.exe"
    try {
        $selectedDownloadMethod = Resolve-SpotifyDownloadMethod -ForcedMethod $download_method
    }
    catch {
        Write-Warning $_.Exception.Message
        Stop-Script
    }

    $lastDownloadError = $null
    $lastDownloadMethod = $selectedDownloadMethod

    if ($selectedDownloadMethod -eq 'curl') {
        $curlResult = Invoke-DownloadMethodWithRetries `
            -Url $web_Url `
            -DestinationPath $local_Url `
            -WebClient $webClient `
            -DownloadMethod 'curl' `
            -FileName $web_name_file

        if ($curlResult.Success) {
            return
        }

        $lastDownloadError = $curlResult.Error
        $lastDownloadMethod = $curlResult.Method

        Write-DownloadFailureDetails -Method 'curl' -Exception $lastDownloadError -Title 'Curl download failed again'

        $httpStatus = if ($lastDownloadError) { [string]$lastDownloadError.Data['HttpStatus'] } else { '' }
        $shouldUseWebClientFallback = $httpStatus -ne '429'
        if ($shouldUseWebClientFallback) {
            Write-Host "Switching to WebClient fallback..." -ForegroundColor Yellow
            Write-Host

            if (Test-Path -LiteralPath $local_Url) {
                Remove-Item -LiteralPath $local_Url -Force -ErrorAction SilentlyContinue
            }

            try {
                $lastDownloadMethod = 'webclient'
                Write-Host "Download method: webclient (fallback)" -ForegroundColor Yellow
                Invoke-SpotifyDownloadAttempt `
                    -Url $web_Url `
                    -DestinationPath $local_Url `
                    -WebClient $webClient `
                    -DownloadMethod 'webclient'
                return
            }
            catch {
                $lastDownloadError = $_.Exception
                Write-Host
                Write-DownloadFailureDetails -Method 'webclient' -Exception $lastDownloadError -Title 'WebClient fallback failed'
            }
        }
        else {
            if ($httpStatus) {
                Write-Host ("Skipping WebClient fallback because the server returned HTTP {0}." -f $httpStatus) -ForegroundColor Yellow
                Write-Host
            }
        }
    }
    else {
        $downloadResult = Invoke-DownloadMethodWithRetries `
            -Url $web_Url `
            -DestinationPath $local_Url `
            -WebClient $webClient `
            -DownloadMethod $selectedDownloadMethod `
            -FileName $web_name_file

        if ($downloadResult.Success) {
            return
        }

        $lastDownloadError = $downloadResult.Error
        $lastDownloadMethod = $downloadResult.Method
    }

    Write-Host ($lang).Download3 -ForegroundColor RED
    if ($lastDownloadError) {
        Write-DownloadFailureDetails -Method $lastDownloadMethod -Exception $lastDownloadError
    }
    Write-Host ($lang).Download4`n

    if ($DownloadFolder -and (Test-Path $DownloadFolder)) {
        Start-Sleep -Milliseconds 200
        Remove-Item -Recurse -LiteralPath $DownloadFolder -ErrorAction SilentlyContinue
    }

    Stop-Script
}

function Remove-TempDirectory {
    param(
        [string]$Directory,
        [int]$DelayMs = 200
    )
    if ($Directory -and (Test-Path $Directory)) {
        Start-Sleep -Milliseconds $DelayMs
        Remove-Item -Recurse -LiteralPath $Directory -ErrorAction SilentlyContinue -Force
    }
}

function DesktopFolder {
    $methods = @(
        { [Environment]::GetFolderPath('DesktopDirectory') },
        {
            $folders = Get-ItemProperty -LiteralPath 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders' -ErrorAction Stop
            $folders.Desktop
            $folders.'{754AC886-DF64-4CBA-86B5-F7FBF4FBCEF5}'
        },
        {
            if (-not [string]::IsNullOrWhiteSpace($env:USERPROFILE)) {
                Join-Path $env:USERPROFILE 'Desktop' -ErrorAction Stop
            }
        }
    )

    foreach ($method in $methods) {
        try { $candidates = & $method }
        catch {
            Write-Verbose ("Desktop folder lookup failed: {0}" -f $_.Exception.Message)
            continue
        }

        foreach ($candidate in $candidates) {
            if ($candidate -isnot [string] -or [string]::IsNullOrWhiteSpace($candidate)) { continue }
            try {
                $desktop_folder = [Environment]::ExpandEnvironmentVariables($candidate)
                if ([IO.Path]::IsPathRooted($desktop_folder) -and
                    (Test-Path -LiteralPath $desktop_folder -PathType Container -ErrorAction Stop)) {
                    return $desktop_folder
                }
            }
            catch {
                Write-Verbose ("Desktop folder lookup failed: {0}" -f $_.Exception.Message)
            }
        }
    }
    return $null
}

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()

    try {
        $principal = New-Object -TypeName Security.Principal.WindowsPrincipal -ArgumentList $identity
        return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    }
    finally {
        $identity.Dispose()
    }
}

function ConvertTo-DefenderExclusionPath {
    param (
        [string[]]$Path
    )

    $normalizedPaths = foreach ($item in $Path) {
        if ([string]::IsNullOrWhiteSpace($item)) { continue }

        try {
            [IO.Path]::GetFullPath([Environment]::ExpandEnvironmentVariables($item))
        }
        catch {
            Write-Verbose "Invalid Microsoft Defender exclusion path: $item"
        }
    }

    return @($normalizedPaths | Sort-Object -Unique)
}

function ConvertTo-PowerShellStringLiteral {
    param (
        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string]$Value
    )

    if ($Value.IndexOf([char]34) -ge 0) {
        throw 'Double quotes are not valid in Windows paths'
    }

    $escapedValue = [Management.Automation.Language.CodeGeneration]::EscapeSingleQuotedStringContent($Value)
    return "'$escapedValue'"
}

function Add-SpotifyDefenderExclusions {
    param (
        [Parameter(Mandatory = $true)]
        [string[]]$Path,

        [Parameter(Mandatory = $true)]
        [string[]]$ProcessPath
    )

    [string[]]$paths = @(ConvertTo-DefenderExclusionPath -Path $Path)
    [string[]]$processPaths = @(ConvertTo-DefenderExclusionPath -Path $ProcessPath)
    if ($paths.Count -eq 0 -and $processPaths.Count -eq 0) { return }

    $defenderPrompt = $lang.DefenderPrompt
    $defenderAdded = $lang.DefenderAdded

    try {
        $isAdministrator = Test-IsAdministrator

        if (-not $isAdministrator) {
            do {
                $defenderChoice = Read-Host -Prompt $defenderPrompt
                Write-Host
                if ($defenderChoice -notmatch '^y$|^n$') { incorrectValue }
            }
            while ($defenderChoice -notmatch '^y$|^n$')

            if ($defenderChoice -eq 'n') { return }
        }

        if ($isAdministrator) {
            $modulePath = [IO.Path]::Combine(
                [Environment]::SystemDirectory,
                'WindowsPowerShell\v1.0\Modules\Defender\Defender.psd1'
            )
            $null = Import-Module -Name $modulePath -Force -ErrorAction Stop
            $preferences = Defender\Get-MpPreference -ErrorAction Stop
            $currentPaths = @($preferences.ExclusionPath)
            $currentProcessPaths = @($preferences.ExclusionProcess)
            $missingPaths = @($paths | Where-Object { $_ -notin $currentPaths })
            $missingProcessPaths = @($processPaths | Where-Object { $_ -notin $currentProcessPaths })

            if ($missingPaths.Count -gt 0) {
                $null = Defender\Add-MpPreference -ExclusionPath $missingPaths -Force -ErrorAction Stop
            }
            if ($missingProcessPaths.Count -gt 0) {
                $null = Defender\Add-MpPreference -ExclusionProcess $missingProcessPaths -Force -ErrorAction Stop
            }

            $verified = $false
            for ($attempt = 0; $attempt -lt 5; $attempt++) {
                $updatedPreferences = Defender\Get-MpPreference -ErrorAction Stop
                $updatedPaths = @($updatedPreferences.ExclusionPath)
                $updatedProcessPaths = @($updatedPreferences.ExclusionProcess)
                $remainingPaths = @($paths | Where-Object { $_ -notin $updatedPaths })
                $remainingProcessPaths = @($processPaths | Where-Object { $_ -notin $updatedProcessPaths })
                if ($remainingPaths.Count -eq 0 -and $remainingProcessPaths.Count -eq 0) {
                    $verified = $true
                    break
                }
                if ($attempt -lt 4) { Start-Sleep -Milliseconds 250 }
            }
            if (-not $verified) {
                throw 'Microsoft Defender exclusion verification failed'
            }

            Write-Host $defenderAdded
            Write-Host
            return
        }

        $pathLiterals = @($paths | ForEach-Object {
                ConvertTo-PowerShellStringLiteral -Value $_
            }) -join ', '
        $processPathLiterals = @($processPaths | ForEach-Object {
                ConvertTo-PowerShellStringLiteral -Value $_
            }) -join ', '
        $command = @(
            "`$ErrorActionPreference = 'Stop';"
            'try {'
            "[string[]]`$paths = @($pathLiterals);"
            "[string[]]`$processPaths = @($processPathLiterals);"
            "`$modulePath = [IO.Path]::Combine([Environment]::SystemDirectory, 'WindowsPowerShell\v1.0\Modules\Defender\Defender.psd1');"
            '$null = Import-Module -Name $modulePath -Force -ErrorAction Stop;'
            '$preferences = Defender\Get-MpPreference -ErrorAction Stop;'
            '$currentPaths = @($preferences.ExclusionPath);'
            '$currentProcessPaths = @($preferences.ExclusionProcess);'
            '$missingPaths = @($paths | Where-Object { $_ -notin $currentPaths });'
            '$missingProcessPaths = @($processPaths | Where-Object { $_ -notin $currentProcessPaths });'
            'if ($missingPaths.Count -gt 0) { $null = Defender\Add-MpPreference -ExclusionPath $missingPaths -Force -ErrorAction Stop };'
            'if ($missingProcessPaths.Count -gt 0) { $null = Defender\Add-MpPreference -ExclusionProcess $missingProcessPaths -Force -ErrorAction Stop };'
            '$verified = $false;'
            'for ($attempt = 0; $attempt -lt 5; $attempt++) {'
            '$updatedPreferences = Defender\Get-MpPreference -ErrorAction Stop;'
            '$updatedPaths = @($updatedPreferences.ExclusionPath);'
            '$updatedProcessPaths = @($updatedPreferences.ExclusionProcess);'
            '$remainingPaths = @($paths | Where-Object { $_ -notin $updatedPaths });'
            '$remainingProcessPaths = @($processPaths | Where-Object { $_ -notin $updatedProcessPaths });'
            'if ($remainingPaths.Count -eq 0 -and $remainingProcessPaths.Count -eq 0) { $verified = $true; break };'
            'if ($attempt -lt 4) { Start-Sleep -Milliseconds 250 };'
            '}'
            "if (-not `$verified) { throw 'Microsoft Defender exclusion verification failed' };"
            'exit 0'
            '}'
            'catch {'
            'exit 1'
            '}'
        ) -join ' '

        $systemDirectoryName = if (
            [Environment]::Is64BitOperatingSystem -and
            -not [Environment]::Is64BitProcess
        ) {
            'Sysnative'
        }
        else {
            'System32'
        }
        $powerShellPath = Join-Path $env:SystemRoot "$systemDirectoryName\WindowsPowerShell\v1.0\powershell.exe"
        $startProcessParams = @{
            FilePath     = $powerShellPath
            ArgumentList = "-NoLogo -NoProfile -Command `"$command`""
            Verb          = 'RunAs'
            WindowStyle   = 'Normal'
            Wait          = $true
            PassThru      = $true
            ErrorAction   = 'Stop'
        }

        $process = Start-Process @startProcessParams
        if ($process.ExitCode -ne 0) {
            throw "Elevated Microsoft Defender command failed with exit code $($process.ExitCode)"
        }
        Write-Host $defenderAdded
        Write-Host
    }
    catch {
        Write-Warning $lang.DefenderFailed
        Write-Verbose $_.Exception.Message
        Write-Host
    }
}

if (-not $defender_exclusions_off) {
    try {
        $desktop_folder = DesktopFolder
        $desktopShortcut = if ($desktop_folder) { Join-Path $desktop_folder 'Spotify.lnk' } else { $null }
        $currentProcess = [Diagnostics.Process]::GetCurrentProcess()
        try {
            $defenderPowerShellProcess = $currentProcess.MainModule.FileName
        }
        finally {
            $currentProcess.Dispose()
        }
        $defenderExclusionPaths = @(
            $spotifyRoamingDirectory
            $spotifyDirectory2
            $spotifyExecutable
            $spotifyDll
            $chrome_elf
            $xpui_spa_patch
            $desktopShortcut
            $start_menu
        )
        $null = Add-SpotifyDefenderExclusions `
            -Path $defenderExclusionPaths `
            -ProcessPath $defenderPowerShellProcess
    }
    catch {
        Write-Warning $lang.DefenderFailed
        Write-Verbose $_.Exception.Message
        Write-Host
    }
}

function Kill-Spotify {
    param (
        [int]$maxAttempts = 5
    )

    for ($attempt = 1; $attempt -le $maxAttempts; $attempt++) {
        $allProcesses = Get-Process -ErrorAction SilentlyContinue

        $spotifyProcesses = $allProcesses | Where-Object { $_.ProcessName -like "*spotify*" }

        if ($spotifyProcesses) {
            foreach ($process in $spotifyProcesses) {
                try {
                    Stop-Process -Id $process.Id -Force
                }
                catch {
                    # Ignore NoSuchProcess exception
                }
            }
            Start-Sleep -Seconds 1
        }
        else {
            break
        }
    }

    if ($attempt -gt $maxAttempts) {
        Write-Host "The maximum number of attempts to terminate a process has been reached."
    }
}


# Defer Store removal until the replacement installer is downloaded
if ($win10 -or $win11 -or $win8_1 -or $win8 -or $win12) {

    if (Get-AppxPackage -Name SpotifyAB.SpotifyMusic) {
        Write-Host ($lang).MsSpoti`n

        if (!($confirm_uninstall_ms_spoti)) {
            do {
                $ch = Read-Host -Prompt ($lang).MsSpoti2
                Write-Host
                if (!($ch -eq 'n' -or $ch -eq 'y')) {
                    incorrectValue
                }
            }

            while ($ch -notmatch '^y$|^n$')
        }
        if ($confirm_uninstall_ms_spoti) { $ch = 'y' }
        if ($ch -eq 'y') {
            $uninstallStoreSpotify = $true
        }
        if ($ch -eq 'n') {
            Stop-Script
        }
    }
}

if ($premium) {
    Write-Host ($lang).Prem`n
}

$spotifyInstalled = (Test-Path -LiteralPath $spotifyExecutable)

if ($SpotifyPath -and -not $spotifyInstalled) {
    Write-Warning "Spotify not found in custom path: $spotifyDirectory"
    Stop-Script
}

if ($spotifyInstalled) {

    # Check version Spotify offline
    $offline = (Get-Item $spotifyExecutable).VersionInfo.FileVersion
    $installedVersion = $offline

    # Version comparison
    # converting strings to arrays of numbers using the -split operator and a foreach loop

    $arr1 = $online -split '\.' | foreach { [int]$_ }
    $arr2 = $offline -split '\.' | foreach { [int]$_ }
    $oldversion = $false
    $testversion = $false

    # compare each element of the array in order from most significant to least significant.
    for ($i = 0; $i -lt $arr1.Length; $i++) {
        if ($arr1[$i] -gt $arr2[$i]) {
            $oldversion = $true
            break
        }
        elseif ($arr1[$i] -lt $arr2[$i]) {
            $testversion = $true
            break
        }
    }

    # Old version Spotify (skip if custom path is used)
    if ($oldversion -and -not $SpotifyPath) {
        if (!($confirm_spoti_recomended_over) -and !($confirm_spoti_recomended_uninstall)) {
            do {
                Write-Host (($lang).OldV2 -f $offline, $online)
                $ch = Read-Host -Prompt ($lang).OldV3
                Write-Host
                if (!($ch -eq 'n' -or $ch -eq 'y')) {
                    incorrectValue
                }
            }
            while ($ch -notmatch '^y$|^n$')
        }
        if ($confirm_spoti_recomended_over -or $confirm_spoti_recomended_uninstall) {
            $ch = 'y'
        }
        if ($ch -eq 'y') {
            $upgrade_client = $true

            if (!($confirm_spoti_recomended_over) -and !($confirm_spoti_recomended_uninstall)) {
                do {
                    $ch = Read-Host -Prompt (($lang).DelOrOver -f $offline)
                    Write-Host
                    if (!($ch -eq 'n' -or $ch -eq 'y')) {
                        incorrectValue
                    }
                }
                while ($ch -notmatch '^y$|^n$')
            }
            if ($confirm_spoti_recomended_uninstall) { $ch = 'y' }
            if ($confirm_spoti_recomended_over) { $ch = 'n' }
            if ($ch -eq 'y') {
                $uninstallSpotify = $true
            }
            if ($ch -eq 'n') { $ch = $null }
        }
        if ($ch -eq 'n') {
            $downgrading = $true
        }
    }

    # Unsupported version Spotify (skip if custom path is used)
    if ($testversion -and -not $SpotifyPath) {
        $autoVersionDowngradeUninstall = $versionIsSupported -and !$confirm_spoti_recomended_over -and !$confirm_spoti_recomended_uninstall

        if (!($confirm_spoti_recomended_over) -and !($confirm_spoti_recomended_uninstall) -and !$autoVersionDowngradeUninstall) {
            do {
                Write-Host (($lang).NewV2 -f $offline, $online)
                $ch = Read-Host -Prompt (($lang).NewV3 -f $offline)
                Write-Host
                if (!($ch -eq 'n' -or $ch -eq 'y')) {
                    incorrectValue
                }
            }
            while ($ch -notmatch '^y$|^n$')
        }
        if ($confirm_spoti_recomended_over -or $confirm_spoti_recomended_uninstall -or $autoVersionDowngradeUninstall) { $ch = 'n' }
        if ($ch -eq 'y') { $upgrade_client = $false }
        if ($ch -eq 'n') {
            if (!($confirm_spoti_recomended_over) -and !($confirm_spoti_recomended_uninstall) -and !$autoVersionDowngradeUninstall) {
                do {
                    $ch = Read-Host -Prompt (($lang).Recom -f $online)
                    Write-Host
                    if (!($ch -eq 'n' -or $ch -eq 'y')) {
                        incorrectValue
                    }
                }
                while ($ch -notmatch '^y$|^n$')
            }
            if ($confirm_spoti_recomended_over -or $confirm_spoti_recomended_uninstall -or $autoVersionDowngradeUninstall) {
                $ch = 'y'
            }
            if ($ch -eq 'y') {
                $upgrade_client = $true
                $downgrading = $true
                if (!($confirm_spoti_recomended_over) -and !($confirm_spoti_recomended_uninstall) -and !$autoVersionDowngradeUninstall) {
                    do {
                        $ch = Read-Host -Prompt (($lang).DelOrOver -f $offline)
                        Write-Host
                        if (!($ch -eq 'n' -or $ch -eq 'y')) {
                            incorrectValue
                        }
                    }
                    while ($ch -notmatch '^y$|^n$')
                }
                if ($confirm_spoti_recomended_uninstall) { $ch = 'y' }
                if ($confirm_spoti_recomended_over) { $ch = 'n' }
                if ($autoVersionDowngradeUninstall) { $ch = 'y' }
                if ($ch -eq 'y') {
                    $uninstallSpotify = $true
                }
                if ($ch -eq 'n') { $ch = $null }
            }

            if ($ch -eq 'n') {
                Remove-TempDirectory -Directory $tempDirectory
                Stop-Script
            }
        }
    }
}
$installSpotify = -not $SpotifyPath -and (-not $spotifyInstalled -or $upgrade_client)
if ($installSpotify) { $offline = $online }

$ch = $null


if ($podcasts_off) {
    Write-Host ($lang).PodcatsOff`n
    $ch = 'y'
}
if ($podcasts_on) {
    Write-Host ($lang).PodcastsOn`n
    $ch = 'n'
}
if (!($podcasts_off) -and !($podcasts_on)) {

    do {
        $ch = Read-Host -Prompt ($lang).PodcatsSelect
        Write-Host
        if (!($ch -eq 'n' -or $ch -eq 'y')) { incorrectValue }
    }
    while ($ch -notmatch '^y$|^n$')
}
if ($ch -eq 'y') { $podcast_off = $true }

$ch = $null

if ($downgrading) { $upd = "`n" + [string]($lang).DowngradeNote }

else { $upd = "" }

if ($block_update_on) {
    Write-Host ($lang).UpdBlock`n
    $ch = 'y'
}
if ($block_update_off) {
    Write-Host ($lang).UpdUnblock`n
    $ch = 'n'
}
if (!($block_update_on) -and !($block_update_off)) {
    do {
        $text_upd = [string]($lang).UpdSelect + $upd
        $ch = Read-Host -Prompt $text_upd
        Write-Host
        if (!($ch -eq 'n' -or $ch -eq 'y')) { incorrectValue }
    }
    while ($ch -notmatch '^y$|^n$')
}
if ($ch -eq 'y') { $not_block_update = $false }

if (!($new_theme) -and [version]$offline -ge [version]"1.2.14.1141") {
    Write-Warning "This version does not support the old theme, use version 1.2.13.661 or below"
    Write-Host
}

if ($ch -eq 'n') {
    $not_block_update = $true
}

$ch = $null

function Get-JsonValue {
    param (
        [AllowNull()]
        [object]$Object,

        [Parameter(Mandatory = $true)]
        [string]$Name
    )

    if ($null -eq $Object) { return $null }
    $property = $Object.PSObject.Properties[$Name]
    if ($null -eq $property) { return $null }
    return $property.Value
}

function Test-PatchVersionMatch {
    param (
        [AllowNull()]
        [object]$Patch,

        [switch]$Translate
    )

    if ($null -eq $Patch) { return $false }
    if ((Get-JsonValue -Object $Patch -Name 'disable') -eq $true) { return $false }
    if ($Translate) { return $true }

    $version = Get-JsonValue -Object $Patch -Name 'version'
    $versionTo = Get-JsonValue -Object $version -Name 'to'
    $versionFr = Get-JsonValue -Object $version -Name 'fr'
    $offline_patch = $offline -replace '(\d+\.\d+\.\d+)(.\d+)', '$1'

    if ($versionTo) { $to = [version]$versionTo -ge [version]$offline_patch } else { $to = $true }
    if ($versionFr) { $fr = [version]$versionFr -le [version]$offline_patch } else { $fr = $false }

    return $fr -and $to
}

function Helper($paramname, [switch]$CheckOnly) {


    function Remove-Json {
        param (
            [Parameter(Mandatory = $true)]
            [Alias("j")]
            [PSObject]$Json,

            [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
            [Alias("p")]
            [string[]]$Properties
        )

        foreach ($Property in $Properties) {
            $Json.psobject.properties.Remove($Property)
        }
    }
    function Move-Json {
        param (
            [Parameter(Mandatory = $true)]
            [Alias("t")]
            [PSObject]$to,

            [Parameter(Mandatory = $true)]
            [Alias("n")]
            [string[]]$name,

            [Parameter(Mandatory = $true)]
            [Alias("f")]
            [PSObject]$from
        )

        foreach ($propertyName in $name) {
            $from | Add-Member -MemberType NoteProperty -Name $propertyName -Value $to.$propertyName
            Remove-Json -j $to -p $propertyName
        }
    }
    switch ( $paramname ) {
        "HtmlLicMin" {
            # Licenses HTML minification
            $name = "patches.json.others."
            $n = $licensesFileName
            $contents = "htmlmin"
            $json = $webjson.others
        }
        "HtmlBlank" {
            # htmlBlank minification
            $name = "patches.json.others."
            $n = "blank.html"
            $contents = "blank.html"
            $json = $webjson.others
        }
        "MinJs" {
            # Minification of all *.js
            $contents = "minjs"
            $json = $webjson.others
        }
        "MinJson" {
            # Minification of all *.json
            $contents = "minjson"
            $json = $webjson.others
        }
        "FixCss" {
            # Remove indent for old theme xpui.css
            $name = "patches.json.others."
            $n = "xpui.css"
            $contents = "fix-old-theme"
            $json = $webjson.others
        }
        "Fixjs" {
            $n = $name
            $contents = if ($n -eq 'xpui-pip-mini-player.js') { 'pipMiniPlayerRestore' } else { 'searchFixes' }
            $name = "patches.json.others."
            $json = $webjson.others
        }
        "Cssmin" {
            # Minification of all *.css
            $contents = "cssmin"
            $json = $webjson.others
        }
        "DisableSentry" {

            $name = "patches.json.others."
            $n = $fileName
            $contents = "disablesentry"
            $json = $webjson.others
        }
        "Discriptions" {
            # Add discriptions (xpui-desktop-modals.js)

            if (!$CheckOnly) {
                $svg_tg = $webjson.others.discriptions.svgtg
                $svg_git = $webjson.others.discriptions.svggit
                $svg_faq = $webjson.others.discriptions.svgfaq
                $replace = $webjson.others.discriptions.replace

                $replacedText = $replace -f $svg_git, $svg_tg, $svg_faq

                $webjson.others.discriptions.replace = '$1"' + $replacedText + '"})'
            }

            $name = "patches.json.others."
            $n = "xpui-desktop-modals.js"
            $contents = "discriptions"
            $json = $webjson.others
        }
        "OffadsonFullscreen" {
            # Full screen mode activation and removing "Upgrade to premium" menu, upgrade button, disabling a playlist sponsor
            $name = "patches.json.free."
            $n = "xpui.js"
            $contents = $webjson.free.psobject.properties.name
            $json = $webjson.free
        }
        "ForcedExp" {
            # Forced disable some exp (xpui.js)
            if ($CheckOnly) {
                $name = "patches.json.others."
                $n = "xpui.js"
                $contents = "ForcedExp"
                $json = $webjson.others
                break
            }

            $offline_patch = $offline -replace '(\d+\.\d+\.\d+)(.\d+)', '$1'
            $Enable = $webjson.others.EnableExp
            $Disable = $webjson.others.DisableExp
            $Custom = $webjson.others.CustomExp

            # causes lags in the main menu 1.2.44-1.2.56
            if ([version]$offline -le [version]'1.2.56.502') { Move-Json -n 'HomeCarousels' -t $Enable -f $Disable }

            # disable search suggestions
            Move-Json -n 'SearchSuggestions' -t $Enable -f $Disable

            # disable new scrollbar
            Move-Json -n 'NewOverlayScrollbars' -t $Enable -f $Disable

            # temporarily disable collapsing right sidebar
            Move-Json -n 'PeekNpv' -t $Enable -f $Disable

            if ($podcast_off) { Move-Json -n 'HomePin' -t $Enable -f $Disable }

            # disabled broken panel from 1.2.37 to 1.2.38
            if ([version]$offline -eq [version]'1.2.37.701' -or [version]$offline -eq [version]'1.2.38.720' ) {
                Move-Json -n 'DevicePickerSidePanel' -t $Enable -f $Disable
            }

            if ([version]$offline -ge [version]'1.2.41.434' -and $lyrics_block) { Move-Json -n 'Lyrics' -t $Enable -f $Disable }

            Remove-Json -j $Enable -p 'RightSidebarLyrics'
            if ($Custom.PSObject.Properties.Name -contains 'LyricsVariationsInNPV') {
                $Custom.LyricsVariationsInNPV.value = "CONTROL"
            }

            if ([version]$offline -ge [version]'1.3.1' -and $Custom.PSObject.Properties.Name -contains 'SkipNextTooltip') {
                $Custom.SkipNextTooltip.value = "compact"
            }

            if ([version]$offline -eq [version]'1.2.30.1135') { Move-Json -n 'QueueOnRightPanel' -t $Enable -f $Disable }

            if ([version]$offline -le [version]'1.2.50.335') {

                if (!($plus)) { Move-Json -n "Plus", "AlignedCurationSavedIn" -t $Enable -f $Disable }

            }

            if (!$topsearchbar) {
                Move-Json -n "GlobalNavBar" -t $Enable -f $Disable
                $Custom.GlobalNavBar.value = "control"
                if ([version]$offline -le [version]"1.2.45.454") {
                    Move-Json -n "RecentSearchesDropdown" -t $Enable -f $Disable
                }
            }
            if ([version]$offline -le [version]'1.2.50.335') {

                if (!($funnyprogressbar)) { Move-Json -n 'HeBringsNpb' -t $Enable -f $Disable }

            }

            if ([version]$offline -le [version]'1.2.62.580') {

                if (!$newFullscreenMode) { Move-Json -n "ImprovedCinemaMode", "ImprovedCinemaModeCanvas" -t $Enable -f $Disable }

            }
            # disable subfeed filter chips on home
            if ($homesub_off) {
                Move-Json -n "HomeSubfeeds" -t $Enable -f $Disable
            }

            # Old theme
            if (!($new_theme) -and [version]$offline -le [version]"1.2.13.661") {

                Move-Json -n 'RightSidebar', 'LeftSidebar' -t $Enable -f $Disable

                Remove-Json -j $Custom -p "NavAlt", 'NavAlt2'
                Remove-Json -j $Enable -p 'RightSidebarLyrics', 'RightSidebarCredits', 'RightSidebar', 'LeftSidebar', 'RightSidebarColors'
            }
            # New theme
            else {
                if ($rightsidebar_off -and [version]$offline -lt [version]"1.2.24.756") {
                    Move-Json -n 'RightSidebar' -t $Enable -from $Disable
                }
                else {
                    if (!($rightsidebarcolor)) { Remove-Json -j $Enable -p 'RightSidebarColors' }
                }
            }
            if (!$premium) { Remove-Json -j $Enable -p 'RemoteDownloads', 'Magpie', 'MagpiePrompting', 'MagpieScheduling', 'MagpieCuration', 'MagpieAudiobookRows' }

            # Disable unimportant exp
            if ($exp_spotify) {
                $objects = @(
                    @{
                        Object           = $webjson.others.CustomExp.psobject.properties
                        PropertiesToKeep = @('LyricsUpsell', 'LyricsVariationsInNPV')
                    },
                    @{
                        Object           = $webjson.others.EnableExp.psobject.properties
                        PropertiesToKeep = @('BrowseViaPathfinder', 'HomeViaGraphQLV2')
                    }
                )

                foreach ($obj in $objects) {
                    $propertiesToRemove = $obj.Object.Name | Where-Object { $_ -notin $obj.PropertiesToKeep }
                    $propertiesToRemove | foreach {
                        $obj.Object.Remove($_)
                    }
                }

            }

            $Exp = ($Enable, $Disable, $Custom)

            foreach ($item in $Exp) {
                $itemProperties = $item | Get-Member -MemberType NoteProperty | Select-Object -ExpandProperty Name

                foreach ($key in $itemProperties) {
                    $vers = $item.$key.version

                    if (!($vers.to -eq "" -or [version]$vers.to -ge [version]$offline_patch -and [version]$vers.fr -le [version]$offline_patch)) {
                        if ($item.PSObject.Properties.Name -contains $key) {
                            $item.PSObject.Properties.Remove($key)
                        }
                    }
                }
            }

            $Enable = $webjson.others.EnableExp
            $Disable = $webjson.others.DisableExp
            $Custom = $webjson.others.CustomExp

            $enableNames = foreach ($item in $Enable.PSObject.Properties.Name) {
                $webjson.others.EnableExp.$item.name
            }

            $disableNames = foreach ($item in $Disable.PSObject.Properties.Name) {
                $webjson.others.DisableExp.$item.name
            }

            $customNames = foreach ($item in $Custom.PSObject.Properties.Name) {
                $custname = $webjson.others.CustomExp.$item.name
                $custvalue = $webjson.others.CustomExp.$item.value

                # Create a string with the desired format
                $objectString = "{name:'$custname',value:'$custvalue'}"
                $objectString
            }

            # Convert the strings of objects into a single text string
            if ([string]::IsNullOrEmpty($customNames)) { $customTextVariable = '[]' }
            else { $customTextVariable = "[" + ($customNames -join ',') + "]" }
            if ([string]::IsNullOrEmpty($enableNames)) { $enableTextVariable = '[]' }
            else { $enableTextVariable = "['" + ($enableNames -join "','") + "']" }
            if ([string]::IsNullOrEmpty($disableNames)) { $disableTextVariable = '[]' }
            else { $disableTextVariable = "['" + ($disableNames -join "','") + "']" }

            $replacements = @(
                @("enable:[]", "enable:$enableTextVariable"),
                @("disable:[]", "disable:$disableTextVariable"),
                @("custom:[]", "custom:$customTextVariable")
            )

            foreach ($replacement in $replacements) {
                $webjson.others.ForcedExp.replace = $webjson.others.ForcedExp.replace.Replace($replacement[0], $replacement[1])
            }

            $name = "patches.json.others."
            $n = "xpui.js"
            $contents = "ForcedExp"
            $json = $webjson.others
        }
        "RuTranslate" {
            # Additional translation of some words for the Russian language
            $n = "ru.json"
            $contents = $webjsonru.psobject.properties.name
            $json = $webjsonru
        }
        "Binary" {
            if ($CheckOnly) {
                $name = "patches.json.others.binary."
                $n = "Spotify.exe"
                $contents = $webjson.others.binary.psobject.properties.name
                $json = $webjson.others.binary
                break
            }

            $binary = $webjson.others.binary

            if ($not_block_update) { Remove-Json -j $binary -p 'block_update' }

            if ($premium) { Remove-Json -j $binary -p 'block_slots_2', 'block_slots_3' }

            $name = "patches.json.others.binary."
            $n = "Spotify.exe"
            $contents = $webjson.others.binary.psobject.properties.name
            $json = $webjson.others.binary
        }
        "Collaborators" {
            # Hide Collaborators icon
            $name = "patches.json.others."
            $n = "xpui-routes-playlist.js"
            $contents = "collaboration"
            $json = $webjson.others
        }
        "Dev" {

            $name = "patches.json.others."
            $n = "xpui-routes-desktop-settings.js"
            $contents = "dev-tools"
            $json = $webjson.others

        }
        "HomeV2-js" {

            $name = "patches.json.others."
            $n = "home-v2.js"
            $contents = "fixHomeV2EmptyResponseCheck"
            $json = $webjson.others
        }
        "VariousofXpui-js" {
            if ($CheckOnly) {
                $name = "patches.json.VariousJs."
                $n = "xpui.js"
                $contents = $webjson.VariousJs.psobject.properties.name
                $json = $webjson.VariousJs
                break
            }

            $VarJs = $webjson.VariousJs

            if ($premium) { Remove-Json -j $VarJs -p 'mock', 'upgradeButton', 'upgradeMenu' }

            if ($topsearchbar -or ([version]$offline -ne [version]"1.2.45.451" -and [version]$offline -ne [version]"1.2.45.454")) {
                Remove-Json -j $VarJs -p "fixTitlebarHeight"
            }

            if (!($lyrics_block)) { Remove-Json -j $VarJs -p "lyrics-block" }

            else {
                Remove-Json -j $VarJs -p "lyrics-old-on"
            }

            if (!($devtools)) { Remove-Json -j $VarJs -p "dev-tools" }

            else {
                if ([version]$offline -ge [version]"1.2.35.663") {

                    # Create a copy of 'dev-tools'
                    $newDevTools = $webjson.VariousJs.'dev-tools'.PSObject.Copy()

                    # Delete the first item and change the version
                    $newDevTools.match = $newDevTools.match[0], $newDevTools.match[2]
                    $newDevTools.replace = $newDevTools.replace[0], $newDevTools.replace[2]
                    $newDevTools.version.fr = '1.2.35'

                    # Assign a copy of 'devtools' to the 'devtools' property in $web json.others
                    $webjson.others | Add-Member -Name 'dev-tools' -Value $newDevTools -MemberType NoteProperty

                    # leave only first item in $web json.Various Js.'devtools' match & replace
                    $webjson.VariousJs.'dev-tools'.match = $webjson.VariousJs.'dev-tools'.match[1]
                    $webjson.VariousJs.'dev-tools'.replace = $webjson.VariousJs.'dev-tools'.replace[1]
                }
            }

            if ($urlform_goofy -and $idbox_goofy) {
                $webjson.VariousJs.goofyhistory.replace = $webjson.VariousJs.goofyhistory.replace -f "`"$urlform_goofy`"", "`"$idbox_goofy`""
            }
            else { Remove-Json -j $VarJs -p "goofyhistory" }

            if (!($ru)) { Remove-Json -j $VarJs -p "offrujs" }

            $adds = $null
            if (!($premium) -or ($cache_limit)) {
                if (!($premium)) {
                    $adds += $webjson.VariousJs.product_state.add
                }

                if ($cache_limit) {

                    if ($cache_limit -lt 500) { $cache_limit = 500 }
                    if ($cache_limit -gt 20000) { $cache_limit = 20000 }

                    $adds2 = $webjson.VariousJs.product_state.add2
                    if (!([string]::IsNullOrEmpty($adds))) { $adds2 = ',' + $adds2 }
                    $adds += $adds2 -f $cache_limit

                }
                $repl = $webjson.VariousJs.product_state.replace
                $webjson.VariousJs.product_state.replace = $repl -f "{pairs:{$adds}}"
            }
            else { Remove-Json -j $VarJs -p 'product_state' }


            $name = "patches.json.VariousJs."
            $n = "xpui.js"
            $contents = $webjson.VariousJs.psobject.properties.name
            $json = $webjson.VariousJs
        }
    }
    $paramdata = $xpui
    $translate = $paramname -eq 'RuTranslate'

    foreach ($contentName in @($contents)) {
        if ([string]::IsNullOrEmpty($contentName)) { continue }
        $contentPatch = Get-JsonValue -Object $json -Name $contentName
        if (-not (Test-PatchVersionMatch -Patch $contentPatch -Translate:$translate)) { continue }
        if ($CheckOnly) { return $true }

        $matchValue = Get-JsonValue -Object $contentPatch -Name 'match'
        $replaceValue = Get-JsonValue -Object $contentPatch -Name 'replace'
        if ($null -eq $matchValue -or $null -eq $replaceValue) { continue }

        $matchPatterns = @($matchValue)
        $replacements = @($replaceValue)
        $isMultiple = $matchPatterns.Count -gt 1
        $logMissing = if ($isMultiple) {
            $paramname -notin 'MinJs', 'MinJson', 'Cssmin'
        } else {
            -not $translate -or $err_ru
        }

        for ($i = 0; $i -lt $matchPatterns.Count; $i++) {
            $pattern = $matchPatterns[$i]
            $result = $paramdata -replace $pattern, $replacements[$i]
            # No match returns the original string, but empty strings also share an instance
            if (-not $logMissing -or -not [object]::ReferenceEquals($paramdata, $result)) {
                $paramdata = $result
                continue
            }
            if ($paramdata.Length -eq 0 -and $paramdata -match $pattern) { continue }

            $patchLabel = "$name$contentName"
            if ($isMultiple) { $patchLabel += " $i" }
            Write-Host "Didn't find variable " -ForegroundColor red -NoNewline
            Write-Host $patchLabel 'in' $n
        }
    }
    if ($CheckOnly) { return $false }
    $paramdata
}

function extract ($counts, $method, $name, $helper, $add, $patch) {
    $zip = $null
    $reader = $null
    $writer = $null

    if ($helper -and $null -eq $add -and !(Helper -paramname $helper -CheckOnly)) { return }

    try {
        switch ( $counts ) {
            "one" {
                if ($method -eq "zip") {
                    Add-Type -Assembly 'System.IO.Compression.FileSystem'
                    $xpui_spa_patch = Join-Path (Join-Path $spotifyDirectory 'Apps') 'xpui.spa'
                    $zip = [System.IO.Compression.ZipFile]::Open($xpui_spa_patch, 'update')
                    $file = $zip.GetEntry($name)
                    if ($null -eq $file) {
                        Write-Warning "Error: Archive entry not found: $name"
                        return
                    }
                    $reader = New-Object System.IO.StreamReader($file.Open())
                }
                elseif ($method -eq "nonezip") {
                    $file = Get-Item (Join-Path (Join-Path (Join-Path $spotifyDirectory 'Apps') 'xpui') $name) -ErrorAction Stop
                    $reader = New-Object -TypeName System.IO.StreamReader -ArgumentList $file
                }
                else {
                    throw "Unsupported extraction method: $method"
                }

                $xpui = $reader.ReadToEnd()
                $reader.Dispose()
                $reader = $null

                if ($helper) { $xpui = Helper -paramname $helper }
                if ($method -eq "zip") { $writer = New-Object System.IO.StreamWriter($file.Open()) }
                if ($method -eq "nonezip") { $writer = New-Object System.IO.StreamWriter -ArgumentList $file }
                $writer.BaseStream.SetLength(0)
                $writer.Write($xpui)
                if ($add) { $add | foreach { $writer.Write([System.Environment]::NewLine + $PSItem ) } }
                $writer.Dispose()
                $writer = $null
            }
            "more" {
                Add-Type -Assembly 'System.IO.Compression.FileSystem'
                $xpui_spa_patch = Join-Path (Join-Path $spotifyDirectory 'Apps') 'xpui.spa'
                $zip = [System.IO.Compression.ZipFile]::Open($xpui_spa_patch, 'update')
                $entries = @($zip.Entries | Where-Object { $_.FullName -like $name -and $_.FullName.Split('/') -notcontains 'spotx-helper' })

                foreach ($entry in $entries) {
                    $reader = New-Object System.IO.StreamReader($entry.Open())
                    $xpui = $reader.ReadToEnd()
                    $reader.Dispose()
                    $reader = $null

                    $xpui = Helper -paramname $helper
                    $writer = New-Object System.IO.StreamWriter($entry.Open())
                    $writer.BaseStream.SetLength(0)
                    $writer.Write($xpui)
                    $writer.Dispose()
                    $writer = $null
                }
            }
            "exe" {
                $ANSI = [Text.Encoding]::GetEncoding(1251)
                $xpui = [IO.File]::ReadAllText($spotify_binary, $ANSI)
                $xpui = Helper -paramname $helper
                [IO.File]::WriteAllText($spotify_binary, $xpui, $ANSI)
            }
        }
    }
    catch {
        Stop-BrokenSpotifyFiles -Details "Error: $($_.Exception.Message)"
    }
    finally {
        if ($null -ne $reader) { $reader.Dispose() }
        if ($null -ne $writer) { $writer.Dispose() }
        if ($null -ne $zip) { $zip.Dispose() }
    }
}

function injection {
    param(
        [Alias("p")]
        [string]$ArchivePath,

        [Alias("f")]
        [string]$FolderInArchive,

        [Alias("n")]
        [string[]]$FileNames,

        [Alias("c")]
        [string[]]$FileContents,

        [Alias("i")]
        [string[]]$FilesToInject  # force only specific file/files to connect index.html otherwise all will be connected
    )

    $folderPathInArchive = "$($FolderInArchive)/"

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = $null

    try {
        $archive = [System.IO.Compression.ZipFile]::Open($ArchivePath, 'Update')

        for ($i = 0; $i -lt $FileNames.Length; $i++) {
            $fileName = $FileNames[$i]
            $fileContent = $FileContents[$i]

            $entry = $archive.GetEntry($folderPathInArchive + $fileName)
            if ($entry -eq $null) {
                $stream = $archive.CreateEntry($folderPathInArchive + $fileName).Open()
            }
            else {
                $stream = $entry.Open()
            }

            $stream.SetLength(0)
            $writer = [System.IO.StreamWriter]::new($stream)
            $writer.Write($fileContent)

            $writer.Dispose()
            $stream.Dispose()
        }

        $indexEntry = $archive.Entries | Where-Object { $_.FullName -eq "index.html" }
        if ($indexEntry -ne $null) {
            $indexStream = $indexEntry.Open()
            $reader = [System.IO.StreamReader]::new($indexStream)
            $indexContent = $reader.ReadToEnd()
            $reader.Dispose()
            $indexStream.Dispose()

            $headTagIndex = $indexContent.IndexOf("</head>")
            $scriptTagIndex = $indexContent.IndexOf("<script")

            if ($headTagIndex -ge 0 -or $scriptTagIndex -ge 0) {
                $filesToInject = if ($FilesToInject) { $FilesToInject } else { $FileNames }

                foreach ($fileName in $filesToInject) {
                    $resourcePath = "/$FolderInArchive/$fileName"
                    if ($fileName.EndsWith(".js")) {
                        $tagName = 'script'
                        $attribute = 'src'
                        $insertIndex = $scriptTagIndex
                        $tag = "<script defer=`"defer`" src=`"$resourcePath`"></script>"
                    }
                    elseif ($fileName.EndsWith(".css")) {
                        $tagName = 'link'
                        $attribute = 'href'
                        $insertIndex = $headTagIndex
                        $tag = "<link href=`"$resourcePath`" rel=`"stylesheet`">"
                    }
                    else { continue }

                    $connectionPattern = '(?i)<' + $tagName + '(?=\s)(?:[^>"'']|"[^"]*"|''[^'']*'')*?\s' +
                        $attribute + '\s*=\s*(["''])(?-i:' + [regex]::Escape($resourcePath) + ')\1'
                    if ([regex]::IsMatch($indexContent, $connectionPattern)) { continue }

                    $indexContent = $indexContent.Insert($insertIndex, $tag)

                    # Shift the other insertion point without reordering same-type files
                    if ($tagName -eq 'script') {
                        if ($headTagIndex -ge $insertIndex) { $headTagIndex += $tag.Length }
                    }
                    elseif ($scriptTagIndex -ge $insertIndex) {
                        $scriptTagIndex += $tag.Length
                    }
                }

                $indexEntry.Delete()
                $newIndexEntry = $archive.CreateEntry("index.html").Open()
                $indexWriter = [System.IO.StreamWriter]::new($newIndexEntry)
                $indexWriter.Write($indexContent)
                $indexWriter.Dispose()
                $newIndexEntry.Dispose()

            }
            else {
                Write-Warning "<script or </head> tag was not found in the index.html file in the archive."
            }
        }
        else {
            Write-Warning "index.html not found in xpui.spa"
        }
    }
    catch {
        Stop-BrokenSpotifyFiles -Details "Error: $($_.Exception.Message)"
    }
    finally {
        if ($archive -ne $null) {
            $archive.Dispose()
        }
    }
}


function Extract-WebpackModules {
    param(
        [Parameter(Mandatory = $true)]
        [string]$InputFile
    )

    $scriptStart = Get-Date
    Write-Debug "=== Script execution started ==="
    Write-Debug "Input file: $InputFile"

    function Encode-UTF16LE {
        param([byte[]]$Bytes)
        $str = [System.Text.Encoding]::UTF8.GetString($Bytes)
        [System.Text.Encoding]::Unicode.GetBytes($str)
    }

    $StartMarker = [System.Text.Encoding]::UTF8.GetBytes("var __webpack_modules__={")
    $EndMarker = [System.Text.Encoding]::UTF8.GetBytes("//# sourceMappingURL=xpui-modules.js.map")

    [byte[]]$fileContent = [System.IO.File]::ReadAllBytes($InputFile)

    $isUTF16LE = $false
    if ($fileContent.Length -ge 2 -and $fileContent[0] -eq 0xFF -and $fileContent[1] -eq 0xFE) {
        $isUTF16LE = $true
    }
    elseif ($fileContent.Length -gt 100 -and $fileContent[1] -eq 0x00) {
        $isUTF16LE = $true
    }
    if (-not $isUTF16LE) {
        Write-Error "File is not in UTF-16LE format: $InputFile"
        exit 1
    }

    $searchStartMarker = Encode-UTF16LE -Bytes $StartMarker
    $searchEndMarker = Encode-UTF16LE -Bytes $EndMarker

    Initialize-BinaryScanner

    $startIdx = [BinaryScannerV5]::FindBytes($fileContent, $searchStartMarker, 2)
    if ($startIdx -eq -1) {
        Write-Error "Start marker not found"
        exit 1
    }
    Write-Debug "Start marker found at index $startIdx"

    $endMarkerSearchOffset = $startIdx + $searchStartMarker.Length
    $endIdx = [BinaryScannerV5]::FindBytes($fileContent, $searchEndMarker, $endMarkerSearchOffset)
    if ($endIdx -eq -1) {
        Write-Error "End marker not found after index $endMarkerSearchOffset"
        exit 1
    }
    Write-Debug "End marker found at absolute index $endIdx"

    $endDataIdx = $endIdx + $searchEndMarker.Length
    $length = $endDataIdx - $startIdx

    Write-Debug "Decoding data from UTF-16LE..."
    $decodedString = [System.Text.Encoding]::Unicode.GetString($fileContent, $startIdx, $length)

    $scriptEnd = Get-Date
    $duration = [math]::Round(($scriptEnd - $scriptStart).TotalSeconds, 1)
    Write-Debug "=== Execution completed in $duration seconds ==="

    return $decodedString
}

function Test-BinaryBackupNeeded {
    param([string]$Path, $Patches, [version]$Version)

    $content = [IO.File]::ReadAllText($Path, [Text.Encoding]::GetEncoding(1251))
    $gabo = if ($Version -gt [version]'1.2.73.474') { $Patches.block_gabo2 } else { $Patches.block_gabo }
    foreach ($patch in $Patches.block_update, $Patches.block_slots, $Patches.block_slots_2, $Patches.block_slots_3, $gabo) {
        # A cached regex can retain the entire binary on Windows PowerShell
        if ([regex]::new([string]$patch.add, 'IgnoreCase').IsMatch($content)) { return $false }
    }
    return $true
}

function Initialize-BinaryScanner {
    if (([System.Management.Automation.PSTypeName]'BinaryScannerV5').Type) {
        return
    }

    $csharpCode = @"
using System;
using System.Collections.Generic;

// Bump the type name when the scanner API changes
public static class BinaryScannerV5 {
    public static int FindBytes(byte[] data, byte[] pattern, int start) {
        return FindBytes(data, pattern, start, data == null ? 0 : data.Length);
    }

    public static int FindBytes(byte[] data, byte[] pattern, int start, int length) {
        if (data == null || pattern == null || pattern.Length == 0 || length < pattern.Length) return -1;
        if (start < 0) start = 0;
        int end = (int)Math.Min(data.Length, (long)start + length);
        for (int i = start; i <= end - pattern.Length; i++) {
            if (data[i] != pattern[0]) continue;
            bool matched = true;
            for (int j = 1; j < pattern.Length; j++) {
                if (data[i + j] != pattern[j]) {
                    matched = false;
                    break;
                }
            }
            if (matched) return i;
        }
        return -1;
    }

    public static bool MatchBytes(byte[] data, int offset, byte[] pattern) {
        if (data == null || pattern == null || pattern.Length == 0) return false;
        if (offset < 0 || offset > data.Length - pattern.Length) return false;
        for (int i = 0; i < pattern.Length; i++) {
            if (data[offset + i] != pattern[i]) return false;
        }
        return true;
    }

    public static int FindMaskedBytes(byte[] data, byte[] pattern, byte[] mask, int start, int length) {
        if (data == null || pattern == null || mask == null || pattern.Length == 0 || pattern.Length != mask.Length) return -1;
        if (start < 0) start = 0;
        if (start >= data.Length || length <= 0) return -1;
        int end = (int)Math.Min(data.Length, (long)start + length);
        int limit = end - pattern.Length;
        for (int i = start; i <= limit; i++) {
            bool matched = true;
            for (int j = 0; j < pattern.Length; j++) {
                if (mask[j] != 0 && data[i + j] != pattern[j]) {
                    matched = false;
                    break;
                }
            }
            if (matched) return i;
        }
        return -1;
    }

    public static bool MatchMaskedBytes(byte[] data, int offset, byte[] pattern, byte[] mask) {
        if (data == null || pattern == null || mask == null || pattern.Length == 0 || pattern.Length != mask.Length) return false;
        if (offset < 0 || offset > data.Length - pattern.Length) return false;
        for (int i = 0; i < pattern.Length; i++) {
            if (mask[i] != 0 && data[offset + i] != pattern[i]) return false;
        }
        return true;
    }

    public static List<int> FindXrefArm64(byte[] data, ulong stringRVA, ulong sectionRVA, uint sectionRawPtr, uint sectionSize) {
        List<int> results = new List<int>();
        if (sectionRawPtr >= data.Length) return results;
        int start = (int)sectionRawPtr;
        int length = (int)Math.Min((long)sectionSize, data.Length - start);
        for (int p = start; p <= start + length - 8; p += 4) {
            if ((data[p + 3] & 0x9F) != 0x90 || data[p + 7] != 0x91) continue;
            uint pageLoad = BitConverter.ToUInt32(data, p);
            uint add = BitConverter.ToUInt32(data, p + 4);
            if ((add & 0x00C00000) != 0 || ((add >> 5) & 31) != (pageLoad & 31)) continue;

            long pages = (((pageLoad >> 5) & 0x7FFFF) << 2) | ((pageLoad >> 29) & 3);
            if ((pages & 0x100000) != 0) pages -= 0x200000;
            ulong pcPage = (sectionRVA + (uint)(p - start)) & ~0xFFFUL;
            ulong address = pcPage + (ulong)(pages << 12) + ((add >> 10) & 0xFFF);
            if (address == stringRVA) results.Add(p);
        }
        return results;
    }

    public static int[] FindRipLeaRefs(byte[] bytes, int start, int length, long targetRva, int[] rawPtrs, int[] rawSizes, int[] virtualAddresses) {
        var result = new List<int>();
        if (bytes == null || rawPtrs == null || rawSizes == null || virtualAddresses == null) return result.ToArray();
        if (rawPtrs.Length != rawSizes.Length || rawPtrs.Length != virtualAddresses.Length) return result.ToArray();
        if (start < 0) start = 0;
        int end = (int)Math.Min(bytes.Length, (long)start + length);
        for (int p = start; p + 7 <= end; p++) {
            if ((bytes[p] & 0xF8) != 0x48 || bytes[p + 1] != 0x8D) continue;
            if ((bytes[p + 2] & 0xC7) != 0x05) continue;
            long nextRva = OffsetToRva(p + 7, rawPtrs, rawSizes, virtualAddresses);
            if (nextRva < 0) continue;
            int disp = BitConverter.ToInt32(bytes, p + 3);
            if (nextRva + disp == targetRva) result.Add(p);
        }
        return result.ToArray();
    }

    public static int[] FindCrossfadeGateCallsToRva(byte[] bytes, int start, int length, long targetRva, int[] rawPtrs, int[] rawSizes, int[] virtualAddresses) {
        var result = new List<int>();
        if (bytes == null || rawPtrs == null || rawSizes == null || virtualAddresses == null) return result.ToArray();
        if (rawPtrs.Length != rawSizes.Length || rawPtrs.Length != virtualAddresses.Length) return result.ToArray();
        if (start < 0) start = 0;
        int end = (int)Math.Min(bytes.Length, (long)start + length);
        for (int p = start; p + 6 <= end; p++) {
            if (bytes[p] != 0xE8) continue;
            long nextRva = OffsetToRva(p + 5, rawPtrs, rawSizes, virtualAddresses);
            if (nextRva < 0) continue;
            int disp = BitConverter.ToInt32(bytes, p + 1);
            if (nextRva + disp == targetRva && bytes[p + 5] == 0x88) {
                result.Add(p);
            }
        }
        return result.ToArray();
    }

    public static uint[] FindX64BlockSlotsSequenceEnums(byte[] bytes, int offset, int branchOffset, bool matchTaken) {
        var candidates = new List<uint>(0x3FF);
        for (uint value = 1; value <= 0x3FF; value++) candidates.Add(value);

        long subtracted = 0;
        long? zeroForValue = null;
        while (offset <= branchOffset && offset >= 0 && offset <= bytes.Length - 2) {
            byte opcode = bytes[offset], operand = bytes[offset + 1];
            if ((opcode == 0x83 || opcode == 0x81) && (operand == 0xE9 || operand == 0xF9)) {
                int immediate = opcode == 0x83 ? (sbyte)bytes[offset + 2] : BitConverter.ToInt32(bytes, offset + 2);
                // ECX is the original enum minus all preceding subtractions
                zeroForValue = subtracted + immediate;
                if (operand == 0xE9) subtracted = zeroForValue.Value;
                offset += opcode == 0x83 ? 3 : 6;
                continue;
            }

            bool jumpOnEqual;
            int length;
            if (opcode == 0x74 || opcode == 0x75) {
                jumpOnEqual = opcode == 0x74;
                length = 2;
            } else if (opcode == 0x0F && (operand == 0x84 || operand == 0x85) && offset <= bytes.Length - 6) {
                jumpOnEqual = operand == 0x84;
                length = 6;
            } else break;
            if (!zeroForValue.HasValue) break;

            // Earlier jumps must fall through to reach the requested branch
            bool mustEqual = jumpOnEqual == (offset == branchOffset && matchTaken);
            candidates.RemoveAll(value => (value == zeroForValue.Value) != mustEqual);
            if (offset == branchOffset || candidates.Count == 0) return candidates.ToArray();
            offset += length;
        }
        return Array.Empty<uint>();
    }

    public static long[] FindFunctionRange(byte[] bytes, int runtimeFunctionsRawPtr, int runtimeFunctionsRawSize, long rva, long codeRva, long codeSize) {
        if (bytes == null || runtimeFunctionsRawPtr < 0 || runtimeFunctionsRawSize <= 0 || codeSize <= 0) return Array.Empty<long>();
        long runtimeFunctionsEnd = Math.Min(bytes.Length, (long)runtimeFunctionsRawPtr + runtimeFunctionsRawSize);
        long codeEnd = codeRva + codeSize;
        long bestBegin = -1;
        long bestFinish = -1;
        for (int p = runtimeFunctionsRawPtr; (long)p + 12 <= runtimeFunctionsEnd; p += 12) {
            long begin = BitConverter.ToUInt32(bytes, p);
            long finish = BitConverter.ToUInt32(bytes, p + 4);
            if (begin < codeRva || finish <= begin || finish > codeEnd || rva < begin || rva >= finish) continue;
            if (bestBegin < 0 || begin > bestBegin || (begin == bestBegin && finish < bestFinish)) {
                bestBegin = begin;
                bestFinish = finish;
            }
        }
        return bestBegin < 0 ? Array.Empty<long>() : new long[] { bestBegin, bestFinish };
    }

    public static long[] FindArm64FunctionRange(byte[] bytes, int runtimeFunctionsRawPtr, int runtimeFunctionsRawSize, long rva, long codeRva, long codeSize, int[] rawPtrs, int[] rawSizes, int[] virtualAddresses) {
        if (bytes == null || rawPtrs == null || rawSizes == null || virtualAddresses == null) return Array.Empty<long>();
        if (rawPtrs.Length != rawSizes.Length || rawPtrs.Length != virtualAddresses.Length) return Array.Empty<long>();
        if (runtimeFunctionsRawPtr < 0 || runtimeFunctionsRawSize <= 0 || codeSize <= 0) return Array.Empty<long>();
        long runtimeFunctionsEnd = Math.Min(bytes.Length, (long)runtimeFunctionsRawPtr + runtimeFunctionsRawSize);
        long codeEnd = codeRva + codeSize;
        long bestBegin = -1;
        long bestFinish = -1;
        for (int p = runtimeFunctionsRawPtr; (long)p + 8 <= runtimeFunctionsEnd; p += 8) {
            long begin = BitConverter.ToUInt32(bytes, p);
            // Even a full ARM64 unwind header has only 18 bits for the length in instructions
            if (begin < codeRva || begin > rva || rva - begin >= 0x3FFFF * 4L || begin < bestBegin) continue;
            uint unwind = BitConverter.ToUInt32(bytes, p + 4);
            if (unwind == 0) continue;

            long length;
            uint flag = unwind & 3;
            if (flag == 1 || flag == 2) {
                length = ((unwind >> 2) & 0x7FF) * 4L;
            } else if (flag == 0) {
                int unwindOffset = RvaToOffset(unwind, rawPtrs, rawSizes, virtualAddresses);
                if (unwindOffset < 0 || unwindOffset > bytes.Length - 4) continue;
                uint header = BitConverter.ToUInt32(bytes, unwindOffset);
                if (((header >> 18) & 3) != 0) continue;
                length = (header & 0x3FFFF) * 4L;
            } else {
                continue;
            }

            long finish = begin + length;
            if (finish > codeEnd || rva >= finish) continue;
            if (bestBegin < 0 || begin > bestBegin || (begin == bestBegin && finish < bestFinish)) {
                bestBegin = begin;
                bestFinish = finish;
            }
        }
        return bestBegin < 0 ? Array.Empty<long>() : new long[] { bestBegin, bestFinish };
    }

    public static int FindArm64ListPlayerOwnerPage(byte[] bytes, int start, int addOffset) {
        if (start < 0 || addOffset < start || addOffset > bytes.Length - 4) return -1;
        uint add = BitConverter.ToUInt32(bytes, addOffset);
        uint register = (add >> 5) & 31;
        if ((add & 0xFFC0001F) != 0x91000000 || register < 19 || register > 28) return -1;

        for (int p = addOffset - 4; p >= start; p -= 4) {
            uint word = BitConverter.ToUInt32(bytes, p);
            if ((word & 0xFC000000) == 0x94000000) continue;
            bool isPage = (word & 0x9F000000) == 0x90000000;
            if ((word & 31) == register)
                return isPage && BitConverter.ToUInt32(bytes, p + 4) == add ? p : -1;
            // Calls preserve X19-X28 and the allowed straight-line instructions only write Rd or memory
            uint op = word >> 24;
            if (!isPage && op != 0x18 && op != 0x2A && op != 0x39 && op != 0x52 &&
                op != 0x53 && op != 0x91 && op != 0xAA && op != 0xF9) return -1;
        }
        return -1;
    }

    public static int[] FindArm64BlockSlotsCallers(byte[] bytes, int start, int length, uint enumValue) {
        var result = new List<int>();
        if (bytes == null || length < 12 || enumValue > 0xFFFF) return result.ToArray();
        if (start < 0) start = 0;
        int end = (int)Math.Min(bytes.Length, (long)start + length);
        uint movEnum = 0x52800001 | (enumValue << 5);
        for (int p = start; p <= end - 12; p += 4) {
            if (bytes[p + 11] != 0x52 || BitConverter.ToUInt32(bytes, p + 8) != movEnum) continue;
            if ((bytes[p + 3] & 0xFC) != 0x94) continue;
            if ((BitConverter.ToUInt32(bytes, p + 4) & 0xFFF8001F) == 0x37000000) result.Add(p);
        }
        return result.ToArray();
    }

    private static long OffsetToRva(int offset, int[] rawPtrs, int[] rawSizes, int[] virtualAddresses) {
        for (int i = 0; i < rawPtrs.Length; i++) {
            if (offset >= rawPtrs[i] && offset < rawPtrs[i] + rawSizes[i]) {
                return (long)virtualAddresses[i] + (offset - rawPtrs[i]);
            }
        }
        return -1;
    }

    private static int RvaToOffset(long rva, int[] rawPtrs, int[] rawSizes, int[] virtualAddresses) {
        for (int i = 0; i < rawPtrs.Length; i++) {
            long relative = rva - virtualAddresses[i];
            if (relative >= 0 && relative < rawSizes[i]) {
                return rawPtrs[i] + (int)relative;
            }
        }
        return -1;
    }
}
"@

    try {
        Add-Type -TypeDefinition $csharpCode -ErrorAction Stop
    }
    catch {
        $compilerError = $_.Exception.Message -split '\r?\n' | Select-Object -First 1
        throw "BinaryScanner initialization failed: $compilerError"
    }

    if (-not ([System.Management.Automation.PSTypeName]'BinaryScannerV5').Type) {
        throw "BinaryScanner initialization failed: Type was not loaded"
    }
}

function Convert-HexStringToBytes {
    param([string]$HexString)

    return [byte[]]($HexString -split '\s+' | Where-Object { $_ } | ForEach-Object { [Convert]::ToByte($_, 16) })
}

function Read-PEUInt16([byte[]]$Bytes, [int]$Offset) { [BitConverter]::ToUInt16($Bytes, $Offset) }
function Read-PEUInt32([byte[]]$Bytes, [int]$Offset) { [BitConverter]::ToUInt32($Bytes, $Offset) }
function Read-PEUInt64([byte[]]$Bytes, [int]$Offset) { [BitConverter]::ToUInt64($Bytes, $Offset) }

function Get-PEArchitectureOffsets {
    param([UInt16]$MachineType)

    $result = @{ Architecture = $null; DataDirectoryOffset = $null }
    switch ($MachineType) {
        0x8664 { $result.Architecture = 'x64'; $result.DataDirectoryOffset = 112 }
        0xAA64 { $result.Architecture = 'ARM64'; $result.DataDirectoryOffset = 112 }
        0x014c { $result.Architecture = 'x86'; $result.DataDirectoryOffset = 96 }
        default { $result.Architecture = 'Unknown'; $result.DataDirectoryOffset = $null }
    }
    $result.MachineType = $MachineType
    return $result
}

function Get-PEFileInfo {
    param([byte[]]$Bytes)

    $peHeaderOffset = [int](Read-PEUInt32 $Bytes 0x3C)
    if ($Bytes[$peHeaderOffset] -ne 0x50 -or $Bytes[$peHeaderOffset + 1] -ne 0x45) {
        throw 'Invalid PE file'
    }

    $fileHeaderOffset = $peHeaderOffset + 4
    $optionalHeaderOffset = $fileHeaderOffset + 20
    $machineType = Read-PEUInt16 $Bytes $fileHeaderOffset
    $archInfo = Get-PEArchitectureOffsets -MachineType $machineType
    $optionalHeaderMagic = Read-PEUInt16 $Bytes $optionalHeaderOffset

    if ($optionalHeaderMagic -eq 0x20b) {
        $imageBase = [int64](Read-PEUInt64 $Bytes ($optionalHeaderOffset + 24))
    }
    elseif ($optionalHeaderMagic -eq 0x10b) {
        $imageBase = [int64](Read-PEUInt32 $Bytes ($optionalHeaderOffset + 28))
    }
    else {
        throw 'Unsupported optional header format'
    }

    $numberOfSections = [int](Read-PEUInt16 $Bytes ($fileHeaderOffset + 2))
    $optionalHeaderSize = [int](Read-PEUInt16 $Bytes ($fileHeaderOffset + 16))
    $sectionTableStart = $optionalHeaderOffset + $optionalHeaderSize
    $exceptionDirectoryRva = [int64]0
    $exceptionDirectorySize = [int64]0
    if ($null -ne $archInfo.DataDirectoryOffset -and ($archInfo.DataDirectoryOffset + 32) -le $optionalHeaderSize) {
        $dataDirectoryStart = $optionalHeaderOffset + $archInfo.DataDirectoryOffset
        $exceptionDirectoryRva = [int64](Read-PEUInt32 $Bytes ($dataDirectoryStart + 24))
        $exceptionDirectorySize = [int64](Read-PEUInt32 $Bytes ($dataDirectoryStart + 28))
    }
    $sections = @()
    $codeSection = $null

    for ($i = 0; $i -lt $numberOfSections; $i++) {
        $sectionOffset = $sectionTableStart + ($i * 40)
        $nameBytes = $Bytes[$sectionOffset..($sectionOffset + 7)]
        $name = ([Text.Encoding]::ASCII.GetString($nameBytes) -replace "`0.*$", '')
        $characteristics = Read-PEUInt32 $Bytes ($sectionOffset + 36)
        $section = [PSCustomObject]@{
            Name           = $name
            VirtualSize    = [int64](Read-PEUInt32 $Bytes ($sectionOffset + 8))
            VirtualAddress = [int64](Read-PEUInt32 $Bytes ($sectionOffset + 12))
            RawSize        = [int64](Read-PEUInt32 $Bytes ($sectionOffset + 16))
            RawPtr         = [int64](Read-PEUInt32 $Bytes ($sectionOffset + 20))
            Characteristics = $characteristics
        }
        $sections += $section
        if (($characteristics -band 0x20) -ne 0 -and $null -eq $codeSection) {
            $codeSection = $section
        }
    }

    $exceptionTable = $null
    foreach ($section in $sections) {
        $sectionSpan = [Math]::Max([int64]$section.VirtualSize, [int64]$section.RawSize)
        if ($exceptionDirectoryRva -lt $section.VirtualAddress -or
            $exceptionDirectoryRva -ge ($section.VirtualAddress + $sectionSpan)) {
            continue
        }

        $relativeOffset = $exceptionDirectoryRva - $section.VirtualAddress
        if ($relativeOffset -lt 0 -or
            ($relativeOffset + $exceptionDirectorySize) -gt $section.RawSize -or
            ($section.RawPtr + $relativeOffset + $exceptionDirectorySize) -gt $Bytes.Length) {
            break
        }
        $exceptionTable = [PSCustomObject]@{
            Rva     = $exceptionDirectoryRva
            RawPtr  = [int64]$section.RawPtr + $relativeOffset
            RawSize = $exceptionDirectorySize
        }
        break
    }

    return [PSCustomObject]@{
        PeHeaderOffset      = $peHeaderOffset
        FileHeaderOffset    = $fileHeaderOffset
        OptionalHeaderOffset = $optionalHeaderOffset
        MachineType         = $machineType
        Architecture        = $archInfo.Architecture
        DataDirectoryOffset = $archInfo.DataDirectoryOffset
        ImageBase           = $imageBase
        Sections            = $sections
        CodeSection         = $codeSection
        ExceptionTable      = $exceptionTable
    }
}

function Get-PERvaFromOffset {
    param(
        [object[]]$Sections,
        [int64]$Offset
    )

    foreach ($section in $Sections) {
        if ($Offset -ge $section.RawPtr -and $Offset -lt ($section.RawPtr + $section.RawSize)) {
            return [int64]$section.VirtualAddress + ($Offset - $section.RawPtr)
        }
    }
    return $null
}

function Get-PEOffsetFromRva {
    param(
        [object[]]$Sections,
        [int64]$Rva
    )

    foreach ($section in $Sections) {
        $sectionSpan = [Math]::Max([int64]$section.VirtualSize, [int64]$section.RawSize)
        if ($Rva -lt $section.VirtualAddress -or $Rva -ge ($section.VirtualAddress + $sectionSpan)) {
            continue
        }

        $relativeOffset = $Rva - $section.VirtualAddress
        if ($relativeOffset -ge $section.RawSize) {
            return $null
        }
        return [int64]$section.RawPtr + $relativeOffset
    }
    return $null
}

function Get-BinaryPatchContext {
    param(
        [object]$PeInfo
    )

    $text = $PeInfo.CodeSection
    $runtimeFunctions = $PeInfo.ExceptionTable
    if (-not $text -or -not $runtimeFunctions) {
        throw 'Required PE code or exception data was not found'
    }
    $runtimeFunctionSize = if ($PeInfo.Architecture -eq 'ARM64') { 8 } else { 12 }
    if ($runtimeFunctions.RawSize -lt $runtimeFunctionSize -or
        ($runtimeFunctions.RawSize % $runtimeFunctionSize) -ne 0) {
        throw 'PE exception data size is invalid'
    }

    return [PSCustomObject]@{
        Text             = $text
        RuntimeFunctions = $runtimeFunctions
        RawPtrs          = [int[]]($PeInfo.Sections | ForEach-Object { [int]$_.RawPtr })
        RawSizes         = [int[]]($PeInfo.Sections | ForEach-Object { [int]$_.RawSize })
        VirtualAddresses = [int[]]($PeInfo.Sections | ForEach-Object { [int]$_.VirtualAddress })
    }
}

function Get-UniqueBinaryAnchor {
    param(
        [byte[]]$Bytes,
        [object]$PeInfo,
        [string]$Text,
        [switch]$NullTerminated
    )

    $anchorText = if ($NullTerminated) { "$Text`0" } else { $Text }
    $anchor = [Text.Encoding]::ASCII.GetBytes($anchorText)
    $anchorOffset = [BinaryScannerV5]::FindBytes($Bytes, $anchor, 0)
    if ($anchorOffset -lt 0 -or [BinaryScannerV5]::FindBytes($Bytes, $anchor, $anchorOffset + 1) -ge 0) {
        throw "$Text anchor was not found uniquely"
    }

    $anchorRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $anchorOffset
    if ($null -eq $anchorRva) {
        throw "$Text anchor RVA was not found"
    }

    return [PSCustomObject]@{
        Offset = [int64]$anchorOffset
        Rva    = [int64]$anchorRva
    }
}

function Read-Arm64Instruction {
    param(
        [byte[]]$Bytes,
        [int64]$Offset,
        [int]$Count = 1
    )

    if ($Offset -lt 0 -or $Count -lt 1 -or $Offset + 4L * $Count -gt $Bytes.Length -or ($Offset % 4) -ne 0) {
        throw 'ARM64 instruction is outside the file or unaligned'
    }
    if ($Count -eq 1) { return [BitConverter]::ToUInt32($Bytes, [int]$Offset) }
    $words = [uint32[]]::new($Count)
    [Buffer]::BlockCopy($Bytes, [int]$Offset, $words, 0, 4 * $Count)
    return $words
}

function ConvertFrom-Arm64SignedImmediate {
    param(
        [int64]$Value,
        [int]$Bits
    )

    $sign = [int64]1 -shl ($Bits - 1)
    if (($Value -band $sign) -ne 0) {
        return $Value - ([int64]1 -shl $Bits)
    }
    return $Value
}

function Get-Arm64AdrTargetRva {
    param(
        [uint32]$Instruction,
        [int64]$InstructionRva
    )

    if (($Instruction -band [uint32]0x9F000000L) -ne [uint32]0x10000000) {
        throw 'Expected ARM64 ADR instruction'
    }
    $immediate = [int64]((($Instruction -shr 5) -band 0x7FFFF) -shl 2) -bor
        [int64](($Instruction -shr 29) -band 3)
    return $InstructionRva + (ConvertFrom-Arm64SignedImmediate -Value $immediate -Bits 21)
}

function Get-Arm64BranchTargetRva {
    param(
        [uint32]$Instruction,
        [int64]$InstructionRva,
        [ValidateSet('B', 'BL', 'TbnzW0Bit0')]
        [string]$Kind
    )

    switch ($Kind) {
        'B' {
            if (($Instruction -band [uint32]0xFC000000L) -ne [uint32]0x14000000) {
                throw 'Expected ARM64 B instruction'
            }
            $immediate = ConvertFrom-Arm64SignedImmediate -Value ([int64]($Instruction -band 0x03FFFFFF)) -Bits 26
        }
        'BL' {
            if (($Instruction -band [uint32]0xFC000000L) -ne [uint32]0x94000000L) {
                throw 'Expected ARM64 BL instruction'
            }
            $immediate = ConvertFrom-Arm64SignedImmediate -Value ([int64]($Instruction -band 0x03FFFFFF)) -Bits 26
        }
        'TbnzW0Bit0' {
            if (($Instruction -band [uint32]0xFFF8001FL) -ne [uint32]0x37000000) {
                throw 'Expected ARM64 TBNZ w0, #0 instruction'
            }
            $immediate = ConvertFrom-Arm64SignedImmediate -Value ([int64](($Instruction -shr 5) -band 0x3FFF)) -Bits 14
        }
    }
    return $InstructionRva + ($immediate -shl 2)
}

function Get-Arm64CbzW8TargetRva {
    param(
        [uint32]$Instruction,
        [int64]$InstructionRva
    )

    if (($Instruction -band [uint32]0xFF00001FL) -ne [uint32]0x34000008) {
        throw 'Expected ARM64 CBZ w8 instruction'
    }
    $immediate = ConvertFrom-Arm64SignedImmediate -Value ([int64](($Instruction -shr 5) -band 0x7FFFF)) -Bits 19
    return $InstructionRva + ($immediate -shl 2)
}

function New-Arm64BranchBytes {
    param(
        [int64]$InstructionRva,
        [int64]$TargetRva,
        [switch]$Link
    )

    $displacement = $TargetRva - $InstructionRva
    if (($displacement % 4) -ne 0 -or $displacement -lt -0x8000000 -or $displacement -gt 0x7FFFFFC) {
        throw 'ARM64 branch target is out of range or unaligned'
    }
    $immediate = ([int64]($displacement / 4)) -band 0x03FFFFFF
    $opcode = if ($Link) { 0x94000000L } else { 0x14000000L }
    return [BitConverter]::GetBytes([uint32]($opcode -bor $immediate))
}

function Get-BinaryPatchFunctionRange {
    param(
        [byte[]]$Bytes,
        [object]$PeInfo,
        [object]$Context,
        [int64]$Rva
    )

    if ($PeInfo.Architecture -eq 'x64') {
        return , ([BinaryScannerV5]::FindFunctionRange(
            $Bytes,
            [int]$Context.RuntimeFunctions.RawPtr,
            [int]$Context.RuntimeFunctions.RawSize,
            $Rva,
            [int64]$Context.Text.VirtualAddress,
            [Math]::Max([int64]$Context.Text.VirtualSize, [int64]$Context.Text.RawSize)
        ))
    }
    if ($PeInfo.Architecture -eq 'ARM64') {
        return , ([BinaryScannerV5]::FindArm64FunctionRange(
            $Bytes,
            [int]$Context.RuntimeFunctions.RawPtr,
            [int]$Context.RuntimeFunctions.RawSize,
            $Rva,
            [int64]$Context.Text.VirtualAddress,
            [Math]::Max([int64]$Context.Text.VirtualSize, [int64]$Context.Text.RawSize),
            $Context.RawPtrs,
            $Context.RawSizes,
            $Context.VirtualAddresses
        ))
    }
    return , ([long[]]@())
}

function Find-ResetDllSignBinaryPatchLocation {
    param(
        [byte[]]$Bytes,
        [object]$PeInfo
    )

    $context = Get-BinaryPatchContext -PeInfo $PeInfo
    $anchor = Get-UniqueBinaryAnchor `
        -Bytes $Bytes `
        -PeInfo $PeInfo `
        -Text 'Check failed: sep_pos != std::wstring::npos.'

    switch ($PeInfo.Architecture) {
        'x64' {
            $anchorRefs = @([BinaryScannerV5]::FindRipLeaRefs(
                $Bytes,
                [int]$context.Text.RawPtr,
                [int]$context.Text.RawSize,
                [int64]$anchor.Rva,
                $context.RawPtrs,
                $context.RawSizes,
                $context.VirtualAddresses
            ) | Select-Object -Unique)
            $patchedBytes = Convert-HexStringToBytes 'B8 01 00 00 00 C3'
        }
        'ARM64' {
            $anchorRefs = @([BinaryScannerV5]::FindXrefArm64(
                $Bytes,
                [uint64]$anchor.Rva,
                [uint64]$context.Text.VirtualAddress,
                [uint32]$context.Text.RawPtr,
                [uint32]$context.Text.RawSize
            ) | Select-Object -Unique)
            $patchedBytes = Convert-HexStringToBytes '20 00 80 52 C0 03 5F D6'
        }
        default {
            throw "Architecture $($PeInfo.Architecture) is not supported for reset_dll_sign patch"
        }
    }
    if ($anchorRefs.Count -eq 0) {
        throw 'reset_dll_sign code reference was not found'
    }

    $functions = @{}
    foreach ($anchorRef in $anchorRefs) {
        $anchorRefRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $anchorRef
        if ($null -eq $anchorRefRva) { continue }
        $range = Get-BinaryPatchFunctionRange -Bytes $Bytes -PeInfo $PeInfo -Context $context -Rva $anchorRefRva
        if ($range.Length -ne 2) { continue }
        $functions['{0:X}' -f [int64]$range[0]] = [PSCustomObject]@{
            StartRva = [int64]$range[0]
            EndRva   = [int64]$range[1]
        }
    }
    if ($functions.Count -ne 1) {
        throw "Expected one reset_dll_sign function, found $($functions.Count)"
    }

    $function = @($functions.Values)[0]
    $patchOffset = Get-PEOffsetFromRva -Sections $PeInfo.Sections -Rva $function.StartRva
    if ($null -eq $patchOffset -or
        ($function.EndRva - $function.StartRva) -lt $patchedBytes.Length -or
        $patchOffset + $patchedBytes.Length -gt $Bytes.Length) {
        throw 'reset_dll_sign patch range is invalid'
    }
    $patchOffset = [int64]$patchOffset

    if ([BinaryScannerV5]::MatchBytes($Bytes, [int]$patchOffset, $patchedBytes)) {
        $state = 'Patched'
        $originalBytes = $null
    }
    else {
        if ($PeInfo.Architecture -eq 'ARM64') {
            $prologue = Read-Arm64Instruction -Bytes $Bytes -Offset $patchOffset
            if (($prologue -band [uint32]0xFF00FFFFL) -ne [uint32]0xA9007BFDL) {
                throw 'Unexpected ARM64 reset_dll_sign function prologue'
            }
        }
        else {
            $firstByte = [int]$Bytes[$patchOffset]
            if ($firstByte -ne 0x48 -and $firstByte -ne 0x40 -and $firstByte -ne 0x55 -and
                ($firstByte -lt 0x53 -or $firstByte -gt 0x57)) {
                throw 'Unexpected x64 reset_dll_sign function prologue'
            }
        }
        $originalBytes = [byte[]]$Bytes[$patchOffset..($patchOffset + $patchedBytes.Length - 1)]
        $state = 'Original'
    }

    return [PSCustomObject]@{
        Architecture  = $PeInfo.Architecture
        FunctionRva   = $function.StartRva
        PatchOffset   = $patchOffset
        OriginalBytes = $originalBytes
        PatchedBytes  = $patchedBytes
        State         = $state
        AnchorRefCount = $anchorRefs.Count
    }
}

function Reset-Dll-Sign {
    [CmdletBinding()]
    param (
        [string]$FilePath
    )

    $result = Invoke-VerifiedBinaryPatch `
        -FilePath $FilePath `
        -PatchName 'reset_dll_sign' `
        -Locator {
            param([byte[]]$Bytes, [object]$PeInfo)
            Find-ResetDllSignBinaryPatchLocation -Bytes $Bytes -PeInfo $PeInfo
        } `
        -DescribeLocation {
            param([object]$Location)
            Write-Verbose ("reset_dll_sign {0} function RVA 0x{1:X}, references {2}" -f
                $Location.Architecture, $Location.FunctionRva, $Location.AnchorRefCount)
        }
    if (-not $result) {
        Stop-Script
    }
}

function Read-X64SignedByte {
    param(
        [byte[]]$Bytes,
        [int]$Offset
    )

    if ($Offset -lt 0 -or $Offset -ge $Bytes.Length) {
        throw 'Signed byte is outside the file'
    }

    $value = [int]$Bytes[$Offset]
    if ($value -ge 0x80) {
        return $value - 0x100
    }
    return $value
}

function Read-X64RelativeBranch {
    param(
        [byte[]]$Bytes,
        [int]$Offset,
        [ValidateSet('Je', 'Jne', 'Jmp')]
        [string]$Kind,
        [int]$Limit
    )

    switch ($Kind) {
        'Je' { $shortOpcode = 0x74; $nearOpcode = 0x84 }
        'Jne' { $shortOpcode = 0x75; $nearOpcode = 0x85 }
        'Jmp' { $shortOpcode = 0xEB; $nearOpcode = $null }
    }

    if ($Offset -ge 0 -and ($Offset + 2) -le $Limit -and $Bytes[$Offset] -eq $shortOpcode) {
        $nextOffset = $Offset + 2
        $displacement = Read-X64SignedByte -Bytes $Bytes -Offset ($Offset + 1)
    }
    elseif ($null -ne $nearOpcode -and $Offset -ge 0 -and ($Offset + 6) -le $Limit -and
        $Bytes[$Offset] -eq 0x0F -and $Bytes[$Offset + 1] -eq $nearOpcode) {
        $nextOffset = $Offset + 6
        $displacement = [BitConverter]::ToInt32($Bytes, $Offset + 2)
    }
    elseif ($Kind -eq 'Jmp' -and $Offset -ge 0 -and ($Offset + 5) -le $Limit -and $Bytes[$Offset] -eq 0xE9) {
        $nextOffset = $Offset + 5
        $displacement = [BitConverter]::ToInt32($Bytes, $Offset + 1)
    }
    else {
        throw "Expected $Kind branch"
    }

    return [PSCustomObject]@{
        NextOffset   = [int]$nextOffset
        TargetOffset = [int64]$nextOffset + [int64]$displacement
    }
}

function Read-X64BlockSlotsField {
    param(
        [byte[]]$Bytes,
        [int]$Offset,
        [ValidateSet('CmpRcxBl', 'MovAlRcx', 'CmpRdiBl')]
        [string]$Kind
    )

    switch ($Kind) {
        'CmpRcxBl' { $disp8 = Convert-HexStringToBytes '38 59'; $disp32 = Convert-HexStringToBytes '38 99' }
        'MovAlRcx' { $disp8 = Convert-HexStringToBytes '8A 41'; $disp32 = Convert-HexStringToBytes '8A 81' }
        'CmpRdiBl' { $disp8 = Convert-HexStringToBytes '38 5F'; $disp32 = Convert-HexStringToBytes '38 9F' }
    }

    if ([BinaryScannerV5]::MatchBytes($Bytes, $Offset, $disp8) -and ($Offset + 3) -le $Bytes.Length) {
        return [PSCustomObject]@{
            Value      = [int64](Read-X64SignedByte -Bytes $Bytes -Offset ($Offset + 2))
            NextOffset = $Offset + 3
        }
    }
    if ([BinaryScannerV5]::MatchBytes($Bytes, $Offset, $disp32) -and ($Offset + 6) -le $Bytes.Length) {
        return [PSCustomObject]@{
            Value      = [int64][BitConverter]::ToInt32($Bytes, $Offset + 2)
            NextOffset = $Offset + 6
        }
    }

    throw "Unexpected block_slots field instruction"
}

function Get-X64BlockSlotsMapperEnumValue {
    param(
        [byte[]]$Bytes,
        [object]$PeInfo,
        [int64]$MapperStartRva,
        [int64]$MapperEndRva,
        [int[]]$AnchorRefs
    )

    $mapperOffset = Get-PEOffsetFromRva -Sections $PeInfo.Sections -Rva $MapperStartRva
    if ($null -eq $mapperOffset) {
        throw 'slot_is_disabled mapper offset was not found'
    }

    $mapperOffset = [int]$mapperOffset
    $mapperEndOffset = [int64]$mapperOffset + ($MapperEndRva - $MapperStartRva)
    if ($mapperEndOffset -le $mapperOffset -or $mapperEndOffset -gt $Bytes.Length) {
        throw 'slot_is_disabled mapper range is invalid'
    }

    $stringCases = @(
        [PSCustomObject]@{
            PrefixLength = 20
            Pattern      = Convert-HexStringToBytes '0F 57 C0 0F 11 02 48 89 7A 10 48 89 7A 18 41 B8 10 00 00 00 48 8D 15 00 00 00 00'
            Mask         = Convert-HexStringToBytes 'FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF 00 00 00 00'
            DispatchMode = 'Target'
        },
        [PSCustomObject]@{
            PrefixLength = 18
            Pattern      = Convert-HexStringToBytes '0F 57 C0 0F 11 02 48 89 7A 10 48 89 7A 18 44 8D 41 0F 48 8D 15 00 00 00 00'
            Mask         = Convert-HexStringToBytes 'FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF 00 00 00 00'
            DispatchMode = 'Fallthrough'
        }
    )
    $movEcxR8d = Convert-HexStringToBytes '41 8B C8'
    $cmpR8d8 = Convert-HexStringToBytes '41 83 F8'
    $cmpR8d32 = Convert-HexStringToBytes '41 81 F8'
    $enumValues = @{}

    foreach ($anchorRef in $AnchorRefs) {
        if (([int64]$anchorRef + 7) -gt $mapperEndOffset) {
            continue
        }

        foreach ($stringCase in $stringCases) {
            $caseOffset = [int]$anchorRef - $stringCase.PrefixLength
            if ($caseOffset -lt $mapperOffset -or
                -not [BinaryScannerV5]::MatchMaskedBytes($Bytes, $caseOffset, $stringCase.Pattern, $stringCase.Mask)) {
                continue
            }

            $dispatches = @()
            if ($stringCase.DispatchMode -eq 'Target') {
                for ($branchOffset = $mapperOffset; $branchOffset -lt $caseOffset; $branchOffset++) {
                    if (($Bytes[$branchOffset] -eq 0x74 -or $Bytes[$branchOffset] -eq 0x75) -and
                        ($branchOffset + 2) -le $mapperEndOffset) {
                        $branchOnEqual = ($Bytes[$branchOffset] -eq 0x74)
                        $branchTarget = [int64]$branchOffset + 2 +
                            (Read-X64SignedByte -Bytes $Bytes -Offset ($branchOffset + 1))
                    }
                    elseif ($Bytes[$branchOffset] -eq 0x0F -and ($branchOffset + 6) -le $mapperEndOffset -and
                        ($Bytes[$branchOffset + 1] -eq 0x84 -or $Bytes[$branchOffset + 1] -eq 0x85)) {
                        $branchOnEqual = ($Bytes[$branchOffset + 1] -eq 0x84)
                        $branchTarget = [int64]$branchOffset + 6 + [BitConverter]::ToInt32($Bytes, $branchOffset + 2)
                    }
                    else {
                        continue
                    }

                    if ($branchTarget -eq $caseOffset) {
                        $dispatches += [PSCustomObject]@{
                            Offset        = $branchOffset
                            BranchOnEqual = $branchOnEqual
                            MatchTaken    = $true
                        }
                    }
                }
            }
            else {
                if ($caseOffset -ge ($mapperOffset + 6) -and $Bytes[$caseOffset - 6] -eq 0x0F -and
                    ($Bytes[$caseOffset - 5] -eq 0x84 -or $Bytes[$caseOffset - 5] -eq 0x85)) {
                    $branchOffset = $caseOffset - 6
                    $branchOnEqual = ($Bytes[$caseOffset - 5] -eq 0x84)
                    $branchTarget = [int64]$caseOffset + [BitConverter]::ToInt32($Bytes, $caseOffset - 4)
                }
                elseif ($caseOffset -ge ($mapperOffset + 2) -and
                    ($Bytes[$caseOffset - 2] -eq 0x74 -or $Bytes[$caseOffset - 2] -eq 0x75)) {
                    $branchOffset = $caseOffset - 2
                    $branchOnEqual = ($Bytes[$caseOffset - 2] -eq 0x74)
                    $branchTarget = [int64]$caseOffset +
                        (Read-X64SignedByte -Bytes $Bytes -Offset ($caseOffset - 1))
                }
                else {
                    continue
                }

                if ($branchTarget -lt $mapperOffset -or $branchTarget -ge $mapperEndOffset -or $branchTarget -eq $caseOffset) {
                    continue
                }
                $dispatches += [PSCustomObject]@{
                    Offset        = $branchOffset
                    BranchOnEqual = $branchOnEqual
                    MatchTaken    = $false
                }
            }

            foreach ($dispatch in $dispatches) {
                $branchOffset = [int]$dispatch.Offset
                $selectsEquality = ($dispatch.BranchOnEqual -eq $dispatch.MatchTaken)
                if ($selectsEquality -and $branchOffset -ge ($mapperOffset + 4) -and
                    [BinaryScannerV5]::MatchBytes($Bytes, $branchOffset - 4, $cmpR8d8)) {
                    $enumValue = [int64](Read-X64SignedByte -Bytes $Bytes -Offset ($branchOffset - 1))
                    if ($enumValue -gt 0 -and $enumValue -le 0x3FF) {
                        $enumValues['{0:X}' -f $enumValue] = [uint32]$enumValue
                    }
                }
                if ($selectsEquality -and $branchOffset -ge ($mapperOffset + 7) -and
                    [BinaryScannerV5]::MatchBytes($Bytes, $branchOffset - 7, $cmpR8d32)) {
                    $enumValue = [BitConverter]::ToUInt32($Bytes, $branchOffset - 4)
                    if ($enumValue -gt 0 -and $enumValue -le 0x3FF) {
                        $enumValues['{0:X}' -f $enumValue] = $enumValue
                    }
                }

                $sequenceStart = [Math]::Max($mapperOffset, $branchOffset - 0x100)
                for ($candidateOffset = $sequenceStart; $candidateOffset -lt $branchOffset; $candidateOffset++) {
                    if (-not [BinaryScannerV5]::MatchBytes($Bytes, $candidateOffset, $movEcxR8d)) {
                        continue
                    }
                    $sequenceEnums = [BinaryScannerV5]::FindX64BlockSlotsSequenceEnums(
                        $Bytes, ($candidateOffset + $movEcxR8d.Length), $branchOffset, $dispatch.MatchTaken)
                    foreach ($enumValue in $sequenceEnums) {
                        $enumValues['{0:X}' -f [uint32]$enumValue] = [uint32]$enumValue
                    }
                }
            }
        }
    }

    if ($enumValues.Count -ne 1) {
        throw "Expected one slot_is_disabled enum value, found $($enumValues.Count)"
    }
    return [uint32](@($enumValues.Values)[0])
}

function Get-X64BlockSlotsPredicateInfo {
    param(
        [byte[]]$Bytes,
        [object]$PeInfo,
        [object]$TextSection,
        [object]$RuntimeFunctions,
        [int64]$TargetRva
    )

    try {
        $runtimeRange = [BinaryScannerV5]::FindFunctionRange(
            $Bytes,
            [int]$RuntimeFunctions.RawPtr,
            [int]$RuntimeFunctions.RawSize,
            $TargetRva,
            [int64]$TextSection.VirtualAddress,
            [Math]::Max([int64]$TextSection.VirtualSize, [int64]$TextSection.RawSize)
        )
        if ($runtimeRange.Length -ne 2 -or [int64]$runtimeRange[0] -ne $TargetRva) {
            return $null
        }

        $functionSize = [int64]$runtimeRange[1] - [int64]$runtimeRange[0]
        if ($functionSize -lt 0x20 -or $functionSize -gt 0x100) {
            return $null
        }

        $functionOffset = Get-PEOffsetFromRva -Sections $PeInfo.Sections -Rva $TargetRva
        if ($null -eq $functionOffset) {
            return $null
        }

        $functionOffset = [int64]$functionOffset
        $functionEndOffset = $functionOffset + $functionSize
        $textStart = [int64]$TextSection.RawPtr
        $textEnd = $textStart + [int64]$TextSection.RawSize
        if ($functionOffset -lt $textStart -or $functionEndOffset -gt $textEnd -or $functionEndOffset -gt $Bytes.Length) {
            return $null
        }

        $codeOffset = [int]$functionOffset
        $endbr64 = Convert-HexStringToBytes 'F3 0F 1E FA'
        if ([BinaryScannerV5]::MatchBytes($Bytes, $codeOffset, $endbr64)) {
            $codeOffset += $endbr64.Length
        }

        # The compact predicate keeps the object in RBX and returns false through AL
        if ($functionEndOffset - $codeOffset -eq 0x3A) {
            $code = [BitConverter]::ToString($Bytes, $codeOffset, 0x3A).Replace('-', '')
            $pattern = '(?x)^4053 4883EC20 80B9D900000000 (488BD9|EB2390) 7408 8A81D8000000 EB1A ' +
                '80797800 7412 E8.{8} 84C0 7505 384370 7404 B001 EB02 32C0 4883C420 5B C3$'
            if ($code -cmatch $pattern) {
                $helper = $codeOffset + 0x25 + [BitConverter]::ToInt32($Bytes, $codeOffset + 0x21)
                if ($helper -lt $textStart -or $helper -ge $textEnd) { return $null }
                return [PSCustomObject]@{
                    PredicateRva = $TargetRva
                    FunctionOffset = $functionOffset
                    FunctionEnd = $functionEndOffset
                    PatchOffset = $codeOffset + 0x0D
                    ReturnOffset = $codeOffset + 0x32
                    OriginalBytes = Convert-HexStringToBytes '48 8B D9'
                    PatchedBytes = Convert-HexStringToBytes 'EB 23 90'
                    State = if ($Matches[1] -eq '488BD9') { 'Original' } else { 'Patched' }
                }
            }
        }

        $prologue = Convert-HexStringToBytes '48 89 5C 24 00 57 48 83 EC 00 32 DB'
        $prologueMask = Convert-HexStringToBytes 'FF FF FF FF 00 FF FF FF FF 00 FF FF'
        if (-not [BinaryScannerV5]::MatchMaskedBytes($Bytes, $codeOffset, $prologue, $prologueMask)) {
            return $null
        }

        $saveDisplacement = [int]$Bytes[$codeOffset + 4]
        $stackFrame = [int]$Bytes[$codeOffset + 9]
        if ($stackFrame -le 0) {
            return $null
        }

        $patchOffset = $codeOffset + $prologue.Length
        $originalPatch = Convert-HexStringToBytes '48 8B F9'
        if ([BinaryScannerV5]::MatchBytes($Bytes, $patchOffset, $originalPatch)) {
            $state = 'Original'
        }
        elseif (($patchOffset + 3) -le $functionEndOffset -and $Bytes[$patchOffset] -eq 0xEB -and $Bytes[$patchOffset + 2] -eq 0x90) {
            $state = 'Patched'
        }
        else {
            return $null
        }

        $cursor = $patchOffset + 3
        $flagField = Read-X64BlockSlotsField -Bytes $Bytes -Offset $cursor -Kind CmpRcxBl
        $cursor = $flagField.NextOffset
        $toGate = Read-X64RelativeBranch -Bytes $Bytes -Offset $cursor -Kind Je -Limit ([int]$functionEndOffset)
        $cursor = $toGate.NextOffset
        $valueField = Read-X64BlockSlotsField -Bytes $Bytes -Offset $cursor -Kind MovAlRcx
        $cursor = $valueField.NextOffset
        $toEpilogue = Read-X64RelativeBranch -Bytes $Bytes -Offset $cursor -Kind Jmp -Limit ([int]$functionEndOffset)
        $cursor = $toEpilogue.NextOffset

        if ($toGate.TargetOffset -ne $cursor) {
            return $null
        }

        $gateField = Read-X64BlockSlotsField -Bytes $Bytes -Offset $cursor -Kind CmpRcxBl
        $cursor = $gateField.NextOffset
        $gateToFalse = Read-X64RelativeBranch -Bytes $Bytes -Offset $cursor -Kind Je -Limit ([int]$functionEndOffset)
        $cursor = $gateToFalse.NextOffset

        if (($cursor + 5) -gt $functionEndOffset -or $Bytes[$cursor] -ne 0xE8) {
            return $null
        }
        $helperCallRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $cursor
        if ($null -eq $helperCallRva) {
            return $null
        }
        $helperTargetRva = [int64]$helperCallRva + 5 + [BitConverter]::ToInt32($Bytes, $cursor + 1)
        $textRvaEnd = [int64]$TextSection.VirtualAddress + [Math]::Max([int64]$TextSection.VirtualSize, [int64]$TextSection.RawSize)
        if ($helperTargetRva -lt [int64]$TextSection.VirtualAddress -or $helperTargetRva -ge $textRvaEnd) {
            return $null
        }
        $cursor += 5

        $testAl = Convert-HexStringToBytes '84 C0'
        if (-not [BinaryScannerV5]::MatchBytes($Bytes, $cursor, $testAl)) {
            return $null
        }
        $cursor += $testAl.Length
        $helperToTrue = Read-X64RelativeBranch -Bytes $Bytes -Offset $cursor -Kind Jne -Limit ([int]$functionEndOffset)
        $cursor = $helperToTrue.NextOffset

        $fallbackField = Read-X64BlockSlotsField -Bytes $Bytes -Offset $cursor -Kind CmpRdiBl
        $cursor = $fallbackField.NextOffset
        $fallbackToFalse = Read-X64RelativeBranch -Bytes $Bytes -Offset $cursor -Kind Je -Limit ([int]$functionEndOffset)
        $cursor = $fallbackToFalse.NextOffset

        $setTrueOffset = $cursor
        if ($helperToTrue.TargetOffset -ne $setTrueOffset -or
            -not [BinaryScannerV5]::MatchBytes($Bytes, $setTrueOffset, (Convert-HexStringToBytes 'B3 01'))) {
            return $null
        }
        $cursor += 2

        $returnFalseOffset = $cursor
        if ($gateToFalse.TargetOffset -ne $returnFalseOffset -or $fallbackToFalse.TargetOffset -ne $returnFalseOffset -or
            -not [BinaryScannerV5]::MatchBytes($Bytes, $returnFalseOffset, (Convert-HexStringToBytes '8A C3'))) {
            return $null
        }
        $cursor += 2

        $epilogueOffset = $cursor
        if ($toEpilogue.TargetOffset -ne $epilogueOffset) {
            return $null
        }

        $epilogue = Convert-HexStringToBytes '48 8B 5C 24 00 48 83 C4 00 5F C3'
        $epilogueMask = Convert-HexStringToBytes 'FF FF FF FF 00 FF FF FF 00 FF FF'
        if (-not [BinaryScannerV5]::MatchMaskedBytes($Bytes, $epilogueOffset, $epilogue, $epilogueMask)) {
            return $null
        }

        $restoreDisplacement = [int]$Bytes[$epilogueOffset + 4]
        $restoreFrame = [int]$Bytes[$epilogueOffset + 8]
        if ($restoreFrame -ne $stackFrame -or $restoreDisplacement -ne ($saveDisplacement + $stackFrame + 8)) {
            return $null
        }
        $cursor += $epilogue.Length

        $tailLength = [int64]$functionEndOffset - $cursor
        if ($tailLength -lt 0 -or $tailLength -gt 16) {
            return $null
        }
        for ($i = $cursor; $i -lt $functionEndOffset; $i++) {
            if ($Bytes[$i] -ne 0x90 -and $Bytes[$i] -ne 0xCC) {
                return $null
            }
        }

        $jumpDisplacement = [int64]$returnFalseOffset - ([int64]$patchOffset + 2)
        if ($jumpDisplacement -lt 0 -or $jumpDisplacement -gt 0x7F) {
            return $null
        }
        $patchedBytes = [byte[]]@(0xEB, [byte]$jumpDisplacement, 0x90)
        if ($state -eq 'Patched' -and -not [BinaryScannerV5]::MatchBytes($Bytes, $patchOffset, $patchedBytes)) {
            return $null
        }

        return [PSCustomObject]@{
            PredicateRva    = $TargetRva
            FunctionOffset  = [int64]$functionOffset
            FunctionEnd     = [int64]$functionEndOffset
            PatchOffset     = [int64]$patchOffset
            ReturnOffset    = [int64]$returnFalseOffset
            OriginalBytes   = $originalPatch
            PatchedBytes    = $patchedBytes
            State           = $state
        }
    }
    catch {
        return $null
    }
}

function New-BlockSlotsPatchLocation {
    param([string]$Architecture, $Match, $EnumValue)

    return [PSCustomObject]@{
        Architecture   = $Architecture
        PredicateRva   = $Match.Predicate.PredicateRva
        FunctionOffset = $Match.Predicate.FunctionOffset
        FunctionEnd    = $Match.Predicate.FunctionEnd
        PatchOffset    = $Match.Predicate.PatchOffset
        ReturnOffset   = $Match.Predicate.ReturnOffset
        OriginalBytes  = $Match.Predicate.OriginalBytes
        PatchedBytes   = $Match.Predicate.PatchedBytes
        State          = $Match.Predicate.State
        CallerOffset   = $Match.CallerOffset
        CallerCount    = $Match.CallerCount
        EnumValue      = $EnumValue
    }
}

function Find-X64BlockSlotsBinaryPatchLocation {
    param(
        [byte[]]$Bytes,
        [object]$PeInfo
    )

    $context = Get-BinaryPatchContext -PeInfo $PeInfo
    $text = $context.Text
    $runtimeFunctions = $context.RuntimeFunctions
    $anchorRefs = @(Get-SettingKeyReferences $Bytes $PeInfo $context 'slot_is_disabled' | Select-Object -Unique)
    if ($anchorRefs.Count -eq 0) {
        throw 'slot_is_disabled code reference was not found'
    }

    $anchorFunctions = @{}
    foreach ($anchorRef in $anchorRefs) {
        $anchorRefRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset ([int64]$anchorRef)
        if ($null -eq $anchorRefRva) {
            throw 'slot_is_disabled reference RVA was not found'
        }
        $anchorFunction = Get-BinaryPatchFunctionRange `
            -Bytes $Bytes `
            -PeInfo $PeInfo `
            -Context $context `
            -Rva ([int64]$anchorRefRva)
        if ($anchorFunction.Length -ne 2) {
            throw 'slot_is_disabled mapper function was not found'
        }
        $anchorFunctionSize = [int64]$anchorFunction[1] - [int64]$anchorFunction[0]
        if ($anchorFunctionSize -lt 0x100 -or $anchorFunctionSize -gt 0x4000) {
            throw 'Unexpected slot_is_disabled mapper function size'
        }
        $anchorFunctions['{0:X}' -f [int64]$anchorFunction[0]] = [PSCustomObject]@{
            StartRva = [int64]$anchorFunction[0]
            EndRva   = [int64]$anchorFunction[1]
        }
    }
    if ($anchorFunctions.Count -ne 1) {
        throw "Expected one slot_is_disabled mapper function, found $($anchorFunctions.Count)"
    }

    $mapperFunction = @($anchorFunctions.Values)[0]
    $slotDisabledEnum = Get-X64BlockSlotsMapperEnumValue `
        -Bytes $Bytes `
        -PeInfo $PeInfo `
        -MapperStartRva $mapperFunction.StartRva `
        -MapperEndRva $mapperFunction.EndRva `
        -AnchorRefs $anchorRefs

    $callPatterns = @(
        [PSCustomObject]@{
            Pattern      = Convert-HexStringToBytes 'E8 00 00 00 00 84 C0 75 00 BA 00 00 00 00'
            Mask         = Convert-HexStringToBytes 'FF 00 00 00 00 FF FF FF 00 FF 00 00 00 00'
            BranchOffset = 7
            EnumOffset   = 10
        },
        [PSCustomObject]@{
            Pattern      = Convert-HexStringToBytes 'E8 00 00 00 00 84 C0 0F 85 00 00 00 00 BA 00 00 00 00'
            Mask         = Convert-HexStringToBytes 'FF 00 00 00 00 FF FF FF FF 00 00 00 00 FF 00 00 00 00'
            BranchOffset = 7
            EnumOffset   = 14
        }
    )

    $textStart = [int]$text.RawPtr
    $textEnd = [int64]$text.RawPtr + [int64]$text.RawSize
    $validatedTargets = @{}

    foreach ($callPattern in $callPatterns) {
        $searchOffset = $textStart
        while ($searchOffset -lt $textEnd) {
            $callOffset = [BinaryScannerV5]::FindMaskedBytes(
                $Bytes,
                $callPattern.Pattern,
                $callPattern.Mask,
                $searchOffset,
                [int]($textEnd - $searchOffset)
            )
            if ($callOffset -lt 0) {
                break
            }
            $searchOffset = $callOffset + 1

            try {
                $enumValue = [BitConverter]::ToUInt32($Bytes, $callOffset + $callPattern.EnumOffset)
                if ($enumValue -ne $slotDisabledEnum) {
                    continue
                }

                $callerRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $callOffset
                $callNextRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset ($callOffset + 5)
                if ($null -eq $callerRva -or $null -eq $callNextRva) {
                    continue
                }

                $callerRange = Get-BinaryPatchFunctionRange `
                    -Bytes $Bytes `
                    -PeInfo $PeInfo `
                    -Context $context `
                    -Rva ([int64]$callerRva)
                if ($callerRange.Length -ne 2) {
                    continue
                }

                $callerBranch = Read-X64RelativeBranch `
                    -Bytes $Bytes `
                    -Offset ($callOffset + $callPattern.BranchOffset) `
                    -Kind Jne `
                    -Limit ([int]$textEnd)
                $branchTargetRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $callerBranch.TargetOffset
                if ($null -eq $branchTargetRva -or $branchTargetRva -lt [int64]$callerRange[0] -or
                    $branchTargetRva -ge [int64]$callerRange[1]) {
                    continue
                }

                $targetRva = [int64]$callNextRva + [BitConverter]::ToInt32($Bytes, $callOffset + 1)
                $predicate = Get-X64BlockSlotsPredicateInfo `
                    -Bytes $Bytes `
                    -PeInfo $PeInfo `
                    -TextSection $text `
                    -RuntimeFunctions $runtimeFunctions `
                    -TargetRva $targetRva
                if ($null -eq $predicate) {
                    continue
                }

                $key = '{0:X}' -f $targetRva
                if (-not $validatedTargets.ContainsKey($key)) {
                    $validatedTargets[$key] = [PSCustomObject]@{
                        Predicate   = $predicate
                        CallerCount = 1
                        CallerOffset = [int64]$callOffset
                        EnumValue   = [uint32]$enumValue
                    }
                }
                else {
                    $validatedTargets[$key].CallerCount++
                }
            }
            catch {
                continue
            }
        }
    }

    if ($validatedTargets.Count -eq 0) {
        throw 'block_slots semantic function was not found'
    }
    if ($validatedTargets.Count -ne 1) {
        throw "Expected one block_slots semantic function, found $($validatedTargets.Count)"
    }

    $match = @($validatedTargets.Values)[0]
    return New-BlockSlotsPatchLocation 'x64' $match $match.EnumValue
}

function Get-Arm64BlockSlotsMapperEnumValue {
    param(
        [byte[]]$Bytes,
        [object]$PeInfo,
        [int64]$MapperStartRva,
        [int64]$MapperEndRva,
        [int[]]$AnchorRefs
    )

    $mapperOffset = Get-PEOffsetFromRva -Sections $PeInfo.Sections -Rva $MapperStartRva
    if ($null -eq $mapperOffset) {
        throw 'slot_is_disabled mapper offset was not found'
    }
    $mapperEndOffset = [int64]$mapperOffset + ($MapperEndRva - $MapperStartRva)
    if ($mapperEndOffset -le $mapperOffset -or $mapperEndOffset -gt $Bytes.Length) {
        throw 'slot_is_disabled mapper range is invalid'
    }

    $dispatchers = @()
    $searchEnd = [Math]::Min([int64]$mapperOffset + 0x80, $mapperEndOffset - 28)
    for ($offset = [int64]$mapperOffset; $offset -le $searchEnd; $offset += 4) {
        $cmp = Read-Arm64Instruction -Bytes $Bytes -Offset $offset
        if (($cmp -band [uint32]0xFFC003FFL) -ne [uint32]0x7100005F) { continue }
        $branch, $tableAdr, $load, $baseAdr, $add, $dispatch = Read-Arm64Instruction $Bytes ($offset + 4) -Count 6
        if (($branch -band [uint32]0xFF00001FL) -ne [uint32]0x54000008) { continue }
        if (($tableAdr -band [uint32]0x9F00001FL) -ne [uint32]0x10000009) { continue }
        if ($load -ne [uint32]0xB8A25928L) { continue }
        if (($baseAdr -band [uint32]0x9F00001FL) -ne [uint32]0x10000009) { continue }
        if ($add -ne [uint32]0x8B080928L -or $dispatch -ne [uint32]0xD61F0100L) { continue }

        $dispatcherRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $offset
        if ($null -eq $dispatcherRva) { continue }
        $dispatchers += [PSCustomObject]@{
            EnumLimit = [int](($cmp -shr 10) -band 0xFFF)
            TableRva  = Get-Arm64AdrTargetRva -Instruction $tableAdr -InstructionRva ($dispatcherRva + 8)
            BaseRva   = Get-Arm64AdrTargetRva -Instruction $baseAdr -InstructionRva ($dispatcherRva + 16)
        }
    }

    if ($dispatchers.Count -ne 1) {
        throw "Expected one ARM64 slot mapper dispatcher, found $($dispatchers.Count)"
    }

    $anchorRvas = @{}
    $lengthFirstRvas = @{}
    foreach ($anchorRef in $AnchorRefs) {
        $anchorRefRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $anchorRef
        if ($null -ne $anchorRefRva) {
            $anchorRvas['{0:X}' -f [int64]$anchorRefRva] = $true
            # Some switch cases set the string length before loading its address
            if ($anchorRefRva -ge $MapperStartRva + 4 -and $anchorRefRva + 12 -le $MapperEndRva -and
                (Read-Arm64Instruction $Bytes ($anchorRef - 4)) -eq [uint32]0xD2800202L -and
                ((Read-Arm64Instruction $Bytes ($anchorRef + 4)) -band 31) -eq 1 -and
                ((Read-Arm64Instruction $Bytes ($anchorRef + 8)) -band [uint32]0xFC000000L) -eq 0x14000000) {
                $lengthFirstRvas['{0:X}' -f ($anchorRefRva - 4)] = $true
            }
        }
    }

    $enumValues = @{}
    $lengthFirstEnums = @{}
    $dispatcher = $dispatchers[0]
    $tableOffset = Get-PEOffsetFromRva -Sections $PeInfo.Sections -Rva $dispatcher.TableRva
    if ($null -eq $tableOffset) {
        throw 'slot_is_disabled jump table offset was not found'
    }
    $tableSection = $PeInfo.Sections | Where-Object {
        $dispatcher.TableRva -ge $_.VirtualAddress -and
        $dispatcher.TableRva -lt ($_.VirtualAddress + $_.RawSize)
    } | Select-Object -First 1
    $tableEndOffset = [int64]$tableOffset + (([int64]$dispatcher.EnumLimit + 1) * 4)
    if (-not $tableSection -or $tableEndOffset -gt ([int64]$tableSection.RawPtr + $tableSection.RawSize) -or
        $tableEndOffset -gt $Bytes.Length) {
        throw 'slot_is_disabled jump table range is invalid'
    }
    for ($enumValue = 0; $enumValue -le $dispatcher.EnumLimit; $enumValue++) {
        $entryOffset = [int64]$tableOffset + ($enumValue * 4)
        $relative = [BitConverter]::ToInt32($Bytes, [int]$entryOffset)
        $targetRva = [int64]$dispatcher.BaseRva + ([int64]$relative * 4)
        if ($anchorRvas.ContainsKey(('{0:X}' -f $targetRva))) {
            $enumValues['{0:X}' -f $enumValue] = [uint32]$enumValue
        }
        elseif ($lengthFirstRvas.ContainsKey(('{0:X}' -f $targetRva))) {
            $lengthFirstEnums[$enumValue] = [uint32]$enumValue
        }
    }
    if ($enumValues.Count -eq 0) { $enumValues = $lengthFirstEnums }

    if ($enumValues.Count -ne 1) {
        throw "Expected one ARM64 slot_is_disabled enum value, found $($enumValues.Count)"
    }
    return [uint32](@($enumValues.Values)[0])
}

function Get-Arm64BlockSlotsPredicateInfo {
    param(
        [byte[]]$Bytes,
        [object]$PeInfo,
        [object]$Context,
        [int64]$TargetRva
    )

    try {
        $functionRange = Get-BinaryPatchFunctionRange -Bytes $Bytes -PeInfo $PeInfo -Context $Context -Rva $TargetRva
        if ($functionRange.Length -ne 2 -or [int64]$functionRange[0] -ne $TargetRva -or
            ([int64]$functionRange[1] - [int64]$functionRange[0]) -ne 0x54) {
            return $null
        }

        $functionOffset = Get-PEOffsetFromRva -Sections $PeInfo.Sections -Rva $TargetRva
        if ($null -eq $functionOffset -or $functionOffset + 0x54 -gt $Bytes.Length) {
            return $null
        }
        $functionOffset = [int64]$functionOffset
        $instruction = Read-Arm64Instruction $Bytes $functionOffset -Count 21

        if ($instruction[0] -ne [uint32]0xF81F0FF3L -or $instruction[1] -ne [uint32]0xA9BF7BFDL -or
            $instruction[2] -ne [uint32]0x910003FDL) {
            return $null
        }

        $returnFalseRva = $TargetRva + 0x44
        $returnFalseOffset = $functionOffset + 0x44
        $patchOffset = $functionOffset + 0x0C
        $originalBytes = Convert-HexStringToBytes 'F3 03 00 AA'
        $patchedBytes = New-Arm64BranchBytes -InstructionRva ($TargetRva + 0x0C) -TargetRva $returnFalseRva
        if ([BinaryScannerV5]::MatchBytes($Bytes, [int]$patchOffset, $originalBytes)) {
            $state = 'Original'
        }
        elseif ([BinaryScannerV5]::MatchBytes($Bytes, [int]$patchOffset, $patchedBytes)) {
            $state = 'Patched'
        }
        else {
            return $null
        }

        if (($instruction[4] -band [uint32]0xFFC003FFL) -ne [uint32]0x39400268 -or
            ($instruction[6] -band [uint32]0xFFC003FFL) -ne [uint32]0x39400260 -or
            ($instruction[8] -band [uint32]0xFFC003FFL) -ne [uint32]0x39400268 -or
            ($instruction[13] -band [uint32]0xFFC003FFL) -ne [uint32]0x39400268) {
            return $null
        }
        if ((Get-Arm64CbzW8TargetRva -Instruction $instruction[5] -InstructionRva ($TargetRva + 0x14)) -ne ($TargetRva + 0x20) -or
            (Get-Arm64BranchTargetRva -Instruction $instruction[7] -InstructionRva ($TargetRva + 0x1C) -Kind B) -ne ($TargetRva + 0x48) -or
            (Get-Arm64CbzW8TargetRva -Instruction $instruction[9] -InstructionRva ($TargetRva + 0x24)) -ne $returnFalseRva -or
            (Get-Arm64BranchTargetRva -Instruction $instruction[12] -InstructionRva ($TargetRva + 0x30) -Kind TbnzW0Bit0) -ne ($TargetRva + 0x3C) -or
            (Get-Arm64CbzW8TargetRva -Instruction $instruction[14] -InstructionRva ($TargetRva + 0x38)) -ne $returnFalseRva -or
            (Get-Arm64BranchTargetRva -Instruction $instruction[16] -InstructionRva ($TargetRva + 0x40) -Kind B) -ne ($TargetRva + 0x48)) {
            return $null
        }
        if ($instruction[10] -ne [uint32]0xAA1303E0L -or
            ($instruction[11] -band [uint32]0xFC000000L) -ne [uint32]0x94000000L -or
            $instruction[15] -ne [uint32]0x52800020L -or $instruction[17] -ne [uint32]0x52800000L -or
            $instruction[18] -ne [uint32]0xA8C17BFDL -or $instruction[19] -ne [uint32]0xF84107F3L -or
            $instruction[20] -ne [uint32]0xD65F03C0L) {
            return $null
        }

        $helperTargetRva = Get-Arm64BranchTargetRva -Instruction $instruction[11] -InstructionRva ($TargetRva + 0x2C) -Kind BL
        $textRvaEnd = [int64]$Context.Text.VirtualAddress + [Math]::Max([int64]$Context.Text.VirtualSize, [int64]$Context.Text.RawSize)
        if ($helperTargetRva -lt [int64]$Context.Text.VirtualAddress -or $helperTargetRva -ge $textRvaEnd) {
            return $null
        }

        return [PSCustomObject]@{
            PredicateRva  = $TargetRva
            FunctionOffset = $functionOffset
            FunctionEnd   = $functionOffset + 0x54
            PatchOffset   = $patchOffset
            ReturnOffset  = $returnFalseOffset
            OriginalBytes = $originalBytes
            PatchedBytes  = $patchedBytes
            State         = $state
        }
    }
    catch {
        return $null
    }
}

function Find-Arm64BlockSlotsBinaryPatchLocation {
    param(
        [byte[]]$Bytes,
        [object]$PeInfo
    )

    $context = Get-BinaryPatchContext -PeInfo $PeInfo
    $anchorRefs = @(Get-SettingKeyReferences $Bytes $PeInfo $context 'slot_is_disabled')
    if ($anchorRefs.Count -eq 0) {
        throw 'slot_is_disabled ARM64 code reference was not found'
    }

    $mapperFunctions = @{}
    foreach ($anchorRef in $anchorRefs) {
        $anchorRefRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $anchorRef
        if ($null -eq $anchorRefRva) { continue }
        $range = Get-BinaryPatchFunctionRange -Bytes $Bytes -PeInfo $PeInfo -Context $context -Rva $anchorRefRva
        if ($range.Length -ne 2) { continue }
        $size = [int64]$range[1] - [int64]$range[0]
        if ($size -lt 0x100 -or $size -gt 0x4000) { continue }
        $mapperFunctions['{0:X}' -f [int64]$range[0]] = [PSCustomObject]@{
            StartRva = [int64]$range[0]
            EndRva   = [int64]$range[1]
        }
    }
    if ($mapperFunctions.Count -ne 1) {
        throw "Expected one ARM64 slot mapper function, found $($mapperFunctions.Count)"
    }

    $mapper = @($mapperFunctions.Values)[0]
    $enumValue = Get-Arm64BlockSlotsMapperEnumValue `
        -Bytes $Bytes `
        -PeInfo $PeInfo `
        -MapperStartRva $mapper.StartRva `
        -MapperEndRva $mapper.EndRva `
        -AnchorRefs $anchorRefs

    $callers = @([BinaryScannerV5]::FindArm64BlockSlotsCallers(
        $Bytes,
        [int]$context.Text.RawPtr,
        [int]$context.Text.RawSize,
        [uint32]$enumValue
    ))
    $validatedTargets = @{}
    foreach ($callerOffset in $callers) {
        try {
            $callerRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $callerOffset
            if ($null -eq $callerRva) { continue }
            $callerRange = Get-BinaryPatchFunctionRange -Bytes $Bytes -PeInfo $PeInfo -Context $context -Rva $callerRva
            if ($callerRange.Length -ne 2 -or ([int64]$callerRva + 12) -gt [int64]$callerRange[1]) { continue }

            $branch = Read-Arm64Instruction -Bytes $Bytes -Offset ($callerOffset + 4)
            $branchTargetRva = Get-Arm64BranchTargetRva -Instruction $branch -InstructionRva ($callerRva + 4) -Kind TbnzW0Bit0
            if ($branchTargetRva -lt [int64]$callerRange[0] -or $branchTargetRva -ge [int64]$callerRange[1]) { continue }

            $call = Read-Arm64Instruction -Bytes $Bytes -Offset $callerOffset
            $targetRva = Get-Arm64BranchTargetRva -Instruction $call -InstructionRva $callerRva -Kind BL
            $predicate = Get-Arm64BlockSlotsPredicateInfo -Bytes $Bytes -PeInfo $PeInfo -Context $context -TargetRva $targetRva
            if ($null -eq $predicate) { continue }

            $key = '{0:X}' -f $targetRva
            if (-not $validatedTargets.ContainsKey($key)) {
                $validatedTargets[$key] = [PSCustomObject]@{
                    Predicate   = $predicate
                    CallerCount = 1
                    CallerOffset = [int64]$callerOffset
                }
            }
            else {
                $validatedTargets[$key].CallerCount++
            }
        }
        catch {
            continue
        }
    }

    if ($validatedTargets.Count -eq 0) {
        throw 'ARM64 block_slots semantic function was not found'
    }
    if ($validatedTargets.Count -ne 1) {
        throw "Expected one ARM64 block_slots semantic function, found $($validatedTargets.Count)"
    }

    $match = @($validatedTargets.Values)[0]
    return New-BlockSlotsPatchLocation 'ARM64' $match $enumValue
}

function Find-BlockSlotsBinaryPatchLocation {
    param(
        [byte[]]$Bytes,
        [object]$PeInfo
    )

    switch ($PeInfo.Architecture) {
        'x64' { return Find-X64BlockSlotsBinaryPatchLocation -Bytes $Bytes -PeInfo $PeInfo }
        'ARM64' { return Find-Arm64BlockSlotsBinaryPatchLocation -Bytes $Bytes -PeInfo $PeInfo }
        default { throw "Architecture $($PeInfo.Architecture) is not supported for block_slots patch" }
    }
}

function Invoke-VerifiedBinaryPatch {
    param(
        [string]$FilePath,
        [string]$PatchName,
        [scriptblock]$Locator,
        [scriptblock]$DescribeLocation
    )

    $rollbackFailed = $false
    try {
        Initialize-BinaryScanner
        if (-not (Test-Path -LiteralPath $FilePath)) {
            throw 'File Spotify.dll not found'
        }

        $bytes = [System.IO.File]::ReadAllBytes($FilePath)
        $peInfo = Get-PEFileInfo -Bytes $bytes
        $locations = @(& $Locator $bytes $peInfo | Sort-Object PatchOffset)
        if ($locations.Count -eq 0) { throw "No $PatchName patch locations were found" }
        $requiredProperties = @('Architecture', 'State', 'PatchOffset', 'OriginalBytes', 'PatchedBytes')
        $previousEnd = -1L
        foreach ($location in $locations) {
            $missingProperties = @($requiredProperties | Where-Object {
                    $null -eq $location -or $null -eq $location.PSObject.Properties[$_]
                })
            if ($missingProperties.Count -ne 0 -or $location.Architecture -ne $peInfo.Architecture) {
                throw "Unexpected $PatchName locator result"
            }
            $append = $location.PatchOffset -eq $bytes.Length -and $location.State -eq 'Original' -and $null -eq $location.OriginalBytes
            if ($null -eq $location.PatchedBytes -or $location.PatchedBytes.Length -eq 0 -or
                $location.PatchOffset -lt 0 -or (!$append -and $location.PatchOffset + $location.PatchedBytes.Length -gt $bytes.Length)) {
                throw "$PatchName patch range is invalid"
            }
            if ($DescribeLocation) {
                & $DescribeLocation $location
            }

            if ($location.State -eq 'Patched') {
                if (-not [BinaryScannerV5]::MatchBytes($bytes, [int]$location.PatchOffset, $location.PatchedBytes)) {
                    throw "Unexpected $PatchName patched state"
                }
            }
            elseif (!$append -and ($location.State -ne 'Original' -or
                $null -eq $location.OriginalBytes -or $location.OriginalBytes.Length -eq 0 -or
                $location.OriginalBytes.Length -ne $location.PatchedBytes.Length -or
                -not [BinaryScannerV5]::MatchBytes($bytes, [int]$location.PatchOffset, $location.OriginalBytes))) {
                throw "Unexpected $PatchName patch state"
            }
            if ($location.PatchOffset -lt $previousEnd) { throw "$PatchName patch locations overlap" }
            $previousEnd = $location.PatchOffset + $location.PatchedBytes.Length
        }

        if (@($locations | Where-Object State -ne 'Patched').Count -eq 0) {
            Write-Verbose ("{0} already patched at {1} location(s)" -f $PatchName, $locations.Count)
            return $true
        }

        $patchedFileBytes = [byte[]]::new([Math]::Max([long]$bytes.Length, $previousEnd))
        [Buffer]::BlockCopy($bytes, 0, $patchedFileBytes, 0, $bytes.Length)
        foreach ($location in $locations) {
            [Buffer]::BlockCopy([byte[]]$location.PatchedBytes, 0, $patchedFileBytes, [int]$location.PatchOffset, $location.PatchedBytes.Length)
        }

        try {
            [System.IO.File]::WriteAllBytes($FilePath, $patchedFileBytes)
            $writtenBytes = [System.IO.File]::ReadAllBytes($FilePath)
            if ($writtenBytes.Length -ne $patchedFileBytes.Length) {
                throw "$PatchName patch changed file length"
            }
            if (-not [BinaryScannerV5]::MatchBytes($writtenBytes, 0, $patchedFileBytes)) {
                throw "$PatchName patch changed unexpected bytes"
            }
        }
        catch {
            $patchError = $_.Exception.Message
            try {
                $restoredBytes = [System.IO.File]::ReadAllBytes($FilePath)
                if ($restoredBytes.Length -ne $bytes.Length -or -not [BinaryScannerV5]::MatchBytes($restoredBytes, 0, $bytes)) {
                    [System.IO.File]::WriteAllBytes($FilePath, $bytes)
                    $restoredBytes = [System.IO.File]::ReadAllBytes($FilePath)
                }
                if ($restoredBytes.Length -ne $bytes.Length -or -not [BinaryScannerV5]::MatchBytes($restoredBytes, 0, $bytes)) {
                    throw 'rollback verification failed'
                }
            }
            catch {
                $rollbackFailed = $true
                throw "$patchError; rollback failed: $($_.Exception.Message)"
            }
            throw $patchError
        }

        foreach ($location in $locations) {
            $locationName = if ($location.PatchName) { $location.PatchName } else { $PatchName }
            if ($location.PatchOffset -eq $bytes.Length) {
                Write-Verbose ("{0} patched at offset 0x{1:X} with {2} bytes" -f $locationName, $location.PatchOffset, $location.PatchedBytes.Length)
                continue
            }
            Write-Verbose ("{0} patched at offset 0x{1:X} with {2}" -f
                $locationName,
                $location.PatchOffset,
                (($location.PatchedBytes | ForEach-Object { $_.ToString('X2') }) -join ' '))
        }
        return $true
    }
    catch {
        if ($rollbackFailed) { throw }
        Write-Warning ("{0} patch was not applied: {1}" -f $PatchName, $_.Exception.Message)
        return $false
    }
}

function Set-BlockSlotsBinaryPatch {
    [CmdletBinding()]
    param (
        [string]$FilePath
    )

    return Invoke-VerifiedBinaryPatch `
        -FilePath $FilePath `
        -PatchName 'block_slots' `
        -Locator {
            param([byte[]]$Bytes, [object]$PeInfo)
            Find-BlockSlotsBinaryPatchLocation -Bytes $Bytes -PeInfo $PeInfo
        } `
        -DescribeLocation {
            param([object]$Location)
            Write-Verbose ("block_slots {0} predicate RVA 0x{1:X}, caller offset 0x{2:X}, enum 0x{3:X}" -f
                $Location.Architecture, $Location.PredicateRva, $Location.CallerOffset, $Location.EnumValue)
        }
}

function Get-SettingKeyReferences {
    param([byte[]]$Bytes, $PeInfo, $Context, [string]$Key, [switch]$IncludeReusedPages)

    $anchor = Get-UniqueBinaryAnchor -Bytes $Bytes -PeInfo $PeInfo -Text $Key -NullTerminated
    $text = $Context.Text
    if ($PeInfo.Architecture -eq 'x64') {
        return [BinaryScannerV5]::FindRipLeaRefs($Bytes, $text.RawPtr, $text.RawSize, $anchor.Rva,
            $Context.RawPtrs, $Context.RawSizes, $Context.VirtualAddresses)
    }
    $direct = [BinaryScannerV5]::FindXrefArm64($Bytes, $anchor.Rva, $text.VirtualAddress, $text.RawPtr, $text.RawSize)
    $direct
    if (-not $IncludeReusedPages) { return }

    # A later call can reuse the string page in a nonvolatile register
    $bias = $text.VirtualAddress - $text.RawPtr
    foreach ($ref in $direct) {
        $add = Read-Arm64Instruction $Bytes ($ref + 4)
        $register = ($add -shr 5) -band 31
        if (($add -band 31) -ne 0 -or $register -lt 19 -or $register -gt 28) { continue }
        $range = Get-BinaryPatchFunctionRange $Bytes $PeInfo $Context ($ref + $bias)
        if ($range.Length -ne 2) { throw "Missing function range for $Key" }
        $end = $range[1] - $bias
        $pattern = [BitConverter]::GetBytes($add)
        $start = $ref + 8
        while (($next = [BinaryScannerV5]::FindBytes($Bytes, $pattern, $start, ($end - $start))) -ge 0) {
            $start = $next + 1
            if (($next -band 3) -or $direct.Contains($next - 4)) { continue }
            $page = [BinaryScannerV5]::FindArm64ListPlayerOwnerPage($Bytes, $ref, $next)
            if ($page -lt 0) { throw "Unresolved ARM64 $Key page at offset $('{0:X}' -f $next)" }
            if ($page -eq $ref) { $next }
        }
    }
}

function Find-X64CrossfadeEnabledBinaryPatchLocation {
    param(
        [byte[]]$Bytes,
        [object]$PeInfo
    )

    $context = Get-BinaryPatchContext -PeInfo $PeInfo
    $anchorRefs = @(Get-SettingKeyReferences $Bytes $PeInfo $context 'crossfade_enabled' | Select-Object -Unique)
    if ($anchorRefs.Count -eq 0) {
        throw 'No x64 code reference to crossfade_enabled was found'
    }

    $getterFunctions = @{}
    foreach ($anchorRef in $anchorRefs) {
        $refRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $anchorRef
        if ($null -eq $refRva) { continue }
        $range = Get-BinaryPatchFunctionRange -Bytes $Bytes -PeInfo $PeInfo -Context $context -Rva $refRva
        if ($range.Length -eq 2) {
            $getterFunctions['{0:X}' -f [int64]$range[0]] = [PSCustomObject]@{
                StartRva = [int64]$range[0]
                EndRva   = [int64]$range[1]
            }
        }
    }
    if ($getterFunctions.Count -ne 1) {
        throw "Expected one x64 crossfade getter function, found $($getterFunctions.Count)"
    }
    $getter = @($getterFunctions.Values)[0]

    $gateContextPattern = Convert-HexStringToBytes '48 8B 0B 00 00 00 00 00 88 45 00 48 8D 4D 00 E8'
    $gateContextMask = Convert-HexStringToBytes 'FF FF FF 00 00 00 00 00 FF FF 00 FF FF FF 00 FF'
    $equalizerKey = [Text.Encoding]::ASCII.GetBytes("use_playback_settings_equalizer`0")
    $equalizerKeyOffset = [BinaryScannerV5]::FindBytes($Bytes, $equalizerKey, 0)
    $equalizerKeyRva = if ($equalizerKeyOffset -ge 0 -and
        [BinaryScannerV5]::FindBytes($Bytes, $equalizerKey, $equalizerKeyOffset + 1) -lt 0) {
        Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $equalizerKeyOffset
    }

    $twoReadsPattern = Convert-HexStringToBytes '48 8B 0B 00 00 00 00 00 88 45 00 48 8B 0B E8 00 00 00 00 88 45 00'
    $twoReadsMask = Convert-HexStringToBytes 'FF FF FF 00 00 00 00 00 FF FF 00 FF FF FF FF 00 00 00 00 FF FF 00'
    $hasGateContext = {
        param([int]$Candidate)

        $legacyContext = [BinaryScannerV5]::MatchMaskedBytes($Bytes, $Candidate - 3, $gateContextPattern, $gateContextMask)
        if (-not $legacyContext -and ($null -eq $equalizerKeyRva -or
            -not [BinaryScannerV5]::MatchMaskedBytes($Bytes, $Candidate - 3, $twoReadsPattern, $twoReadsMask))) {
            return $false
        }
        $contextLength = if ($legacyContext) { $gateContextPattern.Length } else { $twoReadsPattern.Length }
        $candidateRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $Candidate
        if ($null -eq $candidateRva) { return $false }
        $callerRange = Get-BinaryPatchFunctionRange -Bytes $Bytes -PeInfo $PeInfo -Context $context -Rva $candidateRva
        if ($callerRange.Length -ne 2 -or ($candidateRva - 3) -lt $callerRange[0] -or
            ($candidateRva - 3 + $contextLength) -gt $callerRange[1]) { return $false }
        if ($legacyContext) { return $true }

        # Resolve the second call and look for the equalizer key inside its target function
        $equalizerCallDelta = 11
        $equalizerDisplacement = [BitConverter]::ToInt32($Bytes, $Candidate + $equalizerCallDelta + 1)
        $equalizerRva = $candidateRva + $equalizerCallDelta + 5 + $equalizerDisplacement
        $equalizerRange = Get-BinaryPatchFunctionRange -Bytes $Bytes -PeInfo $PeInfo -Context $context -Rva $equalizerRva
        if ($equalizerRange.Length -ne 2 -or $equalizerRange[0] -ne $equalizerRva) { return $false }
        $equalizerOffset = Get-PEOffsetFromRva -Sections $PeInfo.Sections -Rva $equalizerRva
        $equalizerLength = $equalizerRange[1] - $equalizerRva
        if ($null -eq $equalizerOffset -or $equalizerOffset + $equalizerLength -gt $textEnd) { return $false }

        return [BinaryScannerV5]::FindRipLeaRefs(
            $Bytes, [int]$equalizerOffset, [int]$equalizerLength, $equalizerKeyRva,
            $context.RawPtrs, $context.RawSizes, $context.VirtualAddresses
        ).Length -gt 0
    }

    $textEnd = [int64]$context.Text.RawPtr + [int64]$context.Text.RawSize
    $originalCandidates = @([BinaryScannerV5]::FindCrossfadeGateCallsToRva(
        $Bytes,
        [int]$context.Text.RawPtr,
        [int]$context.Text.RawSize,
        $getter.StartRva,
        $context.RawPtrs,
        $context.RawSizes,
        $context.VirtualAddresses
    ) | Select-Object -Unique | Where-Object { & $hasGateContext ([int]$_) })

    $patchedBytes = Convert-HexStringToBytes 'B0 01 90 90 90'
    $patchedCandidates = @()
    $searchOffset = [int]$context.Text.RawPtr
    while ($searchOffset -lt $textEnd) {
        $candidate = [BinaryScannerV5]::FindBytes($Bytes, $patchedBytes, $searchOffset)
        if ($candidate -lt 0 -or $candidate + 13 -gt $textEnd) { break }
        $searchOffset = $candidate + 1
        if (-not (& $hasGateContext $candidate)) { continue }
        $patchedCandidates += [int]$candidate
    }

    if (($originalCandidates.Count + $patchedCandidates.Count) -ne 1) {
        throw "Expected one x64 crossfade gate call site, found $($originalCandidates.Count + $patchedCandidates.Count)"
    }

    if ($originalCandidates.Count -eq 1) {
        $patchOffset = [int64]$originalCandidates[0]
        $patchRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $patchOffset
        if ($null -eq $patchRva) {
            throw 'x64 crossfade call site RVA was not found'
        }
        $displacement = [int64]$getter.StartRva - ([int64]$patchRva + 5)
        if ($displacement -lt [int32]::MinValue -or $displacement -gt [int32]::MaxValue) {
            throw 'x64 crossfade call target is out of range'
        }
        $originalBytes = [byte[]](@(0xE8) + [BitConverter]::GetBytes([int32]$displacement))
        if (-not [BinaryScannerV5]::MatchBytes($Bytes, [int]$patchOffset, $originalBytes)) {
            throw 'Unexpected x64 crossfade call bytes'
        }
        $state = 'Original'
    }
    else {
        $patchOffset = [int64]$patchedCandidates[0]
        $originalBytes = $null
        $state = 'Patched'
    }

    return [PSCustomObject]@{
        Architecture  = 'x64'
        FunctionRva   = $getter.StartRva
        PatchOffset   = $patchOffset
        OriginalBytes = $originalBytes
        PatchedBytes  = $patchedBytes
        State         = $state
        AnchorRefCount = $anchorRefs.Count
    }
}



function Find-Arm64CrossfadeEnabledBinaryPatchLocation {
    param(
        [byte[]]$Bytes,
        [object]$PeInfo
    )

    $context = Get-BinaryPatchContext -PeInfo $PeInfo
    $anchorRefs = @(Get-SettingKeyReferences $Bytes $PeInfo $context 'crossfade_enabled')
    if ($anchorRefs.Count -eq 0) {
        throw 'No ARM64 code reference to crossfade_enabled was found'
    }

    $patchedBytes = Convert-HexStringToBytes '20 00 80 52'
    $candidates = @{}
    foreach ($anchorRef in $anchorRefs) {
        $refRva = Get-PERvaFromOffset $PeInfo.Sections $anchorRef
        if ($null -eq $refRva) { continue }
        $range = Get-BinaryPatchFunctionRange $Bytes $PeInfo $context $refRva
        if ($range.Length -ne 2) { continue }
        $addOffset = [int64]$anchorRef + 4
        $addAnchor = Read-Arm64Instruction -Bytes $Bytes -Offset $addOffset
        if (($addAnchor -band [uint32]0xFFC0001FL) -ne [uint32]0x91000003L) { continue }

        $movKey = Read-Arm64Instruction -Bytes $Bytes -Offset ($addOffset + 4)
        if (($movKey -band [uint32]0x9F000000L) -eq [uint32]0x90000000L) {
            $ownerPage, $addOtherKey, $movKey, $movDefault, $movResolver, $movOwner, $patchInstruction, $ownerReload, $storeResult =
                Read-Arm64Instruction $Bytes ($addOffset + 4) -Count 9
            $patchOffset = $addOffset + 28
            $resultOffset = $addOffset + 36
            if ((($addOtherKey -shr 5) -band 31) -ne ($ownerPage -band 31) -or
                ($ownerReload -band [uint32]0xFFC0001FL) -ne
                    ([uint32]0xF9400000L -bor (($movOwner -shr 16) -band 31))) { continue }
        }
        else {
            $movKey, $movOwner, $movDefault, $movResolver, $addOtherKey, $patchInstruction, $storeResult =
                Read-Arm64Instruction $Bytes ($addOffset + 4) -Count 7
            $patchOffset = $addOffset + 24
            $resultOffset = $addOffset + 28
        }

        if ($movKey -ne [uint32]0xAA0003E2L -or
            ($movOwner -band [uint32]0xFFE0FFFFL) -ne [uint32]0xAA0003E0L -or
            $movDefault -ne [uint32]0x52800025L -or
            ($movResolver -band [uint32]0xFFE0FFFFL) -ne [uint32]0xAA0003E4L -or
            ($addOtherKey -band [uint32]0xFFC0001FL) -ne [uint32]0x91000001L -or
            ($storeResult -band [uint32]0xFFFFFFE0L) -ne [uint32]0x2A0003E0L) {
            continue
        }

        $patchRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $patchOffset
        if ($null -eq $patchRva -or $patchRva -lt $range[0] -or
            ($patchRva + $resultOffset - $patchOffset + 4) -gt $range[1]) { continue }
        if (($patchInstruction -band [uint32]0xFC000000L) -eq [uint32]0x94000000L) {
            $targetRva = Get-Arm64BranchTargetRva -Instruction $patchInstruction -InstructionRva $patchRva -Kind BL
            $textRvaEnd = [int64]$context.Text.VirtualAddress + [Math]::Max([int64]$context.Text.VirtualSize, [int64]$context.Text.RawSize)
            if ($targetRva -lt [int64]$context.Text.VirtualAddress -or $targetRva -ge $textRvaEnd) { continue }
            $state = 'Original'
            $originalBytes = [BitConverter]::GetBytes([uint32]$patchInstruction)
        }
        elseif ($patchInstruction -eq [uint32]0x52800020L) {
            $state = 'Patched'
            $originalBytes = $null
        }
        else {
            continue
        }

        $candidates[$patchOffset] = [PSCustomObject]@{
            Architecture   = 'ARM64'
            FunctionRva    = $range[0]
            PatchOffset    = $patchOffset
            OriginalBytes  = $originalBytes
            PatchedBytes   = $patchedBytes
            State          = $state
            AnchorRefCount = $anchorRefs.Count
        }
    }

    if ($candidates.Count -ne 1) {
        throw "Expected one ARM64 crossfade boolean call site, found $($candidates.Count)"
    }
    return @($candidates.Values)[0]
}

function Find-CrossfadeEnabledBinaryPatchLocation {
    param(
        [byte[]]$Bytes,
        [object]$PeInfo
    )

    switch ($PeInfo.Architecture) {
        'x64' { return Find-X64CrossfadeEnabledBinaryPatchLocation -Bytes $Bytes -PeInfo $PeInfo }
        'ARM64' { return Find-Arm64CrossfadeEnabledBinaryPatchLocation -Bytes $Bytes -PeInfo $PeInfo }
        default { throw "Architecture $($PeInfo.Architecture) is not supported for crossfade_enabled patch" }
    }
}

function Find-X64ListPlayerBinaryPatchLocation {
    param([byte[]]$Bytes, [object]$PeInfo)

    if ($PeInfo.Architecture -ne 'x64') { throw 'ListPlayer locator requires x64' }
    $context = Get-BinaryPatchContext -PeInfo $PeInfo
    $ownerBytes = [Text.Encoding]::ASCII.GetBytes("core-list-player`0")
    $anchorRefs = @(Get-SettingKeyReferences $Bytes $PeInfo $context 'enable_list_player')

    $pattern = Convert-HexStringToBytes (
        '48 89 5C 24 08 48 89 6C 24 10 48 89 74 24 18 57 48 83 EC 40 48 8B F9 ' +
        '48 8D 2D 00 00 00 00 48 8B CD E8 00 00 00 00 48 8D 35 00 00 00 00 ' +
        '48 8B D8 48 8B CE E8 00 00 00 00 45 33 C9 48 89 6C 24 20 4C 8D 44 24 20 ' +
        '48 89 5C 24 28 48 8D 54 24 30 48 89 74 24 30 48 8B CF 48 89 44 24 38 ' +
        '00 00 00 00 00 48 8B 5C 24 50 48 8B 6C 24 58 48 8B 74 24 60 48 83 C4 40 5F C3'
    )
    $mask = [byte[]](@(0xFF) * $pattern.Length)
    foreach ($span in @(@(0x1A, 4), @(0x22, 4), @(0x29, 4), @(0x34, 4), @(0x5C, 5))) {
        for ($i = 0; $i -lt $span[1]; $i++) { $mask[$span[0] + $i] = 0 }
    }
    $patchedBytes = Convert-HexStringToBytes 'B0 00 90 90 90'
    $optionalBool = Convert-HexStringToBytes 'FF D7 33 FF 40 38 78 01 74 03 44 8A 30'
    $returnBool = Convert-HexStringToBytes '41 8A C6 48 8B 4D F8'
    $candidates = @{}
    foreach ($reference in $anchorRefs) {
        $refRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $reference
        $range = Get-BinaryPatchFunctionRange -Bytes $Bytes -PeInfo $PeInfo -Context $context -Rva $refRva
        if ($range.Length -ne 2 -or $refRva - [int64]$range[0] -ne 0x17 -or
            [int64]$range[1] - [int64]$range[0] -ne $pattern.Length) { continue }
        $start = Get-PEOffsetFromRva -Sections $PeInfo.Sections -Rva $range[0]
        if ($null -eq $start -or -not [BinaryScannerV5]::MatchMaskedBytes($Bytes, $start, $pattern, $mask)) { continue }
        $ownerRva = [int64]$range[0] + 0x2D + [BitConverter]::ToInt32($Bytes, $start + 0x29)
        $ownerOffset = Get-PEOffsetFromRva -Sections $PeInfo.Sections -Rva $ownerRva
        if ($null -eq $ownerOffset -or -not [BinaryScannerV5]::MatchBytes($Bytes, $ownerOffset, $ownerBytes)) { continue }

        # The registration function uses the same strings but does not return a boolean
        $callers = @([BinaryScannerV5]::FindCrossfadeGateCallsToRva(
            $Bytes, [int]$context.Text.RawPtr, [int]$context.Text.RawSize, $range[0],
            $context.RawPtrs, $context.RawSizes, $context.VirtualAddresses
        ) | Where-Object {
            $callRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $_
            $callRange = Get-BinaryPatchFunctionRange -Bytes $Bytes -PeInfo $PeInfo -Context $context -Rva $callRva
            $callRange.Length -eq 2 -and $callRva + 7 -le $callRange[1] -and ($Bytes[$_ + 6] -band 0x38) -eq 0
        })
        if ($callers.Count -eq 0) { continue }
        $offset = $start + 0x5C
        $originalBytes = $null
        if ([BinaryScannerV5]::MatchBytes($Bytes, $offset, $patchedBytes)) {
            $state = 'Patched'
        }
        elseif ($Bytes[$offset] -eq 0xE8) {
            $targetRva = [int64]$range[0] + 0x61 + [BitConverter]::ToInt32($Bytes, $offset + 1)
            $targetRange = Get-BinaryPatchFunctionRange -Bytes $Bytes -PeInfo $PeInfo -Context $context -Rva $targetRva
            if ($targetRange.Length -ne 2 -or $targetRange[0] -ne $targetRva) { continue }
            $target = Get-PEOffsetFromRva -Sections $PeInfo.Sections -Rva $targetRva
            if ($null -eq $target) { continue }
            $end = $target + $targetRange[1] - $targetRva
            $optionalOffset = [BinaryScannerV5]::FindBytes($Bytes, $optionalBool, $target)
            $returnOffset = [BinaryScannerV5]::FindBytes($Bytes, $returnBool, $target)
            if ($optionalOffset -lt $target -or $optionalOffset + $optionalBool.Length -gt $end -or
                $returnOffset -lt $optionalOffset -or $returnOffset + $returnBool.Length -gt $end) { continue }
            $originalBytes = [byte[]]$Bytes[$offset..($offset + 4)]
            $state = 'Original'
        }
        else { continue }
        $candidates[$offset] = [PSCustomObject]@{
            Architecture   = 'x64'
            PatchName      = 'crossfade_enabled.enable_list_player=false'
            FunctionRva    = [int64]$range[0]
            PatchOffset    = [int64]$offset
            OriginalBytes  = $originalBytes
            PatchedBytes   = $patchedBytes
            State          = $state
            AnchorRefCount = $anchorRefs.Count
        }
    }
    if ($candidates.Count -ne 1) { throw "Expected one x64 ListPlayer boolean reader, found $($candidates.Count)" }
    return @($candidates.Values)[0]
}

function Find-Arm64ListPlayerBinaryPatchLocations {
    param([byte[]]$Bytes, [object]$PeInfo)

    $context = Get-BinaryPatchContext -PeInfo $PeInfo
    $anchorRefs = @(Get-SettingKeyReferences $Bytes $PeInfo $context 'enable_list_player' -IncludeReusedPages)
    $ownerBytes = [Text.Encoding]::ASCII.GetBytes("core-list-player`0")
    $patchedBytes = Convert-HexStringToBytes '00 00 80 52'
    $coveredRefs = @{}
    $candidates = @{}
    foreach ($reference in $anchorRefs) {
        if ($coveredRefs.ContainsKey($reference)) { continue }
        $refRva = Get-PERvaFromOffset -Sections $PeInfo.Sections -Offset $reference
        $range = Get-BinaryPatchFunctionRange -Bytes $Bytes -PeInfo $PeInfo -Context $context -Rva $refRva
        if ($range.Length -ne 2 -or $refRva + 0x44 -gt $range[1]) { continue }
        $reusedKeyPage = ((Read-Arm64Instruction $Bytes $reference) -band [uint32]0xFFC0001FL) -eq [uint32]0x91000000L
        $keyAddOffset = if ($reusedKeyPage) { $reference } else { $reference + 4 }
        $keyAdd = Read-Arm64Instruction $Bytes $keyAddOffset
        if (($keyAdd -band 31) -ne 0) { continue }

        foreach ($distance in 0x0C, 0x10, 0x14) {
            $ownerRef = $keyAddOffset + $distance
            $pageOffset = $ownerRef
            $ownerAddOffset = $ownerRef + 4
            $reusedOwnerPage = $anchorRefs -contains ($ownerRef + 8)
            if ($reusedOwnerPage -or $reusedKeyPage) {
                $pageOffset = [BinaryScannerV5]::FindArm64ListPlayerOwnerPage($Bytes, ($reference - ($refRva - $range[0])), $ownerRef)
                if ($pageOffset -lt 0) { continue }
                $ownerAddOffset = $ownerRef
            }
            $ownerRva = Get-InlineSettingStringRva $Bytes $pageOffset ($refRva + $pageOffset - $reference) ARM64
            if ($null -eq $ownerRva) { continue }
            $ownerPage = Read-Arm64Instruction $Bytes $pageOffset
            $ownerAdd = Read-Arm64Instruction $Bytes $ownerAddOffset
            $ownerOffset = Get-PEOffsetFromRva -Sections $PeInfo.Sections -Rva $ownerRva
            if ($null -eq $ownerOffset -or -not [BinaryScannerV5]::MatchBytes($Bytes, $ownerOffset, $ownerBytes)) { continue }
            $saveLength = Read-Arm64Instruction -Bytes $Bytes -Offset ($ownerRef - 4)
            $lengthRegister = $saveLength -band 31
            if (($saveLength -band [uint32]0xFFFFFFE0L) -ne [uint32]0xAA0003E0L -or
                $lengthRegister -lt 19 -or $lengthRegister -gt 28) { continue }
            $keyLengthTarget = Get-InlineSettingCallTarget $Bytes ($ownerRef - 8) ($refRva + $ownerRef - $reference - 8) ARM64
            $ownerLengthTarget = Get-InlineSettingCallTarget $Bytes ($ownerAddOffset + 4) ($refRva + $ownerAddOffset + 4 - $reference) ARM64
            if ($null -eq $keyLengthTarget -or $keyLengthTarget -ne $ownerLengthTarget) { continue }

            $setupOffset = $ownerAddOffset + 8
            $setup = Read-Arm64Instruction $Bytes $setupOffset -Count 8
            $reloadRef = $null
            $reloadedPage = $null
            $reloadAfterResolver = $anchorRefs -contains ($setupOffset + 8)
            # Decode the argument order before checking the same six call arguments
            if ($reusedOwnerPage -or $reloadAfterResolver) {
                if ($reusedOwnerPage) {
                    $reloadRef = $setupOffset
                    $keyArg, $ownerLength, $resolver = $setup[1..3]
                }
                else {
                    $reloadRef = $setupOffset + 8
                    $ownerLength, $resolver = $setup[0..1]
                    $keyArg = $setup[3]
                }
                $default, $keyLength, $ownerArg = $setup[4..6]
                $patchOffset = $setupOffset + 28
            }
            elseif ($reusedKeyPage -or $setup[0] -eq [uint32]0xAA0003E2L) {
                if ((($keyAdd -shr 5) -band 31) -notin (19..28)) { continue }
                $ownerLength, $resolver, $default, $keyLength, $keyArg, $ownerArg = $setup[0..5]
                if ($reusedKeyPage -and $setup[0] -eq 0x52800005) { $default, $ownerLength, $resolver = $setup[0..2] }
                $patchOffset = $setupOffset + 24
            }
            else {
                $reloadRef = $setupOffset
                $keyArg, $reloadedPage, $ownerArg, $ownerLength, $default, $keyLength, $resolver = $setup[1..7]
                if ($reloadedPage -ne $ownerPage) { continue }
                $patchOffset = $setupOffset + 32
            }
            if ($null -eq $reloadedPage -and ($ownerPage -band 31) -notin (19..28)) { continue }
            if ($null -ne $reloadRef -and $anchorRefs -notcontains $reloadRef) { continue }
            if ($keyArg -ne ($keyAdd -bor 3) -or $ownerArg -ne ($ownerAdd -bor 1) -or
                $default -ne [uint32]0x52800005L -or $ownerLength -ne [uint32]0xAA0003E2L -or
                $keyLength -ne ([uint32]0xAA0003E4L -bor ($lengthRegister -shl 16))) { continue }
            $resolverMove = ($resolver -band [uint32]0xFFE0FFFFL) -eq [uint32]0xAA0003E0L
            $resolverLoad = ($resolver -band [uint32]0xFFFFFC1FL) -eq [uint32]0xF9400000L
            if (-not $resolverMove -and -not $resolverLoad) { continue }
            $patchRva = $refRva + $patchOffset - $reference
            if ($patchRva + 12 -gt $range[1]) { continue }
            $instruction, $next, $afterNext = Read-Arm64Instruction $Bytes $patchOffset -Count 3
            $usesBool = ($next -band [uint32]0xFFFFFFE0L) -eq [uint32]0x2A0003E0L -or
                ($next -band [uint32]0xFFFFFFE0L) -eq [uint32]0x53001C00L -or
                ($next -band [uint32]0xFFF8001FL) -eq [uint32]0x36000000L -or
                (($next -band [uint32]0xFFC0001FL) -eq [uint32]0xF9400008L -and
                    ($afterNext -band [uint32]0xFFFFFFE0L) -eq [uint32]0x53001C00L)
            if ($reusedOwnerPage -or $reusedKeyPage) {
                # The batched reader stores W0 in the settings snapshot
                $storeResult = [uint32]0x39004BA0L
                $usesBool = $next -eq $storeResult -or ($afterNext -eq $storeResult -and
                    ($next -band [uint32]0xFFFFFC00L) -eq [uint32]0xF9400000L -and ($next -band 31) -in (19..28))
                if (-not $usesBool) { continue }
            }
            if ($reloadAfterResolver -and $usesBool) { continue }
            $originalBytes = $null
            if ($instruction -eq [uint32]0x52800000L -and $usesBool) {
                $state = 'Patched'
            }
            elseif (($instruction -band [uint32]0xFC000000L) -eq [uint32]0x94000000L) {
                $targetRva = Get-Arm64BranchTargetRva -Instruction $instruction -InstructionRva $patchRva -Kind BL
                if (-not (Test-InlineSettingAccessor $Bytes $PeInfo $context $targetRva -LegacyListPlayer -Registration:(-not $usesBool))) { continue }
                $state = 'Original'
                $originalBytes = [BitConverter]::GetBytes([uint32]$instruction)
            }
            else { continue }
            $coveredRefs[$reference] = $true
            if ($null -ne $reloadRef) { $coveredRefs[$reloadRef] = $true }
            if (-not $usesBool) { continue }
            $candidates[$patchOffset] = [PSCustomObject]@{
                Architecture   = 'ARM64'
                PatchName      = 'crossfade_enabled.enable_list_player=false'
                FunctionRva    = [int64]$range[0]
                PatchOffset    = [int64]$patchOffset
                OriginalBytes  = $originalBytes
                PatchedBytes   = $patchedBytes
                State          = $state
                AnchorRefCount = $anchorRefs.Count
            }
        }
    }
    if ($candidates.Count -eq 0 -or $coveredRefs.Count -ne $anchorRefs.Count) {
        throw "Unrecognized ARM64 ListPlayer readers: $($coveredRefs.Count)/$($anchorRefs.Count) references resolved"
    }
    return $candidates.Values
}

function Get-InlineSettingCallTarget {
    param([byte[]]$Bytes, [int]$Offset, [int64]$Rva, [string]$Architecture)

    if ($Architecture -eq 'x64') {
        if ($Bytes[$Offset] -eq 0xE8) { return $Rva + 5 + [BitConverter]::ToInt32($Bytes, $Offset + 1) }
        return
    }
    $word = Read-Arm64Instruction $Bytes $Offset
    if (($word -band [uint32]0xFC000000L) -eq [uint32]0x94000000L) { return Get-Arm64BranchTargetRva $word $Rva BL }
}

function Get-InlineSettingStringRva {
    param([byte[]]$Bytes, [int]$Offset, [int64]$Rva, [string]$Architecture, [int]$ArmRegister = 0)

    if ($Architecture -eq 'x64') { return $Rva + 7 + [BitConverter]::ToInt32($Bytes, $Offset + 3) }
    $page = Read-Arm64Instruction $Bytes $Offset
    $add = Read-Arm64Instruction $Bytes ($Offset + 4)
    if (($page -band [uint32]0x9F000000L) -ne [uint32]0x90000000L -or
        ($add -band [uint32]0xFFC0001FL) -ne ([uint32]0x91000000L -bor $ArmRegister) -or
        (($add -shr 5) -band 31) -ne ($page -band 31)) { return }
    $immediate = ((($page -shr 5) -band 0x7FFFF) -shl 2) -bor (($page -shr 29) -band 3)
    return ($Rva -band -4096L) + ((ConvertFrom-Arm64SignedImmediate $immediate 21) * 4096) + (($add -shr 10) -band 0xFFF)
}

function Get-InlineSettingPatterns {
    param([string]$Architecture, [bool]$Crossfade)

    if ($Architecture -eq 'ARM64') {
        $default = if ($Crossfade) { '25008052' } else { '05008052' }
        $keyLoad = '(?:.{6}[9BDF]0)? (?<KeyAdd>[02468ACE]0.{4}91)'
        $lengths = '(?<KeyLen>.{6}9[4-7]) .{8} (?:(?<Owner>.{6}[9BDF]0))? (?<OwnerAdd>[02468ACE]0.{4}91) (?<OwnerLen>.{6}9[4-7]) E20300AA'
        $registerArgs = '(?<KeyArg>.{8}) .{8}'
        "^$keyLoad (?:.{16})? $lengths .{8} $default .{8} $registerArgs"
        "^$keyLoad $lengths $default .{8} $registerArgs .{8}"
        "^$keyLoad $lengths $default .{8} (?<Reload>.{16}) (?<ReloadOwner>.{16}) .{8}"
        return
    }

    # Each capture starts at the instruction or stack displacement used by the caller
    $default = if ($Crossfade) { '41B101' } else { '45 (?:31|33) C9' }
    $keyLen = '(?<KeyLen>E8 .{8})'
    $ownerLen = '(?<OwnerLen>E8 .{8})'
    $rcx = '488D0D .{8}'
    # Decode MOV RCX independently of the frame used for the string views
    $resolver = '4[89]8B (?: C[8-F] | 0[89ABEF] | 0C24 | (?:4[89ABDEF]|4C24).. | (?:8[89ABDEF]|8C24).{8} )'
    foreach ($frame in 'rbp', 'rsp') {
        if ($frame -eq 'rbp') { $ax, $cx, $dx, $bx = '45', '4D', '55', '5D' }
        else { $ax, $cx, $dx, $bx = '4424', '4C24', '5424', '5C24' }
        "^$rcx $keyLen 488BD8 (?<Owner>$rcx) $ownerLen (?<Reload>$rcx) " +
            "4889$cx (?<KeySlot>..) 4889$bx (?<KeySize>..) (?<ReloadOwner>$rcx) " +
            "4889$cx (?<OwnerSlot>..) 4889$ax (?<OwnerSize>..) $default " +
            "4C8D$ax \k<KeySlot> 488D$dx \k<OwnerSlot> $resolver"
    }
    $ripLoad = '4[8C]8D [0-3][5D] .{8}'
    $toRcx = '4[89]8B C[8-F]'
    $optionalSave = '(?<SaveLength>4[8C]8B [C-F][08])?'
    $setup = '(?<Setup>4[89CD]8B (?:[C-F] .|[0-3][01236789ABEF]))'
    # Match four disp8 stores outside the 32-byte shadow space and four argument loads in any order
    $store = '(?<Store>4[8C]89 [4-7][4C] 24 [2-7].)'
    $argument = "(?:$store | (?<KeyView>4C8D4424 ..) | (?<OwnerView>488D5424 ..) | (?<Resolver>$resolver) | (?<Default>$default))"
    "^$ripLoad ${setup}* (?<KeyToRcx>$toRcx) ${setup}* $keyLen " +
        "$optionalSave (?<Owner>$ripLoad) $optionalSave (?<OwnerToRcx>$toRcx) $optionalSave $ownerLen ${argument}{8}"
}

function Get-X64ModRmRegister {
    param([byte[]]$Bytes, [int]$Offset, [switch]$Rm)

    if ($Rm) { return (($Bytes[$Offset] -band 1) -shl 3) -bor ($Bytes[$Offset + 2] -band 7) }
    return (($Bytes[$Offset] -band 4) -shl 1) -bor (($Bytes[$Offset + 2] -shr 3) -band 7)
}

function Test-X64InlineSettingArguments {
    param([byte[]]$Bytes, [int]$Start, $Match, $At)

    $nonvolatile = 3, 5, 6, 7, 12, 13, 14, 15
    if ($Match.Groups['SaveLength'].Captures.Count -ne 1 -or
        -not ($At.KeyView -and $At.OwnerView -and $At.Resolver -and $At.Default)) { return $false }

    $key = Get-X64ModRmRegister $Bytes $Start
    $owner = Get-X64ModRmRegister $Bytes $At.Owner
    $keyLength = Get-X64ModRmRegister $Bytes $At.SaveLength
    if ((Get-X64ModRmRegister $Bytes $At.KeyToRcx -Rm) -ne $key -or
        (Get-X64ModRmRegister $Bytes $At.OwnerToRcx -Rm) -ne $owner) { return $false }
    foreach ($capture in $Match.Groups['Setup'].Captures) {
        $dest = Get-X64ModRmRegister $Bytes ($Start + $capture.Index / 2)
        if ($dest -notin $nonvolatile -or $dest -eq $key) { return $false }
    }

    $base = Get-X64ModRmRegister $Bytes $At.Resolver -Rm
    if ($base -in $key, $owner, $keyLength -or
        ($base -notin $nonvolatile -and ($base -ne 4 -or $Bytes[$At.Resolver + 2] -ge 0xC0))) { return $false }

    # R8 and RDX must point to separate pointer-length pairs at the call
    $slots = @{}
    foreach ($capture in $Match.Groups['Store'].Captures) {
        $offset = [int]($Start + $capture.Index / 2)
        $register = Get-X64ModRmRegister $Bytes $offset
        if ($register -ne 0 -and $register -notin $nonvolatile) { return $false }
        $slots[$register] = $Bytes[$offset + 4]
    }
    $keySlot = $Bytes[$At.KeyView + 4]
    $ownerSlot = $Bytes[$At.OwnerView + 4]
    return $slots[$key] -eq $keySlot -and $slots[$keyLength] -eq ($keySlot + 8) -and
        $slots[$owner] -eq $ownerSlot -and $slots[0] -eq ($ownerSlot + 8) -and
        [Math]::Abs($keySlot - $ownerSlot) -ge 16
}

function Find-InlineSettingCalls {
    param([byte[]]$Bytes, $PeInfo, $Context, [string]$Key, [string]$Owner, [int64]$WithinFunction = -1)

    $arch = $PeInfo.Architecture
    $windowSize = if ($arch -eq 'x64') { 128 } else { 96 }
    $refs = @(Get-SettingKeyReferences $Bytes $PeInfo $Context $Key -IncludeReusedPages:($Key -eq 'enable_list_player'))
    $ownerBytes = [Text.Encoding]::ASCII.GetBytes("$Owner`0")
    $enabled = $Key -eq 'crossfade_enabled'
    $patterns = @(Get-InlineSettingPatterns $arch $enabled | ForEach-Object { [regex]::new($_, 'IgnorePatternWhitespace') })
    [byte[]]$patchedBytes = if ($arch -eq 'x64') { [byte[]](0xB0, [byte]$enabled, 0x90, 0x90, 0x90) }
        else { [BitConverter]::GetBytes([uint32](0x52800000 -bor ([int]$enabled -shl 5))) }
    $covered = @{}
    foreach ($ref in $refs) {
        if ($covered.ContainsKey($ref)) { continue }
        $rva = Get-PERvaFromOffset $PeInfo.Sections $ref
        $range = Get-BinaryPatchFunctionRange $Bytes $PeInfo $Context $rva
        if ($range.Length -ne 2) { throw "Missing function range for $Key" }
        if ($WithinFunction -ge 0 -and $WithinFunction -ne $range[0]) { continue }
        $bias = $rva - $ref
        $length = [Math]::Min($windowSize, $range[1] - $rva)
        $hex = [BitConverter]::ToString($Bytes, $ref, $length).Replace('-', '')
        foreach ($pattern in $patterns) {
            $match = $pattern.Match($hex)
            if (-not $match.Success) { continue }
            # Two hex digits represent one byte in the function window
            $at = @{}
            foreach ($name in $pattern.GetGroupNames()) {
                if ($match.Groups[$name].Success) { $at[$name] = [int]($ref + $match.Groups[$name].Index / 2) }
            }
            if ($at.KeyToRcx -and -not (Test-X64InlineSettingArguments $Bytes $ref $match $at)) { continue }
            $call = [int]($ref + $match.Length / 2)
            if ($call + $bias + $patchedBytes.Length -gt $range[1]) { continue }
            $ownerPage = $at.Owner
            if ($null -eq $ownerPage) {
                $ownerPage = [BinaryScannerV5]::FindArm64ListPlayerOwnerPage($Bytes, ($range[0] - $bias), $at.OwnerAdd)
                if ($ownerPage -lt 0) { continue }
            }
            $ownerRva = Get-InlineSettingStringRva $Bytes $ownerPage ($bias + $ownerPage) $arch
            if ($null -eq $ownerRva) { continue }
            $ownerOffset = Get-PEOffsetFromRva $PeInfo.Sections $ownerRva
            if ($null -eq $ownerOffset -or -not [BinaryScannerV5]::MatchBytes($Bytes, $ownerOffset, $ownerBytes)) { continue }
            if ($at.Reload) {
                if ($refs -notcontains $at.Reload -or $ownerRva -ne (Get-InlineSettingStringRva $Bytes $at.ReloadOwner ($bias + $at.ReloadOwner) $arch 1)) { continue }
                if ($arch -eq 'ARM64' -and ((Read-Arm64Instruction $Bytes ($at.Reload + 4)) -band 31) -ne 3) { continue }
            }
            if ($at.KeySlot -and ($Bytes[$at.KeySize] -ne ((8 + $Bytes[$at.KeySlot]) -band 255) -or
                $Bytes[$at.OwnerSize] -ne ((8 + $Bytes[$at.OwnerSlot]) -band 255))) { continue }
            if ($at.KeyArg -and ((Read-Arm64Instruction $Bytes $at.KeyArg) -ne ((Read-Arm64Instruction $Bytes $at.KeyAdd) -bor 3) -or
                (Read-Arm64Instruction $Bytes ($at.KeyArg + 4)) -ne ((Read-Arm64Instruction $Bytes $at.OwnerAdd) -bor 1))) { continue }
            $strlen = Get-InlineSettingCallTarget $Bytes $at.KeyLen ($bias + $at.KeyLen) $arch
            if ($null -eq $strlen -or $strlen -lt $Context.Text.VirtualAddress -or $strlen -ge $Context.Text.VirtualAddress + $Context.Text.RawSize -or
                $strlen -ne (Get-InlineSettingCallTarget $Bytes $at.OwnerLen ($bias + $at.OwnerLen) $arch)) { continue }
            $target = Get-InlineSettingCallTarget $Bytes $call ($bias + $call) $arch
            if ($null -eq $target -and -not [BinaryScannerV5]::MatchBytes($Bytes, $call, $patchedBytes)) { continue }
            $covered[$ref] = $true
            if ($at.Reload) { $covered[$at.Reload] = $true }
            [PSCustomObject]@{
                Architecture = $arch
                FunctionRva = $range[0]
                AnchorRefCount = $refs.Count
                TargetRva = $target
                PatchOffset = $call
                OriginalBytes = if ($null -ne $target) { [byte[]]$Bytes[$call..($call + $patchedBytes.Length - 1)] } else { $null }
                PatchedBytes = $patchedBytes
                State = if ($null -eq $target) { 'Patched' } else { 'Original' }
                PatchName = if ($Key -eq 'enable_list_player') { 'crossfade_enabled.enable_list_player=false' } else { $Key }
            }
            break
        }
        if (-not $covered.ContainsKey($ref)) { throw "Unrecognized $arch $Key reference at RVA $('{0:X}' -f $rva)" }
    }
}

function Test-InlineSettingAccessor {
    param([byte[]]$Bytes, $PeInfo, $Context, [int64]$TargetRva, [switch]$Registration, [switch]$LegacyListPlayer)

    $range = Get-BinaryPatchFunctionRange $Bytes $PeInfo $Context $TargetRva
    if ($range.Length -ne 2 -or $range[0] -ne $TargetRva) { return $false }
    $start = Get-PEOffsetFromRva $PeInfo.Sections $TargetRva
    if ($null -eq $start) { return $false }
    if ($PeInfo.Architecture -eq 'x64') {
        $hex = if ($Registration) { '48 8B 98 80 00 00 00' } else { 'FF D3 80 78 01 00 74 03 44 8A 30' }
    }
    elseif ($LegacyListPlayer -and $Registration) { $hex = '13 41 40 F9 F4 03 05 2A' }
    else {
        $hex = if ($Registration) { 'E8 02 40 F9 13 41 40 F9' } else { '80 02 3F D6 08 04 40 39 48 00 00 34 13 00 40 39' }
    }
    $pattern = Convert-HexStringToBytes $hex
    $length = $range[1] - $TargetRva
    $offset = [BinaryScannerV5]::FindBytes($Bytes, $pattern, $start, $length)
    if ($offset -lt 0) { return $false }
    if ($LegacyListPlayer -and -not $Registration) {
        $returnBool = Convert-HexStringToBytes 'E0 03 13 2A FF 43 01 91'
        return [BinaryScannerV5]::FindBytes($Bytes, $returnBool, $start, $length) -gt $offset
    }
    return $true
}

function Find-InlineCrossfadePatchLocations {
    param([byte[]]$Bytes, $PeInfo)

    if ($PeInfo.Architecture -notin 'x64', 'ARM64') { throw "Unsupported crossfade architecture $($PeInfo.Architecture)" }
    $context = Get-BinaryPatchContext $PeInfo
    $owner = 'core-playback-setup'
    $eq = @(Find-InlineSettingCalls $Bytes $PeInfo $context 'use_playback_settings_equalizer' $owner)
    if ($eq.Count -ne 1 -or $eq[0].State -ne 'Original' -or
        -not (Test-InlineSettingAccessor $Bytes $PeInfo $context $eq[0].TargetRva)) { throw 'Unrecognized equalizer setting reader' }

    # Only the playback setup reads both settings through the same boolean accessor
    $readerRva = $eq[0].TargetRva
    $fade = @(Find-InlineSettingCalls $Bytes $PeInfo $context 'crossfade_enabled' $owner $eq[0].FunctionRva)
    if ($fade.Count -ne 1 -or ($fade[0].State -ne 'Patched' -and $fade[0].TargetRva -ne $readerRva)) {
        throw 'Unrecognized playback crossfade reader'
    }

    $readers = @()
    $registrations = 0
    foreach ($site in (Find-InlineSettingCalls $Bytes $PeInfo $context 'enable_list_player' 'core-list-player')) {
        if ($site.State -eq 'Patched' -or $site.TargetRva -eq $readerRva) { $readers += $site }
        elseif (Test-InlineSettingAccessor $Bytes $PeInfo $context $site.TargetRva -Registration) { $registrations++ }
        else { throw 'Unrecognized ListPlayer accessor' }
    }
    if ($readers.Count -eq 0 -or $registrations -ne 1) {
        throw "Expected ListPlayer readers and one registration, found $($readers.Count) and $registrations"
    }
    $fade[0]
    $readers
}

function Find-ListPlayerCrossfadePatchLocations {
    param([byte[]]$Bytes, $PeInfo)

    $arm = $PeInfo.Architecture -eq 'ARM64'
    if ($arm) {
        $section, $sectionRva, $sectionSize = 0x248F400, 0x24C4000, 0x200
        $runtimeTable, $tableSize, $tablePadding = 0x232A200, 0x100E90, 24
        $pages = 0xAC,0xC4,0xE4,0x120,0x151,0x1AC
        $expected = '1048e9c0b27b9ea7cd02fef81a134da6991fe6ad485f4b970462fe3184f306ad','5b3fe0cb44c8e27374113d1fd9ebbdbeac2e37fec5296b379a14d400f172b6e4'
        $enable = 0xAC4738,0xE433F4
        $enabledBytes = [BitConverter]::GetBytes(0x52800020)
        $context, $pair, $register, $endpoint = 0xC42788,0xC427D0,0xC42714,0xC4C56C
        $pairEntry, $registerEntry, $endpointEntry = 104,216,252
        $payload = 'gCcA+QABH9YJwEs5Pw0AcYECAFQAYAGRCShBqT+RAPEBAgBUX5EA8cMBAFQJAED5iQEAtAqw/7BK4QaRKwFA+UwBQPl/AQzrwQAAVCthQPhMYUD4fwEM6+AXnxrAA1/W4AMfKsADX9b9e76p/QMAkdUCALTl//+XgAIANOADFari//+XIAIANOADE6rhAxWqSBq1l6ABADaAJ0D5CABA+eFDAJEIbUD5AAE/1gkgQDnJAAA0CQBA+T8BAPFtAABU4AMfKgMAABTgAxOqDRq1l/17wqjAA1/W/Xu/qf0DAJEAAT/W4AMTqmgCQPkIzUD5AAE/1v17wajAA1/W/Xu9qf0DAJEfAQDxbQUAVImuQPkpBQC14AMUqsD//5fABAA0iRJA+YkE+LeKwkA5CgEANIoWQPlKAQnr5gMAVMQDAFTLAkD5fwVK62wDAFQJAwC0ygJA+UoBCqvmAgBUSgEJq6YCAFSrA0D5bAVA+U08/5CtgTORnwEN6+EBAFRroUH5awVA+WwBQPlrCUD56hcA+eqjAJHsKwGp6xMA+eBDAJGBYgHRPSOel2AAADfoAx+qAgAAFMgCQPmIYgD5/XvDqMADX9Y='
    } else {
        $section, $sectionRva, $sectionSize = 0x29A4400, 0x29D9000, 0x141200
        $runtimeTable, $tableSize, $tablePadding = 0x21FB8B0, 0x140E98, 0
        $pages = 0xAA,0xC3,0xC4,0xE4,0x124,0x154
        $expected = '71227e016d635b0f482f495737fddc7b2cc16407577f6e03156c129a23434a4b','efd96d9a4f59fab562bd3736f3dada4f7228c350b4fbe28ce28caa90002aed61'
        $enable = 0xE47C4E,0xAA2FEF
        $enabledBytes = [byte[]](0xB0,1,0x90,0x90,0x90)
        $context, $pair, $register, $endpoint = 0xC386D6,0xC3872F,0xC38673,0xC44086
        $pairEntry, $registerEntry, $endpointEntry = 73,194,221
        $payload = 'SImNsAAAAP+gAAEAAEiDeRAkdTJIg3kYJHIrSIsJSIXJdCNIuHNwb3RpZnk6SDkBdRSBeQh0cmFjdQtmgXkMazp1A7ABwzPAw0iD7DhIhdt0Y4C/8AIAAAN1WkiNT1joqf///4TAdE2Au/ACAAADdURIjUtY6JP///+EwHQ3SIvPSIvT6OeShv6EwHQoSIuNsAAAAEiLAUiNVCQg/5DYAAAAgHgIAHQNSIM4AH4HM8BIg8Q4w0iLz+gfkob+SIPEOMNIg+wo/5D4AQAASIvLSIsB/5CYAQAASIPEKMNIg+xISIXAD46FAAAASIO/WAEAAAB1e0iLz+gR////hMB0b0iLTyBIhcl4ZoB/MAB0E0iLRyhIK8FwV3hVSNHoSDsGfE1Ihcl0REiLBkgDwHBASAPBcDtIiUQkOEmLVCQISIsCSIlEJCBIjUQkOEiJRCQoSItCEEiJRCQwSI1MJCBIjVeo6Am1Jv6EwHUEM8DrA0iLBkiJh8AAAABIg8RIwwAAAQQBAARiAAABBAEABEIAAAEEAQAEggAA'
    }
    $sourceEnd = $section - 128
    $repeat = $Bytes.Length -eq $section + $sectionSize
    if (!$repeat -and $Bytes.Length -notin $sourceEnd, $section) { throw "Unknown $($PeInfo.Architecture) ListPlayer layout" }

    # Check the PE headers, affected player functions and original exception table together
    $proof = [IO.MemoryStream]::new()
    try {
        $proof.Write($Bytes, 0, 0x190)
        $proof.Write($Bytes, 0x194, 0x4C)
        $proof.Write($Bytes, 0x1E8, 0x218)
        foreach ($page in $pages) {
            $proof.Write($Bytes, $page * 65536, 65536)
        }
        $proof.Write($Bytes, $runtimeTable, $tableSize + $tablePadding)
        if ($repeat) { $proof.Write($Bytes, $sourceEnd, $Bytes.Length - $sourceEnd) }
        $proof.Position = 0
        $digest = (Get-FileHash -InputStream $proof -Algorithm SHA256 -ErrorAction Stop).Hash
    } finally { $proof.Dispose() }
    if ($digest -ne $expected[[int]$repeat] -or ($Bytes.Length -eq $section -and
            -not [BinaryScannerV5]::MatchBytes($Bytes, $sourceEnd, [byte[]]::new(128)))) { throw "Unrecognized $($PeInfo.Architecture) Crossfade code or section layout" }

    function New-CrossfadeLocation([int]$At, $After, [string]$Name) {
        if ($After -isnot [byte[]]) {
            [byte[]]$After = foreach ($field in $After) { [BitConverter]::GetBytes($field) }
        }
        $before = if (!$repeat -and $At -lt $Bytes.Length) { [byte[]]$Bytes[$At..($At + $After.Length - 1)] }
        [pscustomobject]@{
            Architecture = $PeInfo.Architecture; PatchName = "crossfade_enabled.$Name"; PatchOffset = $At
            State = if ($repeat) { 'Patched' } else { 'Original' }
            OriginalBytes = $before
            PatchedBytes = $After
        }
    }
    function New-CrossfadeCall([int]$At, [int]$Target, [string]$Name, [int]$Width = 6) {
        $bias = $PeInfo.CodeSection.VirtualAddress - $PeInfo.CodeSection.RawPtr
        if ($arm) { [byte[]]$call = New-Arm64BranchBytes ($At + $bias) ($sectionRva + $Target) -Link }
        else {
            $call = [byte[]](@(0xE8,0,0,0,0) + @(0x90) * ($Width - 5))
            [BitConverter]::GetBytes([int]($sectionRva + $Target - $At - $bias - 5)).CopyTo($call, 1)
        }
        New-CrossfadeLocation $At $call $Name
    }
    foreach ($at in $enable) { New-CrossfadeLocation $at $enabledBytes 'enable' }
    New-CrossfadeCall $context 0 'context'
    New-CrossfadeCall $pair $pairEntry 'music_pair' 5
    New-CrossfadeCall $register $registerEntry 'register_duration'
    New-CrossfadeCall $endpoint $endpointEntry 'track_endpoint' 7
    if ($repeat) { return }

    $code = [Convert]::FromBase64String($payload)
    $pad = $section - $Bytes.Length
    $tail = [byte[]]::new($pad + $sectionSize)
    $code.CopyTo($tail, $pad)
    $header = $PeInfo.OptionalHeaderOffset
    $virtualSize = $code.Length
    if ($arm) {
        # The existing ARM64 exception table has room for three packed unwind records
        $frames = ($sectionRva + $pairEntry),0x1600071,($sectionRva + $registerEntry),0xE00025,($sectionRva + $endpointEntry),0x1E000C9
        New-CrossfadeLocation ($runtimeTable + $tableSize) $frames 'runtime_functions'
        New-CrossfadeLocation 0x2C0 ($tableSize + $tablePadding) 'pdata_size'
        New-CrossfadeLocation ($header + 140) ($tableSize + $tablePadding) 'exception_size'
    } else {
        # The x64 table must move to keep the runtime function records contiguous
        [byte[]]$frames = @(
            $pairEntry, $registerEntry, 384
            $registerEntry, $endpointEntry, 392
            $endpointEntry, 382, 400
        ).ForEach({ [BitConverter]::GetBytes($sectionRva + $_) })
        $tableLength = $tableSize + $frames.Length
        $virtualSize += $tableLength
        [Buffer]::BlockCopy($Bytes, $runtimeTable, $tail, $pad + $code.Length, $tableSize)
        $frames.CopyTo($tail, $pad + $code.Length + $tableSize)
        New-CrossfadeLocation ($header + 136) @(($sectionRva + $code.Length), $tableLength) 'exception_directory'
    }

    New-CrossfadeLocation ($PeInfo.FileHeaderOffset + 2) ([uint16]8) 'section_count'
    New-CrossfadeLocation ($header + 4) ([int](Read-PEUInt32 $Bytes ($header + 4)) + $sectionSize) 'code_size'
    New-CrossfadeLocation ($header + 56) ($sectionRva + (($virtualSize + 4095) -band -4096)) 'image_size'
    New-CrossfadeLocation ($header + 64) 0 'checksum'
    New-CrossfadeLocation 0x358 ([Text.Encoding]::ASCII.GetBytes('.sxcfade')) 'section_name'
    New-CrossfadeLocation 0x360 @($virtualSize, $sectionRva, $sectionSize, $section) 'section_layout'
    New-CrossfadeLocation 0x37C 0x60000020 'section_flags'
    New-CrossfadeLocation $Bytes.Length $tail 'section'
}

function Set-CrossfadeEnabledBinaryPatch {
    [CmdletBinding()]
    param (
        [string]$FilePath,
        [Parameter(Mandatory = $true)]
        [version]$TargetVersion
    )

    return Invoke-VerifiedBinaryPatch `
        -FilePath $FilePath `
        -PatchName 'crossfade_enabled' `
        -Locator {
            param([byte[]]$Bytes, [object]$PeInfo)
            if ($PeInfo.Architecture -in 'x64', 'ARM64' -and $TargetVersion -ge [version]'1.3.14') {
                return Find-ListPlayerCrossfadePatchLocations $Bytes $PeInfo
            }
            if ($TargetVersion -ge [version]'1.3.11') {
                return Find-InlineCrossfadePatchLocations $Bytes $PeInfo
            }
            Find-CrossfadeEnabledBinaryPatchLocation -Bytes $Bytes -PeInfo $PeInfo
            if ($TargetVersion -ge [version]'1.2.98') {
                switch ($PeInfo.Architecture) {
                    'x64' { Find-X64ListPlayerBinaryPatchLocation -Bytes $Bytes -PeInfo $PeInfo }
                    'ARM64' { Find-Arm64ListPlayerBinaryPatchLocations -Bytes $Bytes -PeInfo $PeInfo }
                }
            }
        } `
        -DescribeLocation {
            param([object]$Location)
            if ($null -eq $Location.FunctionRva) { return }
            $name = if ($Location.PatchName) { $Location.PatchName } else { 'crossfade_enabled' }
            Write-Verbose ("{0} {1} function RVA 0x{2:X}, references {3}" -f
                $name, $Location.Architecture, $Location.FunctionRva, $Location.AnchorRefCount)
        }
}

function Remove-Sign {
    [CmdletBinding()]
    param([string]$filePath)
    try {
        $bytes = [System.IO.File]::ReadAllBytes($filePath)
        $peInfo = Get-PEFileInfo -Bytes $bytes
        if ($peInfo.DataDirectoryOffset -eq $null) {
            Write-Warning "Unsupported architecture type ($($peInfo.MachineType.ToString('X'))) in file '$(Split-Path $filePath -Leaf)'."
            return $false
        }
        $dataDirectoryOffsetWithinOptionalHeader = $peInfo.DataDirectoryOffset
        $securityDirectoryIndex = 4
        $certificateTableEntryOffset = $peInfo.OptionalHeaderOffset + $dataDirectoryOffsetWithinOptionalHeader + ($securityDirectoryIndex * 8)
        if ($certificateTableEntryOffset + 8 -gt $bytes.Length) {
            Write-Warning "Could not find Data Directory in file '$(Split-Path $filePath -Leaf)'. Header is corrupted or has non-standard format."
            return $false
        }
        $rva = [System.BitConverter]::ToUInt32($bytes, $certificateTableEntryOffset)
        $size = [System.BitConverter]::ToUInt32($bytes, $certificateTableEntryOffset + 4)
        if ($rva -eq 0 -and $size -eq 0) {
            Write-Host "Signature in file '$(Split-Path $filePath -Leaf)' is already absent." -ForegroundColor Yellow
            return $true
        }
        for ($i = 0; $i -lt 8; $i++) {
            $bytes[$certificateTableEntryOffset + $i] = 0
        }
        [System.IO.File]::WriteAllBytes($filePath, $bytes)
        return $true
    }
    catch {
        if ($_.Exception.Message -eq 'Invalid PE file') {
            Write-Warning "File '$(Split-Path $filePath -Leaf)' is not a valid PE file."
        }
        else {
            Write-Error "Error processing file '$filePath': $_"
        }
        return $false
    }
}

function Remove-Signature-FromFiles {
    [CmdletBinding()]
    param([string[]]$fileNames)
    foreach ($fileName in $fileNames) {
        $fullPath = Join-Path -Path $spotifyDirectory -ChildPath $fileName
        if (-not (Test-Path $fullPath)) {
            Write-Error "File not found: $fullPath"
            Stop-Script
        }
        try {
            Write-Verbose "Processing file: $fileName"
            if (Remove-Sign -filePath $fullPath) {
                Write-Verbose "  -> Signature entry successfully zeroed."
            }
        }
        catch {
            Write-Error "Failed to process file '$fileName': $_"
            Stop-Script
        }
    }
}


function Update-ZipEntry {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [System.IO.Compression.ZipArchive]$archive,
        [Parameter(Mandatory)]
        [string]$entryName,
        [string]$newEntryName = $null,
        [string]$prepend = $null,
        [scriptblock]$contentTransform = $null
    )

    $entry = $archive.GetEntry($entryName)
    if ($entry) {
        Write-Verbose "Updating entry: $entryName"
        $streamReader = $null
        $content = ''
        try {
            $streamReader = New-Object System.IO.StreamReader($entry.Open(), [System.Text.Encoding]::UTF8)
            $content = $streamReader.ReadToEnd()
        }
        finally {
            if ($null -ne $streamReader) {
                $streamReader.Close()
            }
        }

        $entry.Delete()

        if ($prepend) { $content = "$prepend`n$content" }
        if ($contentTransform) { $content = & $contentTransform $content }

        $finalEntryName = if ($newEntryName) { $newEntryName } else { $entryName }
        Write-Verbose "Creating new entry: $finalEntryName"

        $newEntry = $archive.CreateEntry($finalEntryName)
        $streamWriter = $null
        try {
            $streamWriter = New-Object System.IO.StreamWriter($newEntry.Open(), [System.Text.Encoding]::UTF8)
            $streamWriter.Write($content)
            $streamWriter.Flush()
        }
        finally {
            if ($null -ne $streamWriter) {
                $streamWriter.Close()
            }
        }
        Write-Verbose "Entry $finalEntryName updated successfully."
    }
    else {
        Write-Warning "Entry '$entryName' not found in archive."
    }
}


function Get-SpotXResources {
    param([version]$TargetVersion, [string]$DownloadFolder)

    $patches = Get-PatchesJson -LocalPath $CustomPatchesPath
    if ($patches -isnot [PSCustomObject] -or $patches.others -isnot [PSCustomObject]) {
        throw 'Failed to load a valid patches.json'
    }

    $resources = [ordered]@{
        Patches = $patches
        Translation = $null
        CheckVersion = $null
        Section = $null
        Goofy = $null
        LyricsRules = $null
        LyricsColors = $null
        Login = $null
    }

    if ($langCode -eq 'ru' -and $TargetVersion -ge [version]'1.1.92.644') {
        $translation = Get -Url (Get-Link -e '/patches/Augmented%20translation/ru.json')
        if ($translation -is [PSCustomObject]) { $resources.Translation = $translation }
        else { Write-Warning 'Additional Russian translation is unavailable, skipping it' }
    }

    $needsSection = $podcast_off -or $adsections_off -or ($canvashome_off -and $TargetVersion -gt [version]'1.2.44.405')
    $optionalFiles = @(
        @{ Name = 'CheckVersion'; Path = '/js-helper/checkVersion.js'; Enabled = !$sendversion_off },
        @{ Name = 'Section'; Path = '/js-helper/sectionBlock.js'; Enabled = $needsSection },
        @{ Name = 'Goofy'; Path = '/js-helper/goofyHistory.js'; Enabled = $urlform_goofy -and $idbox_goofy },
        @{ Name = 'LyricsRules'; Path = '/css-helper/lyrics-color/rules.css'; Enabled = [bool]$lyrics_stat },
        @{ Name = 'LyricsColors'; Path = '/css-helper/lyrics-color/colors.css'; Enabled = [bool]$lyrics_stat }
    )
    foreach ($file in $optionalFiles) {
        if (!$file.Enabled) { continue }
        $content = Get -Url (Get-Link -e $file.Path)
        if ($content -is [string] -and ![string]::IsNullOrWhiteSpace($content)) {
            $resources[$file.Name] = $content
        }
        else {
            Write-Warning ("Optional resource is unavailable, skipping it: {0}" -f $file.Path)
        }
    }
    if (!$resources.LyricsRules -or !$resources.LyricsColors) {
        $resources.LyricsRules = $null
        $resources.LyricsColors = $null
    }

    if ($TargetVersion -ge [version]'1.1.87.612' -and $TargetVersion -le [version]'1.2.5.1006') {
        $loginPath = Join-Path $DownloadFolder 'login.spa'
        $null = Get -Url (Get-Link -e '/res/login.spa') -OutputPath $loginPath
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $archive = $null
        try {
            $archive = [IO.Compression.ZipFile]::OpenRead($loginPath)
            if ($archive.Entries.Count -eq 0) { throw 'Downloaded login.spa is empty' }
            foreach ($entry in $archive.Entries) {
                $stream = $entry.Open()
                try { $stream.CopyTo([IO.Stream]::Null) }
                finally { $stream.Dispose() }
            }
        }
        finally {
            if ($null -ne $archive) { $archive.Dispose() }
        }
        $resources.Login = [IO.File]::ReadAllBytes($loginPath)
    }

    return [PSCustomObject]$resources
}

function Get-PEFileArchitecture {
    param([string]$Path)

    $reader = [IO.BinaryReader]::new([IO.File]::OpenRead($Path))
    try {
        $length = $reader.BaseStream.Length
        if ($length -ge 64) {
            $reader.BaseStream.Position = 0x3C
            $pe = [long]$reader.ReadUInt32()
            if ($pe + 24 -le $length) {
                $reader.BaseStream.Position = $pe + 6
                $sections = $reader.ReadUInt16()
                $reader.BaseStream.Position = $pe + 20
                $optionalSize = $reader.ReadUInt16()
                # The parser reads ImageBase even if the declared optional header is shorter
                $headerEnd = $pe + 24 + [Math]::Max(32, $optionalSize + 40 * $sections)
                $length = [Math]::Min($length, [Math]::Max(64L, $headerEnd))
            }
        }
        $reader.BaseStream.Position = 0
        return (Get-PEFileInfo -Bytes ($reader.ReadBytes([int]$length))).Architecture
    }
    finally { $reader.Dispose() }
}

function Test-SpotifyInstall {
    param([string]$Directory, [version]$ExpectedVersion, [string]$ExpectedArchitecture)

    $requiredFiles = @('Spotify.exe', 'Apps\xpui.spa')
    if ($ExpectedVersion -ge [version]'1.2.70.253') { $requiredFiles += 'Spotify.dll', 'chrome_elf.dll' }
    if ($ExpectedVersion -ge [version]'1.2.84.476') { $requiredFiles += 'uninstall.exe' }
    foreach ($name in $requiredFiles) {
        $path = Join-Path $Directory $name
        if (!(Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0) {
            throw "Extracted Spotify file is missing or empty: $name"
        }
    }

    $executable = Join-Path $Directory 'Spotify.exe'
    $actualVersion = Get-SpotifyVersionNumber -SpotifyVersion (Get-Item -LiteralPath $executable).VersionInfo.FileVersion
    if ($actualVersion -ne $ExpectedVersion) {
        throw "Extracted Spotify version mismatch: expected $ExpectedVersion, got $actualVersion"
    }
    $architecture = Get-PEFileArchitecture -Path $executable
    if ($architecture -ine $ExpectedArchitecture) {
        throw "Extracted Spotify architecture mismatch: expected $ExpectedArchitecture, got $architecture"
    }

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = $null
    try {
        $archive = [IO.Compression.ZipFile]::OpenRead((Join-Path $Directory 'Apps\xpui.spa'))
        $requiredEntries = @('index.html')
        if ($null -ne $archive.GetEntry('xpui.js')) {
            $requiredEntries += 'xpui.js', 'xpui.css'
        }
        else {
            $requiredEntries += 'xpui-snapshot.js', 'xpui-snapshot.css'
            $snapshots = @('v8_context_snapshot.bin', 'v8_context_snapshot.arm64.bin') | Where-Object {
                $path = Join-Path $Directory $_
                (Test-Path -LiteralPath $path -PathType Leaf) -and (Get-Item -LiteralPath $path).Length -gt 0
            }
            if (!$snapshots) { throw 'Extracted Spotify V8 snapshot is missing or empty' }
        }
        foreach ($name in $requiredEntries) {
            $entry = $archive.GetEntry($name)
            if ($null -eq $entry -or $entry.Length -eq 0) { throw "Extracted xpui.spa entry is missing or empty: $name" }
        }
        foreach ($entry in $archive.Entries) {
            $stream = $entry.Open()
            try { $stream.CopyTo([IO.Stream]::Null) }
            finally { $stream.Dispose() }
        }
    }
    finally {
        if ($null -ne $archive) { $archive.Dispose() }
    }
}

function Expand-SpotifyInstaller {
    param([string]$DownloadFolder, [version]$ExpectedVersion, [string]$ExpectedArchitecture)

    $setupExe = Join-Path $DownloadFolder 'SpotifySetup.exe'
    $destination = Join-Path $DownloadFolder 'client'
    $process = $null
    try {
        $process = Start-Process -FilePath $setupExe -ArgumentList ('/extract "{0}"' -f $destination) `
            -Wait -PassThru -WindowStyle Hidden -ErrorAction Stop
        if ($process.ExitCode -ne 0) { throw "Spotify extraction failed with exit code $($process.ExitCode)" }
    }
    catch {
        $_.Exception.Data['InstallerPath'] = $setupExe
        $_.Exception.Data['InstallerCommand'] = ('Extract Spotify {0} ({1}): "{2}" /extract "{3}"' -f
            $ExpectedVersion, $ExpectedArchitecture, $setupExe, $destination)
        throw
    }
    finally {
        if ($null -ne $process) { $process.Dispose() }
    }
    Test-SpotifyInstall -Directory $destination -ExpectedVersion $ExpectedVersion -ExpectedArchitecture $ExpectedArchitecture
    return $destination
}

function Write-SpotifyInstallFailure {
    param([System.Exception]$Exception, [string]$Step)

    Write-Warning $Exception.Message
    $cause = $Exception.GetBaseException()
    if ($cause -is [ComponentModel.Win32Exception]) {
        Write-Warning ("Win32 error: {0}" -f $cause.NativeErrorCode)
    }

    $installerPath = $Exception.Data['InstallerPath']
    if (!$installerPath) {
        Write-Warning ("Step: {0}" -f $Step)
        return
    }

    Write-Warning $Exception.Data['InstallerCommand']
    $stream = $null
    try {
        $stream = [IO.File]::OpenRead($installerPath)
        $hash = Get-FileHash -InputStream $stream -Algorithm SHA256 -ErrorAction Stop
        Write-Warning ("Installer: {0} bytes, SHA-256: {1}" -f $stream.Length, $hash.Hash)
    }
    catch {
        Write-Warning ("Could not read installer for SHA-256: {0}" -f $_.Exception.GetBaseException().Message)
    }
    finally {
        if ($null -ne $stream) { $stream.Dispose() }
    }
}

function Register-SpotifyInstall {
    param([string]$Directory, [version]$InstalledVersion)

    $executable = Join-Path $Directory 'Spotify.exe'
    $uninstallCommand = if ($InstalledVersion -ge [version]'1.2.84.476') {
        '"{0}"' -f (Join-Path $Directory 'uninstall.exe')
    }
    else { '"{0}" /uninstall' -f $executable }
    $registryPath = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Spotify'
    if (!(Test-Path -LiteralPath $registryPath)) {
        $null = New-Item -Path $registryPath -Force -ErrorAction Stop
    }
    $values = @{
        DisplayName = 'Spotify'
        DisplayVersion = $InstalledVersion.ToString()
        DisplayIcon = '"{0}",0' -f $executable
        Publisher = 'Spotify AB'
        UninstallString = $uninstallCommand
        URLInfoAbout = 'https://www.spotify.com'
    }
    foreach ($name in $values.Keys) {
        $null = New-ItemProperty -LiteralPath $registryPath -Name $name -Value $values[$name] -PropertyType String -Force -ErrorAction Stop
    }
}

$stageStatus = $null
$installStep = 'Create temporary directory'
try {
    $tempDirectory = Join-Path ([IO.Path]::GetTempPath()) ('SpotX_Temp-' + [Guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path $tempDirectory -ErrorAction Stop
    $installStep = 'Load SpotX resources'
    $resources = Get-SpotXResources -TargetVersion ([version]$offline) -DownloadFolder $tempDirectory
    $webjson = $resources.Patches
    $webjsonru = $resources.Translation
    $ru = $null -ne $webjsonru

    if ($installSpotify) {
        $installStep = $lang.DownSpoti
        $stageStatus = Start-ConsoleStage -Message $lang.DownSpoti -Version $online
        $architecture = Get-SpotifyInstallerArchitecture -SystemArchitecture $systemArchitecture `
            -SpotifyVersion ([version]$online) -LastX86SupportedVersion $last_x86
        downloadSp -DownloadFolder $tempDirectory
        Stop-ConsoleStage
        Write-Host
    }

    # Store detection runs before /extract in the Spotify installer
    if ($uninstallStoreSpotify) {
        $installStep = if ($confirm_uninstall_ms_spoti) { $lang.MsSpoti3 } else { $lang.MsSpoti4 }
        Kill-Spotify
        $previousProgressPreference = $ProgressPreference
        try {
            $ProgressPreference = 'SilentlyContinue'
            $stageStatus = Start-ConsoleStage -Message ([string]$installStep).TrimEnd('.', [char]0x2026)
            Write-Host
            Get-AppxPackage -Name SpotifyAB.SpotifyMusic | Remove-AppxPackage -ErrorAction Stop
        }
        finally {
            Stop-ConsoleStage
            $ProgressPreference = $previousProgressPreference
        }
    }

    if ($installSpotify) {
        $installStep = 'Extract and verify Spotify files'
        $stageStatus = Start-ConsoleStage -Message $lang.InstallSpoti
        $preparedClient = Expand-SpotifyInstaller -DownloadFolder $tempDirectory `
            -ExpectedVersion ([version]$online) -ExpectedArchitecture $architecture
        Write-Host
    }

    if (!$uninstallStoreSpotify) {
        $installStep = 'Stop Spotify'
        Kill-Spotify
    }

    if ($installSpotify) {
        $installStep = 'Unlock Spotify update folder'
        $null = Unlock-Folder
        if ($uninstallSpotify) {
            $installStep = $lang.DelSpotify
            if ($stageStatus) { $stageStatus.Pause() }
            $installStatus = $stageStatus
            $stageStatus = $null
            try {
                $stageStatus = Start-ConsoleStage -Message ([string]$lang.DelSpotify).TrimEnd('.', [char]0x2026)
                Write-Host
                Invoke-SpotifyUninstall -InstalledVersion $installedVersion
            }
            finally {
                Stop-ConsoleStage
                $stageStatus = $installStatus
            }
            if ($stageStatus) { $stageStatus.Resume() }
        }
        $installStep = "Replace Spotify files in $spotifyDirectory"
        $destination = [IO.Path]::GetFullPath($spotifyDirectory)
        $destinationPrefix = $destination.TrimEnd('\') + '\'
        if (Test-Path -LiteralPath $destination) {
            foreach ($item in Get-ChildItem -LiteralPath $destination -Force -ErrorAction Stop) {
                if ($item.Name -in @('Users', 'prefs')) { continue }
                if (!$item.FullName.StartsWith($destinationPrefix, [StringComparison]::OrdinalIgnoreCase)) {
                    throw "Unexpected Spotify cleanup path: $($item.FullName)"
                }
                Remove-Item -LiteralPath $item.FullName -Recurse -Force -ErrorAction Stop
            }
        }
        else { $null = New-Item -ItemType Directory -Path $destination -ErrorAction Stop }
        $preparedPrefix = [IO.Path]::GetFullPath($preparedClient).TrimEnd('\') + '\'
        foreach ($item in Get-ChildItem -LiteralPath $preparedClient -Force -ErrorAction Stop) {
            if (!$item.FullName.StartsWith($preparedPrefix, [StringComparison]::OrdinalIgnoreCase)) {
                throw "Unexpected Spotify staging path: $($item.FullName)"
            }
            if (!$uninstallSpotify -and $item.Name -in @('Users', 'prefs') -and
                (Test-Path -LiteralPath (Join-Path $destination $item.Name))) { continue }
            Move-Item -LiteralPath $item.FullName -Destination $destination -Force -ErrorAction Stop
        }
        $offline = (Get-Item -LiteralPath $spotifyExecutable -ErrorAction Stop).VersionInfo.FileVersion
        $installStep = 'Register Spotify installation'
        Register-SpotifyInstall -Directory $destination -InstalledVersion ([version]$offline)
        Stop-ConsoleStage
    }

    if ($installSpotify -and $not_block_update -and (Test-Path -LiteralPath $exe_bak)) {
        $installStep = "Restore Spotify executable from $exe_bak"
        $offline_bak = (Get-Item -LiteralPath $exe_bak -ErrorAction Stop).VersionInfo.FileVersion
        if ($offline -eq $offline_bak) {
            Remove-Item -LiteralPath $spotifyExecutable -Force -ErrorAction Stop
            Rename-Item -LiteralPath $exe_bak -NewName $spotifyExecutable -ErrorAction Stop
        }
    }
}
catch {
    Stop-ConsoleStage
    Write-SpotifyInstallFailure -Exception $_.Exception -Step $installStep
    Stop-Script
}
finally {
    Stop-ConsoleStage
    Remove-TempDirectory -Directory $tempDirectory
    $tempDirectory = $null
}

if ($no_shortcut) {
    try {
        $desktop_folder = DesktopFolder
        if (-not $desktop_folder) { throw 'Desktop folder was not found' }
        $desktopShortcut = Join-Path $desktop_folder 'Spotify.lnk'
        if (Test-Path -LiteralPath $desktopShortcut -ErrorAction Stop) {
            Remove-Item -LiteralPath $desktopShortcut -Force -ErrorAction Stop
        }
    }
    catch {
        Write-Warning ("Desktop shortcut removal failed: {0}" -f $_.Exception.Message) -WarningAction Continue
    }
}

$xpui_js_patch = Join-Path (Join-Path (Join-Path $spotifyDirectory 'Apps') 'xpui') 'xpui.js'
$test_spa = Test-Path -Path $xpui_spa_patch
$test_js = Test-Path -Path $xpui_js_patch

if ($test_spa -and $test_js) {
    Write-Host ($lang).Error -ForegroundColor Red
    Write-Host ($lang).FileLocBroken
    Stop-Script
}

if ($test_js) {

    do {
        $ch = Read-Host -Prompt ($lang).Spicetify
        Write-Host
        if (!($ch -eq 'n' -or $ch -eq 'y')) { incorrectValue }
    }
    while ($ch -notmatch '^y$|^n$')

    if ($ch -eq 'y') {
        $Url = "https://telegra.ph/SpotX-FAQ-09-19#Can-I-use-SpotX-and-Spicetify-together?"
        Start-Process $Url
    }

    Stop-Script
}

if (!($test_js) -and !($test_spa)) {
    Write-Host "xpui.spa not found, reinstall Spotify"
    Stop-Script
}

$stageStatus = Start-ConsoleStage -Message ([string]$lang.ModSpoti).TrimEnd('.', [char]0x2026)
Write-Host
try {
    if ($test_spa) {

        Add-Type -Assembly 'System.IO.Compression.FileSystem'

        # Check for the presence of xpui.js in the xpui.spa archive

        $archive_spa = $null
        $xpuiJsEntry = $null
        $v8_snapshot = $null
        $archiveError = $null

        try {
            $archive_spa = [System.IO.Compression.ZipFile]::OpenRead($xpui_spa_patch)
            $xpuiJsEntry = $archive_spa.GetEntry('xpui.js')
            $xpuiSnapshotEntry = $archive_spa.GetEntry('xpui-snapshot.js')

            if (($null -eq $xpuiJsEntry) -and ($null -ne $xpuiSnapshotEntry)) {

                $snapshot_x64 = Join-Path $spotifyDirectory 'v8_context_snapshot.bin'
                $snapshot_arm64 = Join-Path $spotifyDirectory 'v8_context_snapshot.arm64.bin'

                $v8_snapshot = switch ($true) {
                    { Test-Path $snapshot_x64 } { $snapshot_x64; break }
                    { Test-Path $snapshot_arm64 } { $snapshot_arm64; break }
                    default { $null }
                }

                if ($v8_snapshot) {
                    $modules = Extract-WebpackModules -InputFile $v8_snapshot

                    $archive_spa.Dispose()
                    $archive_spa = [System.IO.Compression.ZipFile]::Open($xpui_spa_patch, [System.IO.Compression.ZipArchiveMode]::Update)

                    Update-ZipEntry -archive $archive_spa -entryName 'xpui-snapshot.js' -prepend $modules -newEntryName 'xpui.js' -Verbose:$VerbosePreference

                    Update-ZipEntry -archive $archive_spa -entryName 'xpui-snapshot.css' -newEntryName 'xpui.css' -Verbose:$VerbosePreference

                    Update-ZipEntry -archive $archive_spa -entryName 'index.html' -contentTransform {
                        param($c)
                        $c = $c -replace 'xpui-snapshot.js', 'xpui.js'
                        $c = $c -replace 'xpui-snapshot.css', 'xpui.css'
                        return $c
                    } -Verbose:$VerbosePreference
                }

            }
        }
        catch {
            $archiveError = $_.Exception
        }
        finally {
            if ($null -ne $archive_spa) {
                $archive_spa.Dispose()
            }
        }

        if ($archiveError) {
            Stop-BrokenSpotifyFiles -Details "Error: $($archiveError.Message)"
        }

        if (-not $v8_snapshot -and $null -eq $xpuiJsEntry) {
            Write-Warning "v8_context_snapshot file not found, cannot create xpui.js"
            Stop-Script
        }

        $bak_spa = Join-Path (Join-Path $spotifyDirectory 'Apps') 'xpui.bak'
        $test_bak_spa = Test-Path -Path $bak_spa

        # Make a backup copy of xpui.spa if it is original
        $zip = $null
        $reader = $null

        try {
            $zip = [System.IO.Compression.ZipFile]::Open($xpui_spa_patch, 'update')
            $entry = $zip.GetEntry('xpui.js')
            if ($null -eq $entry) { throw "Archive entry not found: xpui.js" }

            $reader = New-Object System.IO.StreamReader($entry.Open())
            $patched_by_spotx = $reader.ReadToEnd()
        }
        catch {
            Stop-BrokenSpotifyFiles -Details "Error: $($_.Exception.Message)"
        }
        finally {
            if ($null -ne $reader) { $reader.Dispose() }
            if ($null -ne $zip) { $zip.Dispose() }
        }


        if ($offline -ge [version]'1.2.70.253') {

            $spotify_binary_bak = $dll_bak
            $spotify_binary = $spotifyDll
        }
        else {
            $spotify_binary_bak = $exe_bak
            $spotify_binary = $spotifyExecutable
        }

        If ($patched_by_spotx -match 'patched by spotx') {
            if ($test_bak_spa) {
                Remove-Item $xpui_spa_patch -Recurse -Force
                Rename-Item $bak_spa $xpui_spa_patch

                if (Test-Path -Path $spotify_binary_bak) {
                    Remove-Item $spotify_binary -Recurse -Force
                    Rename-Item $spotify_binary_bak $spotify_binary
                }
                if ($spotify_binary_bak -eq $dll_bak) {

                    if (Test-Path -Path $exe_bak) {
                        Remove-Item $spotifyExecutable -Recurse -Force
                        Rename-Item $exe_bak $spotifyExecutable
                    }
                    else {
                        $binary_exe_bak = [System.IO.Path]::GetFileName($exe_bak)
                        Write-Warning ("Backup copy {0} not found. Please reinstall Spotify and run SpotX again" -f $binary_exe_bak)
                        if (-not $no_pause) { Stop-ConsoleStage; Pause }
                        Exit
                    }

                    if (Test-Path -Path $chrome_elf_bak) {
                        Remove-Item $chrome_elf -Recurse -Force
                        Rename-Item $chrome_elf_bak $chrome_elf
                    }
                    else {
                        $binary_chrome_elf_bak = [System.IO.Path]::GetFileName($chrome_elf_bak)
                        Write-Warning ("Backup copy {0} not found. Please reinstall Spotify and run SpotX again" -f $binary_chrome_elf_bak)
                        if (-not $no_pause) { Stop-ConsoleStage; Pause }
                        Exit
                    }

                }
            }
            else {
                Write-Host ($lang).NoRestore`n
                if (-not $no_pause) { Stop-ConsoleStage; Pause }
                Exit
            }

        }
        Copy-Item $xpui_spa_patch $bak_spa

        if ($spotify_binary_bak -eq $dll_bak) {
            Copy-Item $spotifyExecutable $exe_bak
            Copy-Item $chrome_elf $chrome_elf_bak

        }

        # Remove all languages except En and Ru from xpui.spa
        if ($ru) {
            $null = [Reflection.Assembly]::LoadWithPartialName('System.IO.Compression')
            $stream = $null
            $zip_xpui = $null

            try {
                $stream = New-Object IO.FileStream($xpui_spa_patch, [IO.FileMode]::Open)
                $mode = [IO.Compression.ZipArchiveMode]::Update
                $zip_xpui = New-Object IO.Compression.ZipArchive($stream, $mode)

                ($zip_xpui.Entries | Where-Object { $_.FullName -match "i18n" -and $_.FullName -inotmatch "(ru|en.json|longest)" }) | foreach { $_.Delete() }
            }
            catch {
                Stop-BrokenSpotifyFiles -Details "Error: $($_.Exception.Message)"
            }
            finally {
                if ($null -ne $zip_xpui) { $zip_xpui.Dispose() }
                if ($null -ne $stream) { $stream.Dispose() }
            }
        }

        # Full screen mode activation and removing "Upgrade to premium" menu, upgrade button, disabling a playlist sponsor
        if (!($premium)) {
            extract -counts 'one' -method 'zip' -name 'xpui.js' -helper 'OffadsonFullscreen'
        }

        # Forced exp
        extract -counts 'one' -method 'zip' -name 'xpui.js' -helper 'ForcedExp' -add $webjson.others.byspotx.add

        # Send new versions
        if (!($sendversion_off)) {
            $checkVersion = $resources.CheckVersion

            if ($checkVersion -ne $null) {
                injection -p $xpui_spa_patch -f "spotx-helper" -n "checkVersion.js" -c $checkVersion
            }
        }

        # Hiding Ad-like sections or turn off podcasts from the homepage
        if ($podcast_off -or $adsections_off -or $canvashome_off) {

            $section = $resources.Section

            if ($section -ne $null) {

                $calltype = switch ($true) {
                    ($podcast_off -and $adsections_off -and $canvashome_off) { "'all'"; break }
                    ($podcast_off -and $adsections_off) { "['podcast', 'section']"; break }
                    ($podcast_off -and $canvashome_off) { "['podcast', 'canvas']"; break }
                    ($adsections_off -and $canvashome_off) { "['section', 'canvas']"; break }
                    $podcast_off { "'podcast'"; break }
                    $adsections_off { "'section'"; break }
                    $canvashome_off { "'canvas'"; break }
                    default { $null }
                }

                if (!($calltype -eq "'canvas'" -and [version]$offline -le [version]"1.2.44.405")) {
                    $section = $section -replace "sectionBlock\(data, ''\)", "sectionBlock(data, $calltype)"
                    injection -p $xpui_spa_patch -f "spotx-helper" -n "sectionBlock.js" -c $section
                }
            }

        }

        # goofy History
        if ($urlform_goofy -and $idbox_goofy) {

            $goofy = $resources.Goofy

            if ($goofy -ne $null) {

                injection -p $xpui_spa_patch -f "spotx-helper" -n "goofyHistory.js" -c $goofy
            }
        }

        # Static color for lyrics
        if ($lyrics_stat -and $resources.LyricsRules -and $resources.LyricsColors) {
            $rulesContent = $resources.LyricsRules
            $colorsContent = $resources.LyricsColors

            $colorsContent = $colorsContent -replace '{{past}}', "$($webjson.others.themelyrics.theme.$lyrics_stat.pasttext)"
            $colorsContent = $colorsContent -replace '{{current}}', "$($webjson.others.themelyrics.theme.$lyrics_stat.current)"
            $colorsContent = $colorsContent -replace '{{next}}', "$($webjson.others.themelyrics.theme.$lyrics_stat.next)"
            $colorsContent = $colorsContent -replace '{{hover}}', "$($webjson.others.themelyrics.theme.$lyrics_stat.hover)"
            $colorsContent = $colorsContent -replace '{{background}}', "$($webjson.others.themelyrics.theme.$lyrics_stat.background)"
            $colorsContent = $colorsContent -replace '{{musixmatch}}', "$($webjson.others.themelyrics.theme.$lyrics_stat.maxmatch)"

            injection -p $xpui_spa_patch -f "spotx-helper/lyrics-color" -n @("rules.css", "colors.css") -c @($rulesContent, $colorsContent) -i "rules.css"

        }
        extract -counts 'one' -method 'zip' -name 'home-v2.js' -helper 'HomeV2-js'
        extract -counts 'one' -method 'zip' -name 'xpui-pip-mini-player.js' -helper 'Fixjs'
        extract -counts 'one' -method 'zip' -name 'xpui.js' -helper 'VariousofXpui-js'

        if ([version]$offline -ge [version]"1.1.85.884" -and [version]$offline -le [version]"1.2.57.463") {

            if ([version]$offline -ge [version]"1.2.45.454") { $typefile = "xpui.js" }

            else { $typefile = "xpui-routes-search.js" }

            extract -counts 'one' -method 'zip' -name $typefile -helper "Fixjs"
        }


        if ($devtools -and [version]$offline -ge [version]"1.2.35.663") {
            extract -counts 'one' -method 'zip' -name 'xpui-routes-desktop-settings.js' -helper 'Dev'
        }

        # Hide Collaborators icon
        if (!($hide_col_icon_off) -and !($exp_spotify)) {
            extract -counts 'one' -method 'zip' -name 'xpui-routes-playlist.js' -helper 'Collaborators'
        }

        # Add discriptions (xpui-desktop-modals.js)
        extract -counts 'one' -method 'zip' -name 'xpui-desktop-modals.js' -helper 'Discriptions'

        # Disable Sentry
        if ( [version]$offline -le [version]"1.2.56.502" ) {
            $fileName = 'vendor~xpui.js'

        }
        else { $fileName = 'xpui.js' }

        extract -counts 'one' -method 'zip' -name $fileName -helper 'DisableSentry'

        # Minification of all *.js
        extract -counts 'more' -name '*.js' -helper 'MinJs'

        # xpui.css
        if (!($premium)) {
            # Hide download block
            if ([version]$offline -ge [version]"1.2.30.1135") {
                $css += $webjson.others.downloadquality.add
            }
            # Hide download icon on different pages
            $css += $webjson.others.downloadicon.add
            # Hide submenu item "download"
            $css += $webjson.others.submenudownload.add
            # Hide very high quality streaming
            if ([version]$offline -le [version]"1.2.29.605") {
                $css += $webjson.others.veryhighstream.add
            }
        }
        # block subfeeds
        if ($calltype -match "all" -or $calltype -match "podcast") {
            $css += $webjson.others.block_subfeeds.add
        }
        # scrollbar indent fixes
        $css += $webjson.others.'fix-scrollbar'.add

        if ($null -ne $css ) { extract -counts 'one' -method 'zip' -name 'xpui.css' -add $css }

        # Old UI fix
        extract -counts 'one' -method 'zip' -name 'xpui.css' -helper "FixCss"

        # Remove RTL and minification of all *.css
        extract -counts 'more' -name '*.css' -helper 'Cssmin'

        # Licenses HTML minification

        $licensesFileName = if ([version]$offline -ge [version]'1.2.93') { 'ui-licenses.html' } else { 'licenses.html' }
        extract -counts 'one' -method 'zip' -name $licensesFileName -helper 'HtmlLicMin'
        # blank.html minification
        extract -counts 'one' -method 'zip' -name 'blank.html' -helper 'HtmlBlank'

        if ($ru) {
            # Additional translation of the ru.json file
            extract -counts 'more' -name '*ru.json' -helper 'RuTranslate'
        }
        # Minification of all *.json
        extract -counts 'more' -name '*.json' -helper 'MinJson'

        if ($patched_by_spotx.StartsWith('var __webpack_modules__={')) {
            # Skip snapshot creation in Spicetify
            Get-ChildItem -LiteralPath $spotifyDirectory -Filter 'v8_context_snapshot*.bin' -File |
                Rename-Item -NewName { 'V' + $_.Name.Substring(1) } -ErrorAction Stop
        }
    }

    # Delete all files except "en" and "ru"
    if ($ru) {
        $patch_lang = "$spotifyDirectory\locales"
        Remove-Item $patch_lang -Exclude *en*, *ru* -Recurse
    }

    # Create a desktop shortcut
    $ErrorActionPreference = 'SilentlyContinue'

    if (!($no_shortcut)) {
        try {
            $desktop_folder = DesktopFolder
            if (-not $desktop_folder) { throw 'Desktop folder was not found' }
            $target = Join-Path $desktop_folder 'Spotify.lnk'
            if (!(Test-Path -LiteralPath $target -ErrorAction Stop)) {
                $WshShell = New-Object -ComObject WScript.Shell -ErrorAction Stop
                $Shortcut = $WshShell.CreateShortcut($target)
                $Shortcut.WorkingDirectory = $spotifyDirectory
                $Shortcut.TargetPath = $spotifyExecutable
                $Shortcut.Save()
            }
        }
        catch {
            Write-Warning ("Desktop shortcut creation failed: {0}" -f $_.Exception.Message) -WarningAction Continue
        }
    }

    # Create shortcut in start menu
    If (!(Test-Path $start_menu)) {
        $source = $spotifyExecutable
        $target = $start_menu
        $WorkingDir = $spotifyDirectory
        $WshShell = New-Object -comObject WScript.Shell
        $Shortcut = $WshShell.CreateShortcut($target)
        $Shortcut.WorkingDirectory = $WorkingDir
        $Shortcut.TargetPath = $source
        $Shortcut.Save()
    }

    if (Test-BinaryBackupNeeded -Path $spotify_binary -Patches $webjson.others.binary -Version $offline) {
        if (Test-Path -LiteralPath $spotify_binary_bak) {
            Remove-Item $spotify_binary_bak -Recurse -Force
            Start-Sleep -Milliseconds 150
        }
        copy-Item $spotify_binary $spotify_binary_bak
    }

    if (-not (Test-Path -LiteralPath $spotify_binary_bak)) {
        $name_binary = [System.IO.Path]::GetFileName($spotify_binary_bak)
        Write-Warning ("Backup copy {0} not found. Please reinstall Spotify and run SpotX again" -f $name_binary)
        if (-not $no_pause) { Stop-ConsoleStage; Pause }
        Exit
    }

    # disable signature verification
    if ($spotify_binary_bak -eq $dll_bak) {
        Reset-Dll-Sign -FilePath $spotifyDll

        $files = @("Spotify.dll", "Spotify.exe", "chrome_elf.dll")
        Remove-Signature-FromFiles $files
    }

    # binary patch
    extract -counts 'exe' -helper 'Binary'

    if ($spotify_binary_bak -eq $dll_bak -and !$premium -and [version]$offline -ge [version]'1.2.94') {
        $null = Set-BlockSlotsBinaryPatch -FilePath $spotifyDll
    }

    if ($spotify_binary_bak -eq $dll_bak -and !$premium -and [version]$offline -ge [version]'1.2.89') {
        $null = Set-CrossfadeEnabledBinaryPatch -FilePath $spotifyDll -TargetVersion ([version]$offline)
    }

    # fix login for old versions
    if ([version]$offline -ge [version]"1.1.87.612" -and [version]$offline -le [version]"1.2.5.1006") {
        $login_spa = Join-Path (Join-Path $spotifyDirectory 'Apps') 'login.spa'
        [IO.File]::WriteAllBytes($login_spa, $resources.Login)
    }

    # Disable Startup client
    if ($DisableStartup) {
        $prefsPath = Join-Path $spotifyDirectory 'prefs'
        $keyPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
        $keyName = "Spotify"

        # delete key in registry
        if (Get-ItemProperty -Path $keyPath -Name $keyName -ErrorAction SilentlyContinue) {
            Remove-ItemProperty -Path $keyPath -Name $keyName -Force
        }

        # create new prefs
        if (-not (Test-Path $prefsPath)) {
            $content = @"
app.autostart-configured=true
app.autostart-mode="off"
"@
            [System.IO.File]::WriteAllLines($prefsPath, $content, [System.Text.UTF8Encoding]::new($false))
        }

        # update prefs
        else {
            $content = [System.IO.File]::ReadAllText($prefsPath)
            if (-not $content.EndsWith("`n")) {
                $content += "`n"
            }
            $content += 'app.autostart-mode="off"'
            [System.IO.File]::WriteAllText($prefsPath, $content, [System.Text.UTF8Encoding]::new($false))
        }

    }
}
finally {
    Stop-ConsoleStage
}

# Start Spotify
if ($start_spoti) { Start-Process -WorkingDirectory $spotifyDirectory -FilePath $spotifyExecutable }

Write-Host ($lang).InstallComplete`n -ForegroundColor Green
