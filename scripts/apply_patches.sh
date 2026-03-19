#!/bin/bash
# 对 pyscenic-env 应用补丁（解决 ctxcore pkg_resources 报错）
# 使用前请先：conda activate pyscenic-env

set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PATCHES_DIR="$(dirname "$SCRIPT_DIR")/patches"
ENV_NAME="${PYSCENIC_ENV:-pyscenic-env}"

# 获取 conda env 的 site-packages 路径（需在 activate 后运行）
if [[ -z "$CONDA_PREFIX" ]]; then
    echo "请先运行: conda activate $ENV_NAME"
    exit 1
fi
SITE_PKG="$CONDA_PREFIX/lib/python3.10/site-packages"
[[ -d "$SITE_PKG" ]] || SITE_PKG="$CONDA_PREFIX/lib/python3.9/site-packages"
[[ -d "$SITE_PKG" ]] || { echo "未找到 site-packages"; exit 1; }

cd "$SITE_PKG"
echo "Applying patches in $SITE_PKG ..."
patch -p1 --forward < "$PATCHES_DIR/ctxcore-remove-pkg_resources.patch" || true
rm -rf ctxcore/__pycache__
echo "Done."
