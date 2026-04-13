# Windows Packer

Automated Windows Server 2019 VM image building using HashiCorp Packer.

## Overview

This project builds Windows Server 2019 VM images using a 3-stage pipeline:
1. **Base** - Installs Windows from ISO with Autounattend.xml
2. **Updates** - Applies all Windows updates via PSWindowsUpdate
3. **Sysprep** - Prepares the image for deployment

## Supported Platforms

- Hyper-V (primary - fully tested)
- VMware (partial support)
- QEMU (partial support)

## Supported Editions

- Windows 2019 Standard Core
- Windows 2019 Standard with Desktop Experience (GUI)

## Prerequisites

1. Install [Packer](https://www.packer.io/downloads)
2. Enable Hyper-V (Windows 10/11) or have VMware/QEMU available
3. Download Windows Server 2019 ISO

## Directory Structure

```
windows-packer/
├── Scripts/                    # Provisioning scripts
│   ├── setup.ps1              # WinRM config, network setup
│   ├── install_windows_updates.ps1  # Windows Update installation
│   ├── Set-Sysprep.ps1        # Sysprep preparation
│   └── PackerShutdown.bat    # Graceful shutdown script
├── default-base/              # Autounattend.xml files
│   ├── Windows-2019-Standard-GUI/
│   └── Windows-2019-Standard-Core/
├── Packer-Files/              # Packer templates
│   ├── Windows-2019-HyperV-Standard-GUI/
│   ├── Windows-2019-HyperV-Standard-Core/
│   ├── Windows-2019-VMW-Standard-GUI/
│   ├── Windows-2019-VMW-Standard-Core/
│   └── Windows-2019-QEMU-Standard-GUI/
│       └── Windows-2019-QEMU-Standard-Core/
└── output-*/                  # Built VM outputs
```

## Usage

### Setup

1. Create a Hyper-V external switch:
   ```powershell
   New-VMSwitch -Name "external_switch" -SwitchType External
   ```

2. Create ISO directory and add Windows ISO:
   ```
   ISO/Windows-2019/SW_DVD9_Win_Server_STD_CORE_2019_1809.2_64Bit_English_DC_STD_MLF_X22-18452.ISO
   ```

3. Update JSON files with your ISO path and settings

### Build (Hyper-V GUI)

```bash
# Stage 1: Base installation
packer build ./Packer-Files/Windows-2019-HyperV-Standard-GUI/Windows-2019-hyperv-gui-base.json

# Stage 2: Windows Updates
packer build ./Packer-Files/Windows-2019-HyperV-Standard-GUI/Windows-2019-hyperv-gui-updates.json

# Stage 3: Sysprep
packer build ./Packer-Files/Windows-2019-HyperV-Standard-GUI/Windows-2019-hyperv-gui-sysprep.json
```

### Build (Hyper-V Core)

```bash
packer build ./Packer-Files/Windows-2019-HyperV-Standard-Core/Windows-2019-hyperv-core-base.json
packer build ./Packer-Files/Windows-2019-HyperV-Standard-Core/Windows-2019-hyperv-core-updates.json
packer build ./Packer-Files/Windows-2019-HyperV-Standard-Core/Windows-2019-hyperv-core-sysprep.json
```

## Configuration

Key variables in JSON files:

| Variable | Description | Default |
|----------|-------------|---------|
| `iso_url` | Path to Windows ISO | `./ISO/Windows-2019/...` |
| `iso_checksum` | ISO SHA1 checksum | (varies) |
| `switch_name` | Hyper-V switch | `external_switch` |
| `winrm_username` | WinRM user | `Administrator` |
| `winrm_password` | WinRM password | `Test123456` |
| `cpus` | CPU cores | `4` |
| `memory` | RAM (MB) | `4096` |
| `disk_size` | Disk size (MB) | `81920` |

## Output

Built images are stored in:
- `output-windows-2019-hyperv-standard-gui-base/`
- `output-windows-2019-hyperv-standard-gui-updates/`
- `output-windows-2019-hyperv-standard-gui-sysprep/`

The final sysprep'd VM can be exported or captured as a template.
