# pySCENIC 环境配置

## 方案一：conda 安装 + 补丁（当前推荐）

### 1. 创建环境

```bash
conda create -n pyscenic-env python=3.10
conda activate pyscenic-env
conda install -c conda-forge pyscenic
```

### 2. 应用补丁

创建环境后需应用补丁，解决 `ctxcore` 的 `pkg_resources` 报错：

```bash
cd /well/jknight/users/ops851/Practice/Trajactory/script/Regulation/RegDiffusion
chmod +x scripts/apply_patches.sh
conda activate pyscenic-env
./scripts/apply_patches.sh
```

或手动应用：

```bash
conda activate pyscenic-env
SITE_PKG=$(python -c "import site; print(site.getsitepackages()[0])")
cd "$SITE_PKG"
patch -p1 --forward < /well/jknight/users/ops851/Practice/Trajactory/script/Regulation/RegDiffusion/patches/ctxcore-remove-pkg_resources.patch
rm -rf ctxcore/__pycache__
```

### 3. 验证

```bash
conda run -n pyscenic-env python -c "from ctxcore.rnkdb import RankingDatabase, opendb; print('OK')"
```

---

## 方案二：使用 fork 安装（未来推荐，无需补丁）

将 `ctxcore` fork 到自己的 GitHub，在 fork 中提交修复后，用 pip 从 fork 安装，可避免每次手动打补丁。

### 1. Fork ctxcore

1. 打开 https://github.com/aertslab/ctxcore
2. 点击 **Fork**，fork 到你的 GitHub（如 `https://github.com/YOUR_USERNAME/ctxcore`）

### 2. 在 fork 中修改

在 fork 的 `ctxcore/__init__.py` 中，将：

```python
from pkg_resources import DistributionNotFound, get_distribution
try:
    __version__ = get_distribution("ctxcore").version
except DistributionNotFound:
    pass
```

改为：

```python
try:
    from importlib.metadata import version
    __version__ = version("ctxcore")
except Exception:
    __version__ = None
```

提交并 push 到你的 fork。

### 3. 安装

```bash
conda create -n pyscenic-env python=3.10
conda activate pyscenic-env
conda install -c conda-forge pyscenic
# 用 fork 覆盖 ctxcore
pip install git+https://github.com/YOUR_USERNAME/ctxcore.git
```

将 `YOUR_USERNAME` 替换为你的 GitHub 用户名。

### 4. 验证

```bash
conda run -n pyscenic-env python -c "from ctxcore.rnkdb import RankingDatabase, opendb; print('OK')"
```

---

## 补丁说明

详见 `patches/README.md`。
