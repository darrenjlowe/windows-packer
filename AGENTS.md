# AGENTS.md - Windows Packer Project

This project builds Windows VM images using HashiCorp Packer with a multi-stage pipeline.

## Project Structure

- `Scripts/` - PowerShell provisioning scripts run inside VMs
- `default-base/` - Autounattend.xml for unattended Windows installation
- `Packer-Files/` - Packer JSON templates organized by platform/edition

## How It Works

### 3-Stage Build Pipeline

```mermaid
flowchart TD
    subgraph Base["Stage 1: Base"]
        A[hyperv-iso] --> B[Autounattend.xml]
        B --> C[Windows Install]
        C --> D[output-os-base]
    end
    
    subgraph Updates["Stage 2: Updates"]
        E[hyperv-vmcx] --> F[Clone Base VM]
        F --> G[PSWindowsUpdate x4]
        G --> H[Restart]
        H --> I[output-os-updates]
    end
    
    subgraph Sysprep["Stage 3: Sysprep"]
        J[hyperv-vmcx] --> K[Clone Updates VM]
        K --> L[Set-Sysprep.ps1]
        L --> M[Sysprep]
        M --> N[output-os-sysprep]
    end
    
    D --> E
    I --> J
```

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
| `Install-Drivers.ps1` | Install custom drivers from floppy/ISO (Windows 11) |

### Provisioners

The updates.json runs the update script 4 times with restarts between each to ensure all patches are applied (including nested updates).

## Supported OS

| OS | Platform | Generation | Notes |
|----|----------|------------|-------|
| Windows Server 2019 | Hyper-V | Gen 1 | Standard Core & GUI |
| Windows 11 Pro | Hyper-V | Gen 2 | UEFI required |

### Generation Differences

- **Gen 1**: BIOS boot, IDE disk controller, legacy network adapter
- **Gen 2**: UEFI boot, SCSI disk controller, synthetic network adapter

### Adding Drivers

1. Create `drivers/` folder in the Packer-Files directory for your OS
2. Add `.inf` driver files to that folder
3. Add to `floppy_files` in base.json (for Windows install drivers):

```json
"floppy_files": [
  "default-base/Windows-11-Pro/Autounattend.xml",
  "scripts/setup.ps1",
  "Packer-Files/Windows-11-Pro-HyperV/drivers/"
]
```

4. Or add a provisioner in updates.json/sysprep.json to run `Install-Drivers.ps1`:

```json
{
  "type": "powershell",
  "script": "scripts/Install-Drivers.ps1",
  "elevated_user": "Administrator",
  "elevated_password": "Test123456"
}
```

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
