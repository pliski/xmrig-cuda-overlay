# Publishing Guide: XMRig CUDA Overlay to GitHub

This guide walks you through publishing your Nix flake to GitHub and making it discoverable by the community.

## Step 1: Initialize Git Repository

```bash
cd /home/pliski/dev/nix/xmrig-cuda-overlay

# Initialize git
git init

# Add all files
git add .

# Create initial commit
git commit -m "Initial commit: XMRig CUDA overlay for NixOS

- Add overlay.nix with xmrig-cuda package definition
- Add flake.nix with outputs for easy consumption
- Support CUDA architectures 5.0-8.9 (Maxwell to Ada Lovelace)
- Include comprehensive documentation and examples"
```

## Step 2: Create GitHub Repository

### Via GitHub Web Interface

1. Go to [https://github.com/new](https://github.com/new)
2. Repository name: `xmrig-cuda-overlay`
3. Description: `Nix flake overlay for XMRig CUDA plugin - GPU mining on NixOS`
4. Make it **Public** (required for others to use it)
5. **Do NOT** initialize with README, .gitignore, or license (we already have these)
6. Click "Create repository"

### Via GitHub CLI (Alternative)

```bash
# Install GitHub CLI if needed
nix shell nixpkgs#gh

# Login to GitHub
gh auth login

# Create repository
gh repo create xmrig-cuda-overlay \
  --public \
  --source=. \
  --description="Nix flake overlay for XMRig CUDA plugin - GPU mining on NixOS"
```

## Step 3: Push to GitHub

```bash
# Add GitHub as remote
git remote add origin https://github.com/pliski/xmrig-cuda-overlay.git

# Or if using SSH:
# git remote add origin git@github.com:pliski/xmrig-cuda-overlay.git

# Push to GitHub
git push -u origin main

# If it says 'master' instead of 'main', either:
git branch -M main
git push -u origin main
```

## Step 4: Create a Release/Tag (Optional but Recommended)

Tags allow users to pin specific versions:

```bash
# Create and push a tag
git tag -a v1.0.0 -m "Release v1.0.0: Initial stable release"
git push origin v1.0.0
```

Or create a GitHub Release via web interface:
1. Go to your repo on GitHub
2. Click "Releases" → "Create a new release"
3. Tag: `v1.0.0`
4. Title: `v1.0.0 - Initial Release`
5. Description: Summarize features
6. Click "Publish release"

## Step 5: Update Your Main NixOS Flake

Now update `/home/pliski/dev/nix/nixos-dade/flake.nix`:

```nix
inputs = {
  nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";
  home-manager = {
    url = "github:nix-community/home-manager/release-25.05";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  # Change from local path to GitHub URL
  xmrig-cuda.url = "github:pliski/xmrig-cuda-overlay";
};
```

Then update the flake lock:

```bash
cd /home/pliski/dev/nix/nixos-dade
nix flake update xmrig-cuda
```

## Step 6: Test the Published Flake

Test that others can use your flake:

```bash
# Test direct build
nix build github:pliski/xmrig-cuda-overlay

# Test flake info
nix flake show github:pliski/xmrig-cuda-overlay

# Test installation
nix profile install github:pliski/xmrig-cuda-overlay
```

## Step 7: Make it Discoverable

### Add Topics to GitHub Repository

On GitHub, add these topics to your repo (Settings → Topics):
- `nix`
- `nixos`
- `flake`
- `overlay`
- `xmrig`
- `cuda`
- `mining`
- `cryptocurrency`

### Submit to Community Resources

1. **Nix Community Awesome Lists**
   - [Awesome Nix](https://github.com/nix-community/awesome-nix) - Submit a PR

2. **NixOS Discourse**
   - Post in [NixOS Discourse](https://discourse.nixos.org/) under "Links" category
   - Title: "XMRig CUDA Overlay - GPU mining support for NixOS"

3. **Reddit**
   - Share on [r/NixOS](https://reddit.com/r/NixOS)

4. **Social Media**
   - Share on Mastodon with #NixOS hashtag
   - Share on Twitter/X with #NixOS

### Example Announcement Post

```markdown
# XMRig CUDA Overlay for NixOS

I've published a Nix flake that packages the XMRig CUDA plugin for easy GPU mining on NixOS.

🔗 Repository: https://github.com/pliski/xmrig-cuda-overlay

Features:
- Supports NVIDIA GPUs from GTX 900 series to RTX 4000 series
- Simple flake integration
- Reproducible builds with proper CUDA toolchain

Usage:
```nix
{
  inputs.xmrig-cuda.url = "github:pliski/xmrig-cuda-overlay";
  outputs = { self, nixpkgs, xmrig-cuda, ... }: {
    overlays = [ xmrig-cuda.overlays.default ];
  };
}
```

Feedback and contributions welcome!
```

## Step 8: Maintain the Overlay

### Updating the Package

When upstream releases a new version:

```bash
cd /home/pliski/dev/nix/xmrig-cuda-overlay

# Edit overlay.nix
# Update version, rev, and sha256

# Test the build
nix build

# Commit and tag
git add overlay.nix
git commit -m "Update to xmrig-cuda 6.23.0"
git tag v1.1.0
git push origin main --tags
```

### Accepting Contributions

- Enable GitHub Issues for bug reports
- Review pull requests from community
- Keep README up-to-date with examples

## Optional: Add to NUR (Nix User Repository)

For even wider distribution, consider adding to [NUR](https://github.com/nix-community/NUR):

1. Fork NUR repository
2. Add your overlay to your personal NUR repo
3. Users can then access via `nur.repos.pliski.xmrig-cuda`

## Verification Checklist

Before announcing publicly:

- [ ] Repository is public on GitHub
- [ ] `nix flake show github:pliski/xmrig-cuda-overlay` works
- [ ] `nix build github:pliski/xmrig-cuda-overlay` succeeds
- [ ] README has clear installation instructions
- [ ] LICENSE file is present
- [ ] At least one release tag exists (v1.0.0)
- [ ] Repository has descriptive topics/tags
- [ ] Works on a fresh NixOS installation

## Getting Help

If you encounter issues:

1. Test locally first: `nix build /home/pliski/dev/nix/xmrig-cuda-overlay`
2. Check flake lock: `nix flake metadata github:pliski/xmrig-cuda-overlay`
3. Ask on NixOS Discourse or Matrix (#nix:nixos.org)

## Additional Resources

- [Nix Flakes Documentation](https://nixos.wiki/wiki/Flakes)
- [NixOS Overlays Manual](https://nixos.org/manual/nixpkgs/stable/#chap-overlays)
- [GitHub Packages Documentation](https://docs.github.com/en/packages)
- [Cachix - Binary Cache Hosting](https://cachix.org/) (optional, for faster builds)

---

**Congratulations!** Your overlay is now available to the entire NixOS community! 🎉

