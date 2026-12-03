# fnos-memos-upgrade-fix

修复飞牛 fnOS 应用中心里 **Memos（fn-memos）→「Memos 管理」检测不到更新、也更新不了** 的问题。

一个自包含的 bash 脚本，内置修复版 `api.cgi`（22,920 字节），带 md5 自校验，装错会自动回滚，不碰数据与附件。默认进入**中文菜单**，也保留原来的命令行参数。

---

## 菜单

```text
============================================================
  Memos 升级修复  v1.1.0
  应用: /var/apps/fn-memos
============================================================
  1) 安装/修复补丁（装 api.cgi + 自检）
  2) 检查状态（版本 / 补丁 / 检测结果）
  3) 升级 Memos 到最新版
  4) 回滚 api.cgi 到原版
  5) 查看日志
  6) 使用说明
  0) 退出
------------------------------------------------------------
```

- **1) 安装/修复补丁**：装修复版 `api.cgi`，自动备份原文件，然后跑一次版本检测自检。
- **2) 检查状态**：只读查看 Memos 版本、`api.cgi` 是否已打补丁、当前检测结果。
- **3) 升级 Memos**：先确保补丁在位，再执行升级；会二次确认，停服约 1–2 分钟，失败自动回滚。
- **4) 回滚 api.cgi**：恢复最近一次 `api.cgi.orig-*` 备份，会二次确认。
- **5) 查看日志**：`upgrade.log` / `info.log` 最后 60 行。
- **6) 使用说明**：显示脚本内说明。

---

## 病因

飞牛这套 Memos 的「Memos 管理」页面不是 Memos 官方功能，而是应用自带的 `ui/api.cgi` 通过 `curl` 抓 GitHub 来判断版本。原版脚本有两处硬伤：

```bash
curl -fsSL --connect-timeout 5 --max-time 10 \
    "https://github.com/usememos/memos/releases/latest" |
grep -oP '/releases/tag/v\K[0-9]+\.[0-9]+\.[0-9]+'
```

1. **版本号正则只认 `v` 前缀**。Memos 从 26.x 起改用 CalVer，tag 是 `26.11.3`，没有 `v`。这条 `grep` 永远匹配不到，`latest` 恒为空 —— 页面于是认为“没有新版本”，用户看到的就是“检测不到更新”。
2. **检测与下载都直连 github.com**，没有镜像回退；下载 URL 拼的是 `releases/latest/download/memos_${latest}_...`，`latest` 为空时 URL 直接坏掉；没有 SHA256 校验，也没有升级失败回滚。

复现证据（在 NAS 上原样执行原版命令）：

| 测试 | 结果 |
|---|---|
| 抓 `releases/latest` 页面 | 正常，182,409 字节，302 → `releases/tag/26.11.3` |
| 原正则 `/releases/tag/v\K[0-9.]+` | **0 个匹配** |
| 去掉 `v` 后 `/releases/tag/\K[0-9.]+` | `26.11.3` ✓ |
| 升级日志 | `current=0.31.0 latest=`（空），连续三次 |

也就是说：**网络通、页面在，纯粹是正则和 26.x 的新版本号规则对不上。**

## 修复版做了什么

装到 `<app>/ui/api.cgi` 的修复版（v1.2.0-fix）相对原版：

- 版本查询改走 `api.github.com`，叠加 `gh-proxy.com` / `ghfast.top` 镜像，并带过期缓存回退；
- 正则兼容有 / 无 `v` 前缀（0.31.x 与 26.x 都能识别）；
- 跨版本升级自动插过渡版本：0.29/0.30 → 先升 `v0.31.0`（26.x 要求数据库 schema ≥ 0.31.8）→ 再升 26.x；
- 下载走镜像，校验 SHA256，并对二进制做 `--version` 自检；
- 升级前备份二进制与数据到 `var/backup/<时间戳>/`，每段升级后做 `/healthz` 健康检查，失败自动回滚；
- 停进程时按 `/proc` 精确匹配命令行，避免 pid 文件丢失造成旧进程残留、端口占用却被误判成功。

