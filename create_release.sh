#!/usr/bin/env bash
# Script to create versioned releases for xmrig-cuda-overlay

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to display usage
usage() {
    cat << EOF
Usage: $0 <version> [release_message]

Create a git tag and prepare for GitHub release.

Arguments:
    version          Version number (e.g., 1.0.0, 1.2.3, 2.0.0-beta.1)
    release_message  Optional custom release message (multi-line supported)

Examples:
    $0 1.0.0
    $0 1.1.0 "Bug fixes and improvements"
    $0 2.0.0 "Major update with breaking changes"

Options:
    -h, --help      Show this help message
    -f, --force     Force delete existing tag if present (non-interactive)

The script will:
  1. Validate the version format
  2. Check if tag already exists
  3. Create annotated git tag
  4. Push tag to origin
  5. Provide instructions for creating GitHub release

EOF
    exit 0
}

# Parse arguments
FORCE=false
VERSION=""
RELEASE_MESSAGE=""

while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            usage
            ;;
        -f|--force)
            FORCE=true
            shift
            ;;
        *)
            if [[ -z "$VERSION" ]]; then
                VERSION="$1"
            else
                RELEASE_MESSAGE="$1"
            fi
            shift
            ;;
    esac
done

# Check if version is provided
if [[ -z "$VERSION" ]]; then
    echo -e "${RED}❌ Error: Version number required${NC}"
    echo
    usage
fi

# Validate version format (semantic versioning)
if ! [[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[a-zA-Z0-9.]+)?$ ]]; then
    echo -e "${RED}❌ Error: Invalid version format${NC}"
    echo "Version must follow semantic versioning: X.Y.Z or X.Y.Z-suffix"
    echo "Examples: 1.0.0, 1.2.3, 2.0.0-beta.1"
    exit 1
fi

# Add 'v' prefix if not present
if [[ "$VERSION" != v* ]]; then
    TAG="v${VERSION}"
else
    TAG="$VERSION"
    VERSION="${VERSION#v}"
fi

echo -e "${BLUE}🏷️  Creating ${TAG} tag and release${NC}"
echo "===================================="
echo

# Check if we're in the right directory
if [[ ! -f "flake.nix" ]] || [[ ! -f "overlay.nix" ]]; then
    echo -e "${RED}❌ Error: Run this script from the xmrig-cuda-overlay directory${NC}"
    exit 1
fi

# Check if there are uncommitted changes
if [[ -n $(git status -s) ]]; then
    echo -e "${YELLOW}⚠️  Warning: You have uncommitted changes${NC}"
    git status -s
    echo
    read -p "Continue anyway? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Exiting..."
        exit 0
    fi
fi

# Check if tag already exists
if git tag | grep -q "^${TAG}$"; then
    echo -e "${YELLOW}⚠️  Tag ${TAG} already exists locally${NC}"
    
    if [[ "$FORCE" == true ]]; then
        git tag -d "$TAG"
        echo -e "${GREEN}✓ Deleted local tag${NC}"
    else
        read -p "Delete and recreate? (y/N) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            git tag -d "$TAG"
            echo -e "${GREEN}✓ Deleted local tag${NC}"
        else
            echo "Exiting..."
            exit 0
        fi
    fi
fi

# Default release message if not provided
if [[ -z "$RELEASE_MESSAGE" ]]; then
    RELEASE_MESSAGE="Release ${TAG}

Please see the release notes for details."
fi

# Create annotated tag
echo -e "${BLUE}📝 Creating annotated tag ${TAG}...${NC}"
git tag -a "$TAG" -m "$RELEASE_MESSAGE"
echo -e "${GREEN}✓ Tag created${NC}"
echo

# Push tag to GitHub
echo -e "${BLUE}🚀 Pushing tag to GitHub...${NC}"
if git push origin "$TAG"; then
    echo -e "${GREEN}✓ Tag pushed successfully${NC}"
else
    echo -e "${RED}❌ Failed to push tag${NC}"
    echo "You may need to delete the remote tag first:"
    echo "  git push origin --delete $TAG"
    exit 1
fi
echo

# Show next steps
echo -e "${BLUE}📋 Next steps:${NC}"
echo
echo "Option 1: Create release via GitHub web interface"
echo "  → Go to: https://github.com/pliski/xmrig-cuda-overlay/releases/new"
echo "  → Select tag: ${TAG}"
echo "  → Title: ${TAG} - Release"
echo "  → Add release notes describing changes"
echo "  → Click 'Publish release'"
echo
echo "Option 2: Create release via GitHub CLI"
echo "  gh release create ${TAG} \\"
echo "    --title '${TAG} - Release' \\"
echo "    --notes 'Release notes here'"
echo
echo "  Or with generated notes:"
echo "  gh release create ${TAG} --generate-notes"
echo
echo -e "${GREEN}✨ Tag ${TAG} is ready!${NC}"
echo
echo "View all tags: git tag -l"
echo "Delete tag if needed: git tag -d ${TAG} && git push origin --delete ${TAG}"

