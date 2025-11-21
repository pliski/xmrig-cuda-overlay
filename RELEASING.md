# Release Guide

This document explains how to create releases for the xmrig-cuda-overlay project.

## Quick Release

```bash
# Create and push a new release
./create_release.sh 1.0.0

# With custom message
./create_release.sh 1.1.0 "Bug fixes and performance improvements"

# Force recreate if tag exists
./create_release.sh 1.0.0 --force
```

## Semantic Versioning

We follow [Semantic Versioning](https://semver.org/):

- **MAJOR** (X.0.0): Breaking changes, incompatible API changes
- **MINOR** (x.Y.0): New features, backwards-compatible
- **PATCH** (x.y.Z): Bug fixes, backwards-compatible

### Examples

- `1.0.0` - Initial stable release
- `1.1.0` - Added support for new CUDA architecture
- `1.1.1` - Fixed build issue with GCC 13
- `2.0.0` - Changed overlay structure (breaking)
- `1.2.0-beta.1` - Beta release for testing

## Release Process

### 1. Prepare the Release

```bash
# Ensure you're on main branch
git checkout main
git pull origin main

# Check status
git status

# Update version references if needed (in README, etc.)
# Commit any final changes
git add .
git commit -m "Prepare for v1.1.0 release"
git push origin main
```

### 2. Create the Tag

```bash
# Basic release
./create_release.sh 1.1.0

# With detailed message
./create_release.sh 1.1.0 "Version 1.1.0 Release

New Features:
- Added support for CUDA 13.x
- Improved build performance

Bug Fixes:
- Fixed compatibility with GCC 13
- Resolved memory leak in build process"
```

### 3. Create GitHub Release

#### Option A: Via Web Interface (Recommended)

1. Go to: https://github.com/pliski/xmrig-cuda-overlay/releases/new
2. Select the tag you just created (e.g., `v1.1.0`)
3. Title: `v1.1.0 - Feature Release` (or appropriate title)
4. Description: Include release notes with:
   - New features
   - Bug fixes
   - Breaking changes (if any)
   - Upgrade instructions (if needed)
5. Check "Set as the latest release" (for stable releases)
6. Click "Publish release"

#### Option B: Via GitHub CLI

```bash
# With manual notes
gh release create v1.1.0 \
  --title "v1.1.0 - Feature Release" \
  --notes "Detailed release notes here"

# With auto-generated notes (from PR/commit messages)
gh release create v1.1.0 --generate-notes

# From a file
gh release create v1.1.0 \
  --title "v1.1.0 - Feature Release" \
  --notes-file RELEASE_NOTES.md
```

### 4. Verify the Release

```bash
# Test that users can access it
nix flake show github:pliski/xmrig-cuda-overlay
nix flake metadata github:pliski/xmrig-cuda-overlay/v1.1.0

# Test building from the tag
nix build github:pliski/xmrig-cuda-overlay/v1.1.0

# Check GitHub releases page
open https://github.com/pliski/xmrig-cuda-overlay/releases
```

## Release Checklist

Before creating a release:

- [ ] All changes committed and pushed to main
- [ ] Tests pass (if applicable)
- [ ] Documentation updated
- [ ] CHANGELOG.md updated (if you maintain one)
- [ ] No uncommitted changes
- [ ] Version number follows semantic versioning

After creating a release:

- [ ] Tag pushed to GitHub
- [ ] GitHub release created with notes
- [ ] Release appears on GitHub releases page
- [ ] `nix build github:pliski/xmrig-cuda-overlay/vX.Y.Z` works
- [ ] Announcement made (if appropriate)

## Release Notes Template

```markdown
# Release vX.Y.Z

## 🎉 What's New

- Feature 1: Description
- Feature 2: Description

## 🐛 Bug Fixes

- Fix 1: Description
- Fix 2: Description

## 🔧 Changes

- Change 1: Description
- Change 2: Description

## ⚠️ Breaking Changes

- Breaking change 1: Description and migration guide
- Breaking change 2: Description and migration guide

## 📦 Upgrading

Update your flake input:
\`\`\`nix
xmrig-cuda.url = "github:pliski/xmrig-cuda-overlay/vX.Y.Z";
\`\`\`

Or to always use latest:
\`\`\`nix
xmrig-cuda.url = "github:pliski/xmrig-cuda-overlay";
\`\`\`

Then run:
\`\`\`bash
nix flake update xmrig-cuda
sudo nixos-rebuild switch --flake .
\`\`\`

## 📋 Technical Details

- Package version: xmrig-cuda X.Y.Z
- Compiler: GCC 12
- CUDA: 12.8
- Supported architectures: 5.0-8.9

## 🙏 Credits

Thanks to all contributors!
```

## Managing Tags

### List all tags
```bash
git tag -l
```

### View tag details
```bash
git show v1.0.0
```

### Delete a tag (if needed)
```bash
# Delete locally
git tag -d v1.0.0

# Delete on GitHub
git push origin --delete v1.0.0
```

### Recreate a tag
```bash
# Delete old tag
git tag -d v1.0.0
git push origin --delete v1.0.0

# Create new tag
./create_release.sh 1.0.0 --force
```

## Pre-releases

For beta, alpha, or release candidate versions:

```bash
# Beta release
./create_release.sh 2.0.0-beta.1 "Beta release for testing"

# Alpha release
./create_release.sh 2.0.0-alpha.1 "Alpha release - unstable"

# Release candidate
./create_release.sh 2.0.0-rc.1 "Release candidate"
```

On GitHub, mark these as "Pre-release" when creating the release.

## Hotfix Releases

For urgent bug fixes:

1. Create hotfix branch: `git checkout -b hotfix/1.0.1`
2. Make fixes and commit
3. Merge to main: `git checkout main && git merge hotfix/1.0.1`
4. Create release: `./create_release.sh 1.0.1 "Hotfix: Critical bug fix"`
5. Delete hotfix branch: `git branch -d hotfix/1.0.1`

## Automation Ideas

Future improvements:
- Create a changelog generator
- Automate release notes from commit messages
- CI/CD pipeline to create releases automatically
- Automated testing before release

## Troubleshooting

### Tag already exists on remote
```bash
# Force push (use with caution!)
git push origin v1.0.0 --force
```

### Release failed to create
- Check you're logged in to GitHub CLI: `gh auth status`
- Check repository permissions
- Verify tag exists: `git tag -l`

### Users can't fetch the release
- Ensure repository is public
- Verify tag was pushed: `git ls-remote --tags origin`
- Check GitHub releases page

## Resources

- [Semantic Versioning](https://semver.org/)
- [GitHub Releases](https://docs.github.com/en/repositories/releasing-projects-on-github)
- [Git Tagging](https://git-scm.com/book/en/v2/Git-Basics-Tagging)
- [Nix Flakes](https://nixos.wiki/wiki/Flakes)

