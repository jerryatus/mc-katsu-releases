# mc-katsu CLI

Command-line client and agent daemon for macOS, Linux and Windows on AMD64 and ARM64.
[Download a release](https://github.com/jerryatus/mc-katsu-releases/releases/latest)
or use the installer for your platform. Both installers check the SHA-256 manifest
before unpacking the archive.

## macOS and Linux

```bash
curl -fsSL https://mc.katsu.site/install.sh | bash
```

If the installer prints a PATH command, run it in your current shell.
To install directly from GitHub, use the same script from the distribution repository.

```bash
curl -fsSL https://raw.githubusercontent.com/jerryatus/mc-katsu-releases/main/install.sh | bash
```

## Windows PowerShell

```powershell
irm https://mc.katsu.site/install.ps1 | iex
```

The [PowerShell installer](https://raw.githubusercontent.com/jerryatus/mc-katsu-releases/main/install.ps1) is also available directly from GitHub.

## Connect your machine

Sign in to an agent CLI such as Codex or Claude Code, then run the setup command from
your own workspace. For mc.katsu.site use the following commands.

```sh
mc-katsu version
mc-katsu setup self-host --server-url https://mc.katsu.site --app-url https://mc.katsu.site
mc-katsu daemon status
```

Setup opens the browser for authorization and starts the agent daemon on this machine.
To stop accepting work, run `mc-katsu daemon stop`.

mc-katsu is built on [Multica](https://github.com/multica-ai/multica).
See [LICENSE](LICENSE) and [NOTICE](NOTICE) for license terms and attribution.
