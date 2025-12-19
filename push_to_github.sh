#!/bin/bash
# Script to push hybrIK_retarget to GitHub

echo "======================================"
echo "Push hybrIK_retarget to GitHub"
echo "======================================"
echo ""

# Check if user provided GitHub repo URL
if [ -z "$1" ]; then
    echo "Usage: ./push_to_github.sh <your-github-repo-url>"
    echo ""
    echo "Example:"
    echo "  ./push_to_github.sh https://github.com/YOUR_USERNAME/hybrIK_retarget.git"
    echo ""
    echo "Steps:"
    echo "  1. Create a new repository on GitHub: https://github.com/new"
    echo "  2. Copy the repository URL (e.g., https://github.com/YOUR_USERNAME/REPO_NAME.git)"
    echo "  3. Run this script with the URL as argument"
    echo ""
    exit 1
fi

REPO_URL=$1

cd /home/ubuntu/projets/hybrIK_retarget

# Initialize git if not already done
if [ ! -d ".git" ]; then
    echo "Initializing git repository..."
    git init
    echo "✓ Git initialized"
else
    echo "✓ Git repository already exists"
fi

echo ""
echo "Adding files to git..."
git add .

echo ""
echo "Creating commit..."
git commit -m "Initial commit: HybrIK retargeting with 3x interpolation and coordinate fixes

Features:
- Real-time motion retargeting from HybrIK to humanoid robots
- 3x interpolation for performance optimization (5 FPS → 15 FPS effective)
- Decoupled video processing and retargeting with buffer
- Coordinate system transformation for proper visualization
- SLERP quaternion interpolation for smooth motion
- Support for multiple robot types (engineai_pm01, unitree_g1, etc.)
"

echo ""
echo "Adding remote repository..."
git remote remove origin 2>/dev/null  # Remove if exists
git remote add origin "$REPO_URL"
echo "✓ Remote added: $REPO_URL"

echo ""
echo "Setting main branch..."
git branch -M main

echo ""
echo "Pushing to GitHub..."
echo "Note: You may be asked to enter your GitHub username and password"
echo "      (For password, use a Personal Access Token, not your GitHub password)"
echo ""

git push -u origin main

if [ $? -eq 0 ]; then
    echo ""
    echo "======================================"
    echo "✓ Successfully pushed to GitHub!"
    echo "======================================"
    echo "Your repository: $REPO_URL"
    echo ""
else
    echo ""
    echo "======================================"
    echo "✗ Failed to push to GitHub"
    echo "======================================"
    echo "Possible issues:"
    echo "  1. Check if the repository URL is correct"
    echo "  2. Make sure you have access to the repository"
    echo "  3. If using HTTPS, you need a Personal Access Token:"
    echo "     https://github.com/settings/tokens"
    echo ""
    echo "Or try using SSH URL instead:"
    echo "  git remote set-url origin git@github.com:YOUR_USERNAME/REPO_NAME.git"
    echo ""
fi
