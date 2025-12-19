# 如何上传到GitHub - 完整指南

## 📋 你的修改内容

### GMR修改：
- ✅ **新增文件**:
  - `scripts/hybrik_to_robot_realtime.py` - 实时处理脚本（含3x插值）
  - `scripts/hybrik_to_robot.py` - HybrIK集成脚本
  - `test_decoupled.sh` - 测试脚本
  - `HYBRIK_INTEGRATION.md`, `REALTIME_USAGE.md` 等文档

- ✅ **修改文件**:
  - `scripts/vis_robot_motion.py` - 添加坐标系转换
  - `general_motion_retargeting/rot_utils.py` - scipy兼容性
  - `general_motion_retargeting/utils/smpl.py` - SMPL-X转换函数
  - 其他兼容性修复

### HybrIK修改：
- ✅ **配置文件**: `configs/smplx/*.yaml` - 路径修复
- ✅ **兼容性修复**: `hybrik/models/`, `hybrik/utils/`
- ✅ **预训练模型**: `pretrained_models/hybrikx_hrnet.pth`

---

## 🚀 推荐方案：简单方案（方案A）

这个方案会把所有代码（包括GMR和HybrIK）打包到一个仓库中。

### 步骤1：在GitHub创建新仓库

1. 访问 https://github.com/new
2. 填写信息：
   ```
   Repository name: hybrIK_retarget
   Description: Real-time motion retargeting with HybrIK and 3x interpolation
   Public/Private: 根据需要选择
   ```
3. **不要勾选** "Initialize this repository with a README"
4. 点击 "Create repository"
5. **复制仓库URL**，例如：
   ```
   https://github.com/YOUR_USERNAME/hybrIK_retarget.git
   ```

### 步骤2：运行上传脚本

```bash
cd /home/ubuntu/projets/hybrIK_retarget

# 运行简单方案脚本（替换为你的仓库URL）
./push_simple.sh https://github.com/YOUR_USERNAME/hybrIK_retarget.git
```

### 步骤3：输入GitHub凭证

当提示输入凭证时：

**用户名**: 你的GitHub用户名

**密码**: ⚠️ 不是GitHub密码！需要使用 **Personal Access Token**

#### 如何创建Personal Access Token：

1. 访问 https://github.com/settings/tokens
2. 点击 "Generate new token" → "Generate new token (classic)"
3. 设置：
   - Note: `hybrIK_retarget upload`
   - Expiration: 选择时长（建议90天）
   - 勾选权限: ✅ **repo** (完整权限)
4. 点击 "Generate token"
5. **立即复制token**（只显示一次！）
6. 在终端粘贴这个token作为密码

---

## 📂 上传后的仓库结构

```
hybrIK_retarget/
├── README.md                          # 项目说明
├── .gitignore                         # 忽略规则
├── push_simple.sh                     # 上传脚本
│
├── HybrIK/                           # HybrIK完整代码
│   ├── configs/
│   │   └── smplx/
│   │       └── 256x192_hrnet_smplx_kid.yaml  # 你的修改
│   ├── hybrik/
│   │   ├── models/                   # 你的兼容性修复
│   │   └── utils/                    # 你的修改
│   ├── scripts/
│   │   └── demo_video_x.py
│   └── pretrained_models/            # ⚠️ 被排除（太大）
│       └── hybrikx_hrnet.pth         # 不会上传
│
└── GMR/                              # GMR完整代码
    ├── scripts/
    │   ├── hybrik_to_robot_realtime.py  # ✨ 你的新文件
    │   ├── hybrik_to_robot.py           # ✨ 你的新文件
    │   └── vis_robot_motion.py          # 你的修改
    ├── general_motion_retargeting/
    │   ├── rot_utils.py              # 你的修改
    │   └── utils/smpl.py             # 你的修改
    ├── test_decoupled.sh             # ✨ 你的测试脚本
    ├── HYBRIK_INTEGRATION.md         # ✨ 你的文档
    └── REALTIME_USAGE.md             # ✨ 你的文档
```

---

## ⚠️ 注意事项

### 不会上传的文件（在.gitignore中）：
- ❌ `*.pth` - 模型文件（358MB，太大）
- ❌ `*.pkl` - 输出数据
- ❌ `*.mp4` - 视频文件
- ❌ `model_files/` - 临时模型文件
- ❌ `body_models/` - SMPL-X模型

### 需要在README中说明的下载链接：
你应该在README中添加：
```markdown
## 下载预训练模型

请下载以下模型文件：

1. HybrIK模型: `hybrikx_hrnet.pth`
   - 下载链接: [提供链接或说明]
   - 放置位置: `HybrIK/pretrained_models/`

2. SMPL-X模型:
   - 下载链接: https://smpl-x.is.tue.mpg.de/
   - 放置位置: `GMR/assets/body_models/smplx/`
```

---

## 🔄 克隆你的仓库

其他人克隆你的仓库：

```bash
# 克隆
git clone https://github.com/YOUR_USERNAME/hybrIK_retarget.git
cd hybrIK_retarget

# 下载模型文件（需要手动）
# 按照README说明下载 hybrikx_hrnet.pth 等

# 安装依赖
conda create -n hybrik_retarget python=3.8
conda activate hybrik_retarget
pip install torch==2.4.1+cu121 --index-url https://download.pytorch.org/whl/cu121
cd HybrIK && pip install -e .
cd ../GMR && pip install -e .

# 运行测试
cd GMR
bash test_decoupled.sh
```

---

## 🆘 常见问题

### Q1: 推送失败，提示"Permission denied"
**A**: 使用Personal Access Token，不是GitHub密码

### Q2: 推送太慢
**A**: 检查网络，或使用SSH方式：
```bash
git remote set-url origin git@github.com:YOUR_USERNAME/hybrIK_retarget.git
git push -u origin main
```

### Q3: 想排除输出文件
**A**: 编辑`.gitignore`，取消注释这些行：
```
# *.pkl
# *.mp4
# GMR/output/
```

### Q4: 仓库太大
**A**: 模型文件已被排除。如果还是太大，检查：
```bash
du -sh * | sort -h
```

---

## 📞 需要帮助？

如果遇到问题：
1. 检查上面的常见问题
2. 查看终端错误信息
3. 确保GitHub仓库已创建
4. 确保Personal Access Token权限正确

---

## 快速命令

```bash
# 一键上传（记得替换URL）
cd /home/ubuntu/projets/hybrIK_retarget
./push_simple.sh https://github.com/YOUR_USERNAME/hybrIK_retarget.git
```
