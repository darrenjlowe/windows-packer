# AGENTS.md - Windows Packer Project

This project builds Windows Server 2019 VM images using HashiCorp Packer with a multi-stage pipeline.

## Project Structure

- `Scripts/` - PowerShell provisioning scripts run inside VMs
- `default-base/` - Autounattend.xml for unattended Windows installation
- `Packer-Files/` - Packer JSON templates organized by platform/edition

## How It Works

### 3-Stage Build Pipeline

Each platform has 3 sequential Packer builds:

1. **base.json** - Boot from ISO, install Windows via Autounattend.xml
2. **updates.json** - Clone base VM, run PSWindowsUpdate (4 rounds + restarts)
3. **sysprep.json** - Clone updated VM, copy Post_Autounattend.xml, run sysprep

Each stage builds on the previous output (via `clone_from_vmcx_path`).

### Key Scripts

| Script | Purpose |
|--------|---------|
| `setup.ps1` | Enable WinRM, set network to Private, reset autologon |
| `install_windows_updates.ps1` | Install PSWindowsUpdate module, apply all patches |
| `Set-Sysprep.ps1` | Copy Post_Autounattend.xml to Panther folder |
| `PackerShutdown.bat` | Graceful shutdown with proper exit codes |

### Provisioners

The updates.json runs the update script 4 times with restarts between each to ensure all patches are applied (including nested updates).

## Common Tasks

### Adding a New Windows Version

1. Create `default-base/Windows-2022-Standard-GUI/` with Autounattend.xml
2. Create `Packer-Files/Windows-2022-HyperV-Standard-GUI/` with base/updates/sysprep JSONs
3. Update ISO path and checksum in base.json

### Modifying VM Specs

Edit variables in the JSON files:
- `cpus`, `memory`, `disk_size` for compute resources
- `switch_name` for Hyper-V networking
- `winrm_username`, `winrm_password` for access

### Troubleshooting

- Check `output-*/packer.log` for build errors
- WinRM issues: verify `setup.ps1` ran successfully
- Update failures: check PSWindowsUpdate module installation

## Commands

```bash
# Validate Packer template
packer validate ./Packer-Files/Windows-2019-HyperV-Standard-GUI/Windows-2019-hyperv-gui-base.json

# Build individual stage
packer build ./Packer-Files/Windows-2019-HyperV-Standard-GUI/Windows-2019-hyperv-gui-base.json
```
