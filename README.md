# HybrIK Real-time Motion Retargeting

Real-time human motion capture and retargeting to humanoid robots using HybrIK and GMR (General Motion Retargeting).

## Features

- ✅ Real-time video processing with HybrIK pose estimation
- ✅ Motion retargeting to various humanoid robots (engineai_pm01, unitree_g1, etc.)
- ✅ **3x interpolation** for performance optimization (5 FPS → 15 FPS effective output)
- ✅ Decoupled processing with producer-consumer threading
- ✅ SLERP quaternion interpolation for smooth motion
- ✅ Coordinate system transformation for proper visualization
- ✅ Fast mode with optimized parameters

## Performance

- **Baseline FPS**: ~5.25 FPS (actual retargeting)
- **Effective FPS**: ~15.8 FPS (with 3x interpolation)
- **Processing**: Every 3rd frame + 2 interpolated frames
- **GPU**: Optimized for NVIDIA RTX 3090 (CUDA 12.8)

## Installation

### Prerequisites

```bash
# CUDA 12.x + PyTorch 2.4.1
conda create -n hybrik_retarget python=3.8
conda activate hybrik_retarget

# Install PyTorch with CUDA support
pip install torch==2.4.1 torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121

# Install dependencies
pip install scipy==1.10.1 numpy opencv-python smplx imageio mujoco
```

### Setup

```bash
cd hybrIK_retarget

# Install HybrIK
cd HybrIK
pip install -e .

# Install GMR
cd ../GMR
pip install -e .

# Download pretrained models
# Place hybrikx_hrnet.pth in HybrIK/pretrained_models/
```

## Usage

### Quick Start

```bash
cd GMR

# Run with default settings (3x interpolation, decoupled mode)
bash test_decoupled.sh
```

### Manual Run

```bash
# Real-time processing with interpolation
python scripts/hybrik_to_robot_realtime.py \
    --video-name ../HybrIK/examples/dance.mp4 \
    --robot engineai_pm01 \
    --hybrik-config ../HybrIK/configs/smplx/256x192_hrnet_smplx_kid.yaml \
    --hybrik-checkpoint ../HybrIK/pretrained_models/hybrikx_hrnet.pth \
    --fast-mode \
    --decoupled \
    --buffer-size 50 \
    --save-path output/motion.pkl

# Visualize with coordinate fix
python scripts/vis_robot_motion.py \
    --robot engineai_pm01 \
    --robot_motion_path output/motion.pkl \
    --record_video \
    --video_path output/motion.mp4 \
    --fix-coordinate
```

## Key Parameters

- `--fast-mode`: Enable fast processing (no-viz, no-flip-test, reduced IK iterations)
- `--decoupled`: Decouple video and retargeting with async buffer
- `--buffer-size`: Buffer size for decoupled mode (default: 50)
- `--skip-frames`: Process every Nth frame (default: 1, set to 3 for interpolation)
- `--max-ik-iter`: IK solver iterations (default: 10, fast-mode: 2)
- `--fix-coordinate`: Fix coordinate system in visualization (camera → world)

## Architecture

### Interpolation System

```
Video Thread:
  Frame 1 → HybrIK → Buffer
  Frame 4 → HybrIK → Buffer (skip 2, 3)
  Frame 7 → HybrIK → Buffer (skip 5, 6)
  ...

Retargeting Thread:
  Get Frame 1 → GMR → qpos[1]
  Get Frame 4 → GMR → qpos[4]
  → Interpolate: [qpos[1], interp[2], interp[3], qpos[4]]
  → Output 3x frames for every retarget
```

### Coordinate Transformation

- **Input**: HybrIK camera coordinates (Y-down, Z-forward)
- **Transform**: Rotate -90° around X-axis
- **Output**: World coordinates (Z-up, X-forward)
- **Height adjustment**: Align lowest point to ground (z=0)

## Project Structure

```
hybrIK_retarget/
├── HybrIK/                      # HybrIK pose estimation
│   ├── configs/smplx/           # SMPL-X configs
│   ├── pretrained_models/       # Model checkpoints
│   └── examples/                # Test videos
├── GMR/                         # Motion retargeting
│   ├── scripts/
│   │   ├── hybrik_to_robot_realtime.py  # Main processing
│   │   └── vis_robot_motion.py          # Visualization
│   ├── general_motion_retargeting/      # Core library
│   └── assets/                          # Robot URDFs
└── push_to_github.sh            # GitHub upload script
```

## Results

- **Input**: 1200 video frames (40 seconds @ 30 FPS)
- **Processing**: 400 frames retargeted (every 3rd frame)
- **Output**: 1198 frames (400 × 3 - 2)
- **Time**: ~90 seconds
- **Computation reduction**: 67%

## Troubleshooting

### CUDA Issues
```bash
# Check CUDA version
nvidia-smi

# Install matching PyTorch
pip install torch==2.4.1+cu121 --index-url https://download.pytorch.org/whl/cu121
```

### Scipy Compatibility
- Uses custom wrappers for `scipy.spatial.transform.Rotation`
- Handles both old (< 1.12) and new API versions

### Robot Visualization Issues
- Use `--fix-coordinate` flag to fix orientation
- Adjust camera in MuJoCo viewer: drag with mouse

## Credits

- **HybrIK**: [Jeff-sjtu/HybrIK](https://github.com/Jeff-sjtu/HybrIK)
- **GMR**: [YanjieZe/GMR](https://github.com/YanjieZe/GMR)
- **SMPL-X**: [vchoutas/smplx](https://github.com/vchoutas/smplx)

## License

See individual project licenses (HybrIK, GMR).

## Citation

If you use this code, please cite the original papers:

```bibtex
@inproceedings{li2021hybrik,
  title={Hybrik: A hybrid analytical-neural inverse kinematics solution for 3d human pose and shape estimation},
  author={Li, Jiefeng and Xu, Chao and Chen, Zhicun and Bian, Siyuan and Yang, Lixin and Lu, Cewu},
  booktitle={CVPR},
  year={2021}
}
```
