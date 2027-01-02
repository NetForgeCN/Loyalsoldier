# Loyalsoldier

OpenWrt 打包层，产出 `v2ray-geoip` 与 `v2ray-geosite` 两个包。规则数据来自 [NetForgeCN/v2ray-rules-dat](https://github.com/NetForgeCN/v2ray-rules-dat) 的**固定 release tag**，由 [scripts/pin-geodata.py](scripts/pin-geodata.py) 定期核对并写入 `pins.mk`；编译期不解析 `releases/latest`，同一 commit 的构建可复现。仓库本身不存放规则数据。

上游基础：[sbwml/v2ray-geodata](https://github.com/sbwml/v2ray-geodata)。

## 产出包

| 包 | 内容 | 许可声明 |
|---|---|---|
| `v2ray-geoip` | `/usr/share/v2ray/geoip.dat` | CC-BY-SA-4.0 |
| `v2ray-geosite` | `/usr/share/v2ray/geosite.dat` | GPL-3.0 |

两个包都标记为 `PKGARCH:=all`，菜单位置 `Network → IP Addresses and Names`，包名与安装路径与此前版本保持一致。包版本号为数据 release tag（如 `202701012227-1`），可直接看出固件内装入的规则版本。

## 使用

挂成 feed 或直接克隆为一个包目录：

```bash
# 作为 feed
echo "src-git geodata https://github.com/NetForgeCN/Loyalsoldier.git;master" >> feeds.conf
./scripts/feeds update -a
./scripts/feeds install -a
make menuconfig   # Network -> IP Addresses and Names -> v2ray-geoip / v2ray-geosite

# 或直接放进 package/
git clone https://github.com/NetForgeCN/Loyalsoldier.git package/v2ray-geodata
```

若构建树里已有官方 `openwrt/packages/net/v2ray-geodata`，先删除该源目录与 `package/feeds/*/v2ray-geodata` 链接，避免同名包冲突。NetForgeCN 的三个固件构建仓库都内置了这一步。

`Build/Prepare` 用 OpenWrt 的 `$(call Download,...)` 从 `releases/download/$(GEO_TAG)/` 获取两个 `.dat`，按 `pins.mk` 里的 SHA-256 校验；`make download` 与 `DL_DIR` 缓存均直接生效，离线重编不再请求网络。想切换到指定版本，只需更新 `pins.mk` 中的 `GEO_TAG` 与对应哈希（或运行下面的脚本）。

## 版本 pin 的维护

`pins.mk` 由 `.github/workflows/pin.yml` 每天（北京时间 02:00）自动刷新，也支持手动触发。刷新脚本会先拉取 release 自带的 `.sha256sum`，再实际下载两个 `.dat` 核对字节哈希，全部一致后才原子写入 `pins.mk`：

```bash
python3 scripts/pin-geodata.py
```

因此数据更新节奏由 pin 刷新决定，而不再随每次固件编译浮动；同一仓库快照重复构建所得字节完全一致。

## 规则数据

`geoip.dat` / `geosite.dat` 由 [NetForgeCN/v2ray-rules-dat](https://github.com/NetForgeCN/v2ray-rules-dat) 生成：Loyalsoldier 全量规则集，另加反广告 / Cats-Team AdRules / neodevhost 列表。数据内容以 `pins.mk` 记录的 release 为准。

`buddycompile/package/net/v2ray-geodata` 使用相同的固定 pin 策略与本仓库同源数据，两者的 `GEO_TAG` 与 SHA-256 可按同一上游 release 对齐。

## 许可

GPL-3.0，见 [LICENSE](LICENSE)。规则数据按 [NetForgeCN/v2ray-rules-dat](https://github.com/NetForgeCN/v2ray-rules-dat) 的各上游来源许可分发。
