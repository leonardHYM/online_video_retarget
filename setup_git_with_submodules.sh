#!/bin/bash
# Setup git repository with GMR and HybrIK as submodules

echo "======================================"
echo "Setup Git Repository with Submodules"
echo "======================================"
echo ""

if [ -z "$1" ]; then
    echo "Usage: ./setup_git_with_submodules.sh <your-github-repo-url>"
    echo ""
    echo "Example:"
    echo "  ./setup_git_with_submodules.sh https://github.com/YOUR_USERNAME/hybrIK_retarget.git"
    echo ""
    exit 1
fi

REPO_URL=$1
cd /home/ubuntu/projets/hybrIK_retarget

echo "Step 1: Backup and remove existing GMR and HybrIK directories..."
if [ -d "GMR" ]; then
    echo "  Backing up GMR to GMR_backup..."
    cp -r GMR GMR_backup
    rm -rf GMR
fi

if [ -d "HybrIK" ]; then
    echo "  Backing up HybrIK to HybrIK_backup..."
    cp -r HybrIK HybrIK_backup
    rm -rf HybrIK
fi

echo ""
echo "Step 2: Initialize git repository..."
git init

echo ""
echo "Step 3: Add GMR as submodule..."
git submodule add https://github.com/YanjieZe/GMR.git GMR

echo ""
echo "Step 4: Add HybrIK as submodule..."
# Note: Using the fork repository
git submodule add https://github.com/Jeff-sjtu/HybrIK.git HybrIK

echo ""
echo "Step 5: Restore your modifications..."
# Copy back modified files from backup
if [ -d "GMR_backup" ]; then
    echo "  Restoring GMR modifications..."
    # Copy modified scripts
    cp GMR_backup/scripts/hybrik_to_robot_realtime.py GMR/scripts/ 2>/dev/null || true
    cp GMR_backup/scripts/vis_robot_motion.py GMR/scripts/ 2>/dev/null || true
    cp GMR_backup/test_decoupled.sh GMR/ 2>/dev/null || true
    # Copy output directory
    cp -r GMR_backup/output GMR/ 2>/dev/null || true
fi

if [ -d "HybrIK_backup" ]; then
    echo "  Restoring HybrIK modifications..."
    # Copy modified config if any
    cp HybrIK_backup/configs/smplx/256x192_hrnet_smplx_kid.yaml HybrIK/configs/smplx/ 2>/dev/null || true
fi

echo ""
echo "Step 6: Create .gitignore for modified files..."
cat > .gitignore << 'EOF'
# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
build/
develop-eggs/
dist/
downloads/
eggs/
.eggs/
lib/
lib64/
parts/
sdist/
var/
wheels/
*.egg-info/
.installed.cfg
*.egg

# Virtual environments
venv/
ENV/
env/

# PyTorch models and outputs
*.pth
*.ckpt
*.pkl
*.npy

# Videos and outputs
*.mp4
*.avi
GMR/output/
GMR/videos/
HybrIK/examples/*.mp4

# Backups
*_backup/

# IDE
.vscode/
.idea/
*.swp
*.swo

# Logs
*.log
nohup.out

# OS
.DS_Store
Thumbs.db

# Body models (large files)
assets/body_models/
**/body_models/

# Cache
.cache/
EOF

echo ""
echo "Step 7: Add files to git..."
git add .gitignore
git add .gitmodules
git add README.md
git add push_to_github.sh
git add setup_git_with_submodules.sh

# Add modified files in submodules (tracked separately)
cd GMR
git add scripts/hybrik_to_robot_realtime.py scripts/vis_robot_motion.py test_decoupled.sh 2>/dev/null || true
cd ..

cd HybrIK
git add configs/smplx/256x192_hrnet_smplx_kid.yaml 2>/dev/null || true
cd ..

echo ""
echo "Step 8: Create initial commit..."
git commit -m "Initial commit: HybrIK retargeting project with submodules

- Add GMR (General Motion Retargeting) as submodule
- Add HybrIK as submodule
- Add custom scripts for real-time retargeting
- Add 3x interpolation for performance optimization
- Add coordinate system transformation
- Add documentation
"

echo ""
echo "Step 9: Add remote repository..."
git remote remove origin 2>/dev/null
git remote add origin "$REPO_URL"
git branch -M main

echo ""
echo "Step 10: Push to GitHub..."
git push -u origin main

if [ $? -eq 0 ]; then
    echo ""
    echo "======================================"
    echo "✓ Successfully pushed to GitHub!"
    echo "======================================"
    echo ""
    echo "Your repository structure:"
    echo "  hybrIK_retarget/          (your main repo)"
    echo "  ├── GMR/                  (submodule from YanjieZe/GMR)"
    echo "  ├── HybrIK/               (submodule from Jeff-sjtu/HybrIK)"
    echo "  ├── .gitignore"
    echo "  ├── README.md"
    echo "  └── setup scripts"
    echo ""
    echo "To clone your repo later:"
    echo "  git clone --recursive $REPO_URL"
    echo ""
    echo "Or:"
    echo "  git clone $REPO_URL"
    echo "  cd hybrIK_retarget"
    echo "  git submodule update --init --recursive"
    echo ""
else
    echo ""
    echo "✗ Push failed. Please check your credentials and try again."
fi
