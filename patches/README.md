# Patches for pyscenic-env

本目录存放对 pySCENIC 依赖包的补丁，用于解决环境兼容问题。

## ctxcore-remove-pkg_resources.patch

**问题**：`ctxcore` 依赖 `pkg_resources`（来自 setuptools），在部分集群环境下会报 `ModuleNotFoundError: No module named 'pkg_resources'`。

**方案**：将版本获取改为使用 `importlib.metadata`（Python 3.8+ 标准库），不再依赖 setuptools。

**应用方式**：在创建好 `pyscenic-env` 后，运行项目根目录下的 `scripts/apply_patches.sh`。
