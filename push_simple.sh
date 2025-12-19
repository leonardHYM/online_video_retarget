#!/bin/bash
# Simple approach: Include all code directly in your repository

if [ -z "$1" ]; then
    echo "Usage: ./push_simple.sh <your-github-repo-url>"
    echo ""
    echo "Example:"
    echo "  ./push_simple.sh https://github.com/YOUR_USERNAME/hybrIK_retarget.git"
    echo ""
    exit 1
fi

REPO_URL=$1
cd /home/ubuntu/projets/hybrIK_retarget

echo "======================================"
echo "方案A：简单方案 - 直接包含所有代码"
echo "======================================"
echo ""

# Step 1: Remove existing .git directories from subdirectories
echo "Step 1: 处理子目录的git仓库..."
if [ -d "GMR/.git" ]; then
    echo "  移除 GMR/.git (保留所有文件和修改)"
    rm -rf GMR/.git
fi

if [ -d "HybrIK/.git" ]; then
    echo "  移除 HybrIK/.git (保留所有文件和修改)"
    rm -rf HybrIK/.git
fi

echo "  ✓ 完成"
echo ""

# Step 2: Initialize main repository
echo "Step 2: 初始化主仓库..."
if [ ! -d ".git" ]; then
    git init
    echo "  ✓ Git仓库已初始化"
else
    echo "  ✓ Git仓库已存在"
fi
echo ""

# Step 3: Update .gitignore
echo "Step 3: 更新 .gitignore..."
cat > .gitignore << 'GITIGNORE_EOF'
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

# PyTorch models (too large for git)
*.pth
*.ckpt

# Generated outputs (optional - uncomment to exclude)
# *.pkl
# *.mp4
# *.avi
# GMR/output/
# HybrIK/res_*/

# Large data files
*.npy
GMR/model_files/
HybrIK/model_files/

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

# Body models (very large files)
**/body_models/smplx/
**/body_models/smpl/

# Cache
.cache/
GITIGNORE_EOF

echo "  ✓ .gitignore已更新"
echo ""

# Step 4: Add all files
echo "Step 4: 添加所有文件到Git..."
git add .

echo ""
echo "文件统计："
echo "  总文件数: $(git ls-files | wc -l)"
echo "  修改的文件: $(git diff --cached --name-only | wc -l)"
echo ""

# Step 5: Create commit
echo "Step 5: 创建提交..."
git commit -m "Initial commit: HybrIK real-time motion retargeting

Project Structure:
- HybrIK: Human pose estimation with SMPL-X
- GMR: General motion retargeting to humanoid robots

Key Features:
- Real-time video processing with decoupled threading
- 3x interpolation for performance optimization (5 → 15 FPS)
- SLERP quaternion interpolation for smooth motion
- Coordinate system transformation for proper visualization
- Support for multiple robot types (engineai_pm01, unitree_g1, etc.)

Modified Files:
GMR:
  - scripts/hybrik_to_robot_realtime.py (new)
  - scripts/hybrik_to_robot.py (new)
  - scripts/vis_robot_motion.py (coordinate fix)
  - general_motion_retargeting/*.py (scipy compatibility)
  - test_decoupled.sh (new)

HybrIK:
  - configs/smplx/*.yaml (fixed paths)
  - hybrik/models/layers/hrnet/hrnet_25d.py (compatibility)
  - hybrik/utils/presets/*.py (SMPL-X support)

Performance:
  - Baseline: 5.25 FPS (retargeting)
  - Effective: 15.8 FPS (with interpolation)
  - GPU: NVIDIA RTX 3090, CUDA 12.8
  - PyTorch: 2.4.1+cu121
"

echo "  ✓ 提交已创建"
echo ""

# Step 6: Add remote and push
echo "Step 6: 添加远程仓库..."
git remote remove origin 2>/dev/null
git remote add origin "$REPO_URL"
git branch -M main

echo "  ✓ 远程仓库已添加: $REPO_URL"
echo ""

echo "Step 7: 推送到GitHub..."
echo "注意：你可能需要输入GitHub凭证"
echo "  用户名: 你的GitHub用户名"
echo "  密码: Personal Access Token (不是密码!)"
echo ""
echo "如何获取Token: https://github.com/settings/tokens"
echo ""

git push -u origin main

if [ $? -eq 0 ]; then
    echo ""
    echo "======================================"
    echo "✓✓✓ 成功推送到GitHub！✓✓✓"
    echo "======================================"
    echo ""
    echo "你的仓库: $REPO_URL"
    echo ""
    echo "仓库内容:"
    echo "  ├── HybrIK/              (完整代码 + 你的修改)"
    echo "  ├── GMR/                 (完整代码 + 你的修改)"
    echo "  ├── README.md            (项目文档)"
    echo "  ├── .gitignore"
    echo "  └── push scripts"
    echo ""
    echo "克隆命令:"
    echo "  git clone $REPO_URL"
    echo "  cd hybrIK_retarget"
    echo "  # 然后按照README.md安装依赖"
    echo ""
else
    echo ""
    echo "======================================"
    echo "✗ 推送失败"
    echo "======================================"
    echo ""
    echo "可能的原因："
    echo "  1. 仓库URL不正确"
    echo "  2. 没有权限访问该仓库"
    echo "  3. 需要Personal Access Token而不是密码"
    echo ""
    echo "解决方案："
    echo "  1. 检查仓库URL是否正确"
    echo "  2. 创建Personal Access Token:"
    echo "     https://github.com/settings/tokens"
    echo "     勾选 'repo' 权限"
    echo "  3. 或者使用SSH:"
    echo "     git remote set-url origin git@github.com:YOUR_USERNAME/REPO_NAME.git"
    echo ""
fi
