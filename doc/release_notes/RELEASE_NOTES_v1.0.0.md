# Release v1.0.0 - Initial Stable Release

## 🎉 First Official Release

This is the initial stable release of the XMRig CUDA overlay for NixOS.

## Features

- ✅ **Multi-Architecture Support**: Compiled for NVIDIA GPUs from Maxwell to Ada Lovelace
  - Compute 5.0: Maxwell (GTX 900 series)
  - Compute 6.1: Pascal (GTX 1060/1070/1080)
  - Compute 7.0: Volta (Titan V)
  - Compute 7.5: Turing (RTX 2000 series)
  - Compute 8.0: Ampere (RTX 3000 desktop)
  - Compute 8.6: Ampere (RTX 3000 mobile)
  - Compute 8.9: Ada Lovelace (RTX 4000 series)

- ✅ **GCC 12 Compatibility**: Uses GCC 12 for proper CUDA compilation with nvcc
- ✅ **XMRig CUDA Plugin v6.22.1**: Based on upstream version 6.22.1
- ✅ **Easy Integration**: Simple overlay import for NixOS configurations
- ✅ **Reproducible Builds**: Fully declarative with Nix flakes

## Installation

### In your NixOS flake:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    xmrig-cuda.url = "github:pliski/xmrig-cuda-overlay/v1.0.0";
  };

  outputs = { self, nixpkgs, xmrig-cuda, ... }: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      pkgs = import nixpkgs {
        overlays = [ xmrig-cuda.overlays.default ];
        config.allowUnfree = true;
      };
    };
  };
}
```

### Direct installation:

```bash
nix profile install github:pliski/xmrig-cuda-overlay/v1.0.0
```

## Requirements

- NixOS or Nix package manager with flakes enabled
- NVIDIA GPU (Maxwell architecture or newer)
- NVIDIA proprietary drivers installed
- `config.allowUnfree = true` in your nixpkgs configuration

## Technical Details

- **Package Version**: xmrig-cuda 6.22.2 (plugin v6.22.1)
- **Compiler**: GCC 12 (for CUDA compatibility)
- **CUDA Toolkit**: 12.8
- **Build System**: CMake
- **Output**: `libxmrig-cuda.so` library

## Known Issues

- None at this time

## Documentation

- [README.md](README.md) - Complete usage guide
- [PUBLISHING.md](PUBLISHING.md) - Publishing and maintenance guide

## Credits

- XMRig team for the excellent CUDA plugin
- NixOS community for the powerful package management system

## License

GPL-3.0-or-later (matching upstream XMRig CUDA license)