## 用法

### 菜单（推荐）

把脚本放到 NAS，然后：

```bash
sudo bash /vol2/1000/memos-upgrade-fix/fix-memos-upgrade.sh
```

不带参数且当前是交互终端时，默认进入菜单；脚本会自动 `sudo` 提权。

### 命令行

```bash
sudo bash fix-memos-upgrade.sh              # 安装/修复补丁（非交互时的默认行为）
sudo bash fix-memos-upgrade.sh --check      # 只读体检，不修改 api.cgi / 二进制
sudo bash fix-memos-upgrade.sh --upgrade    # 修复后立即升级
sudo bash fix-memos-upgrade.sh --rollback   # 回滚最近一次 api.cgi.orig-* 备份
sudo bash fix-memos-upgrade.sh --menu       # 强制进入菜单
sudo bash fix-memos-upgrade.sh --help       # 查看说明
```

`--check` 不需要 root；其余改文件/升级/回滚的动作需要 root。

### 输出示例

```text
== fix-memos-upgrade v1.1.0 ==
[*] 应用目录：/vol2/@appcenter/fn-memos
  [OK]   内置补丁校验通过（3d3a0b8e71cc5d09a4e850e2685b1c11）
  [OK]   已备份原脚本：/vol2/@appcenter/fn-memos/ui/api.cgi.orig-20261203-130213
  [OK]   已安装修复版 api.cgi（22920 字节，语法检查通过）
[*] 版本检测自测
  {"current_version":"26.11.3","latest_version":"26.11.3","has_update":false}
  [OK]   检测链路正常
```

## 参数

| 参数 | 作用 |
|---|---|
| （无参数 + 交互终端） | 进入中文菜单 |
| （无参数 + 非交互） | 安装/修复 `api.cgi`，然后自检 |
| `--install` | 安装/修复 `api.cgi`，然后自检 |
| `--check` | 只读：报告二进制版本、api.cgi 是否为修复版、当前检测结果 |
| `--upgrade` | 修好后执行升级（自动备份、校验、失败回滚；已最新则不动） |
| `--rollback` | 还原最近一次 `api.cgi.orig-*` 备份 |
| `--menu` | 强制进入菜单 |
| `-h` / `--help` | 打印使用说明 |

## 适配范围

- 不写死存储空间：通过 `readlink -f /var/apps/fn-memos/target` 定位应用，装在 `/vol1`、`/vol2` 都能用。
- 只改 `<app>/ui/api.cgi`；`--upgrade` 之外不碰二进制、数据、附件。
- 已在 fnOS（x86_64，Memos 0.31.0 → 26.11.3）上实测：检测、升级、回滚、重复执行、菜单各项全部通过，升级后 `/healthz` 与首页均 200。

## 已知限制

- 应用中心**重装或升级 fn-memos 会覆盖 `api.cgi`**，届时重跑菜单 1 或 `--install` 即可恢复。
- 本脚本只解决“检测更新 / 更新 Memos”这一条链路；附件目录权限（fnOS `trimacl` 导致 `permission denied`）是另一件事，不在这里处理。
- 若本机完全访问不到 `api.github.com` 与两个镜像，自检会提示 `still no latest`，此时需要先解决网络出口。

## 回滚与备份

```text
<app>/ui/api.cgi.orig-<时间戳>      # 原版脚本备份（安装补丁前自动生成）
<app>/ui/api.cgi.patched-<时间戳>   # 回滚时保留的修复版副本
<app>/var/backup/<时间戳>/          # 升级前的二进制 memos 与 data/ 目录
<app>/var/upgrade.log               # 升级/检测日志
<app>/var/info.log                  # Memos 服务日志
```

菜单 4 / `--rollback` 恢复的是最近一次 `api.cgi.orig-*`；升级失败的回滚由修复版 `api.cgi` 自己完成。

## 许可

MIT
