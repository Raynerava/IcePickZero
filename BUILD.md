# IcePickZero 2.0 构建指南 / Build guide

[中文](#中文) · [English](#english) · [下载成品 / Download v2.0](https://github.com/Raynerava/IcePickZero/releases/download/v2.0/IcePickZero-2.0.zip)

## 中文

只想使用模组的玩家可以直接下载上方 ZIP，按 [README](README.md) 安装。构建脚本在 **main** 分支，发布 v2.0 后才加入。请从 main 下载源码，旧标签下的 Source code 压缩包不含构建脚本。

### 准备

1. 使用 Windows x64 和 PowerShell 7。准备自己的《酒鬼女神的酒诡》Steam 安装，已验证版本为 1.0.1.3088（Build 27263398）。其他版本未验证。
2. 下载 [retoc v0.1.5](https://github.com/trumank/retoc/releases/tag/v0.1.5) 的 Windows x64 包，解压后将可执行文件放在仓库的 `work/retoc/retoc.exe`。读取原包需要 Oodle。首次运行时 retoc 可能联网获取依赖，请确保工具目录可写。
3. 退出游戏，使用干净的原版资源。若已安装冰锥模组，先把它移到游戏目录外。无需第三方模组加载器、虚幻编辑器或 Python。

### 构建与验证

在仓库根目录打开 PowerShell。将示例路径换成 Steam「管理 → 浏览本地文件」打开的目录，里面应有启动程序和 Engine 文件夹。

```powershell
$game = 'D:\SteamLibrary\steamapps\common\PUKEY_GODDESS_SHOT_TRICK'
./build.ps1 -Game $game
Get-FileHash -Algorithm SHA256 ./IcePickZero/PUKEY_GODDESS_SHOT_TRICK/Content/Paks/~mods/*
```

脚本从游戏读取原版效果蓝图，把战斗状态组件的 `AddAlcoholMax` 调用改为 `SetAlcoholMax`。原卡四个等级传入的负数都会被限制为 0。脚本检查原版资源哈希、引用范围和导入项，打包后再回读验证。脚本中的 UE5_7 参数用于生成容器元数据，实际修改保留原始 UE5.8 资源布局。

成功时会打印三个文件的哈希和临时目录路径。按文末校验表核对，再按 README 安装。脚本仅生成三个模组文件，不会自动安装或创建发布 ZIP。工作目录中的同名输出会被替换，每次运行的中间文件保存在 `work/build-*`。

如果提示资源、引用或导入项不符合预期，请检查游戏版本及其他模组，保留校验并停止安装。失败后输出目录可能仍有上次构建的文件。提交改动时请勿上传游戏资源、工具二进制文件或构建目录。

## English

For installation only, download the ZIP above and follow the [README](README.md). The build script was added to **main** after v2.0 shipped. Use the main branch for builds. The original v2.0 tag and its automatic source archives predate this script.

### Prerequisites

1. Use Windows x64, PowerShell 7 and your own Steam installation of Drunken Goddess Reflux. Tested with 1.0.1.3088 (Steam Build 27263398). Other builds are unverified.
2. Extract the Windows x64 package from [retoc v0.1.5](https://github.com/trumank/retoc/releases/tag/v0.1.5). Place the executable at `work/retoc/retoc.exe` under the repository root. Reading the original containers requires Oodle. On first use, retoc may need network access and a writable tool directory to obtain it.
3. Exit the game and use unmodified assets. Move any existing ice pick mods outside the game folder first. No third-party mod loader, Unreal Editor or Python is required.

### Build and verify

Open PowerShell in the repository root. Replace the example path with the folder opened by Steam → Manage → Browse local files. It should contain the launcher and Engine directory.

```powershell
$game = 'D:\SteamLibrary\steamapps\common\PUKEY_GODDESS_SHOT_TRICK'
./build.ps1 -Game $game
Get-FileHash -Algorithm SHA256 ./IcePickZero/PUKEY_GODDESS_SHOT_TRICK/Content/Paks/~mods/*
```

The script reads the original effect Blueprint and changes its battle status component call from `AddAlcoholMax` to `SetAlcoholMax`. The setter clamps the negative argument at every card level to zero. The script checks the asset hash, references and import before patching, then reads back the packed result. The UE5_7 option generates container metadata while the patch preserves the original UE5.8 asset layout.

On success, compare the three output hashes with the table below and follow the README to install. The script builds the three files only. Installation and ZIP packaging are separate steps. Each run replaces matching local outputs and keeps intermediate files under a new `work/build-*` directory.

If an asset, reference or import check fails, check the game version and other mods before proceeding. Keep the checks in place. Old output can remain after a failed build. Keep game data, tool binaries and build folders out of commits.

## v2.0 · SHA-256

| File | SHA-256 |
| --- | --- |
| zIcePickZero_999_P.pak | `75E7144577253917F6DA7312EF5E585B12FB728226A22B0938323751A6B555CD` |
| zIcePickZero_999_P.ucas | `D028659A3840DDE83C8552A21EDE1B34605120E858D8DCA8A7056C3DD2BF9A36` |
| zIcePickZero_999_P.utoc | `1389307694ACE1674B62818552564B9E5FACBF31B9877EAB1AF8E8B3D424784D` |
