# build-landscape

这是一个可单独复用的 **Buildroot BR2_EXTERNAL 外部树**，用于构建带有 **Landscape Router** 的 VMware 测试固件。

它同时包含两部分内容：

- `Landscape` 的 Buildroot 包定义
- 一套可直接复现当前固件行为的 Buildroot 配置

目标是让你在一份干净的 Buildroot 仓库上，通过挂载这个外部树，直接编译出当前这版固件，而不需要再手动修改主树里的 `package/`、`board/` 或 `.config`。

---

## 目录说明

```text
build-landscape/
├── external.desc
├── Config.in
├── external.mk
├── configs/
│   └── landscape_x86_64_vmware_defconfig
├── board/
│   └── pc/
│       └── landscape-bpf.fragment
└── package/
    └── landscape/
        ├── Config.in
        ├── landscape.mk
        ├── landscape.hash
        ├── landscape.service
        ├── banner.service
        └── show-banner.sh
```

其中：

- `configs/landscape_x86_64_vmware_defconfig`：当前固件的主配置入口
- `board/pc/landscape-bpf.fragment`：Landscape 运行所需的 BPF/BTF 内核能力增量配置
- `package/landscape/`：Landscape 的 Buildroot 包定义和相关 systemd 单元文件

---

## 当前配置包含的功能

这份外部树默认启用了以下关键行为：

- `x86_64`
- `systemd`
- VMware 图形控制台登录使用 `tty1`
- DHCP 接口默认使用 `ens33`
- 启用 `Landscape`
- 启用 `Dropbear`（SSH 服务）
- 启用 `ca-certificates`
- `rootfs.ext2/ext4` 大小为 `256M`
- 启用 Landscape 所需的内核 `BPF/BTF` 相关选项

---

## 使用方法

### 1. 准备 Buildroot 仓库

先获取一份 Buildroot 源码树，并进入仓库根目录：

```bash
git clone <your-buildroot-repo>
cd buildroot
```

### 2. 准备本外部树

把 `build-landscape/` 放到任意路径，例如：

```text
/path/to/build-landscape
```

### 3. 加载 defconfig

```bash
make BR2_EXTERNAL=/path/to/build-landscape landscape_x86_64_vmware_defconfig
```

### 4. 编译固件

```bash
make
```

---

## 最终镜像产物

编译完成后，常见输出在：

```text
output/images/
```

关键文件通常包括：

- `bzImage`
- `rootfs.ext2`
- `rootfs.ext4`
- `rootfs.iso9660`

对于 VMware 测试，优先推荐直接使用：

```text
output/images/rootfs.iso9660
```

---

## VMware 测试建议

### 控制台登录

这份配置默认把图形控制台登录入口放在：

```text
tty1
```

也就是说，VMware 前台界面应可以直接看到登录提示，而不是只能看到串口日志。

### 网络

当前默认假设 VMware 中网卡名为：

```text
ens33
```

如果你的 VMware 里网卡名不是 `ens33`，需要相应修改 defconfig 里的：

```text
BR2_SYSTEM_DHCP="ens33"
```

---

## 默认服务与访问方式

### SSH

系统启用了 `Dropbear`。

### Landscape Web

Landscape 默认监听：

- HTTP: `6300`
- HTTPS: `6443`

例如：

```text
http://<VM-IP>:6300
https://<VM-IP>:6443
```

> 注意：HTTPS 使用的是自签名证书，浏览器可能会提示证书不受信任。

### Web 默认账号

当前已验证的默认 Web 登录是：

- 用户名：`root`
- 密码：`root`

> 如果你后续在系统里手动修改了密码或初始化配置，这个默认值可能会变化。

---

## 为什么需要 `landscape-bpf.fragment`

Landscape 依赖较新的 BPF/BTF 内核能力。仅使用 Linux 默认 `x86_64_defconfig` 不足以保证它正常工作，因此这里额外通过：

```text
board/pc/landscape-bpf.fragment
```

补齐运行所需的关键内核配置，比如：

- `CONFIG_BPF_SYSCALL`
- `CONFIG_BPF_JIT`
- `CONFIG_CGROUP_BPF`
- `CONFIG_BPF_EVENTS`
- `CONFIG_DEBUG_INFO_BTF`
- `CONFIG_DEBUG_INFO_BTF_MODULES`

并配合：

```text
BR2_LINUX_KERNEL_NEEDS_HOST_PAHOLE=y
```

确保 BTF 生成链路可用。

---

## 已知注意事项

1. 这份外部树默认针对 **VMware 测试环境** 调整过
   - `tty1`
   - `ens33`

2. 如果你改成 QEMU、VirtualBox 或其它环境，最常见需要调整的是：
   - `BR2_SYSTEM_DHCP`
   - 控制台登录口（`tty1` / `ttyS0`）

3. Landscape 首次能否顺利启动，和以下条件直接相关：
   - 内核 BPF/BTF 能力
   - `/sys/fs/bpf` 是否可用
   - 系统 CA 证书是否存在

这份配置已经把这些核心前提尽量补齐。

---

## 最小复现命令

如果只记一组命令，记这个即可：

```bash
make BR2_EXTERNAL=/path/to/build-landscape landscape_x86_64_vmware_defconfig
make
```

然后在 VMware 里挂载：

```text
output/images/rootfs.iso9660
```

---

## 说明

这个仓库（目录）本身就是最终推荐上传的可复用入口，不再要求你把 `package/landscape` 改回主 Buildroot 树中。只要 Buildroot 支持 `BR2_EXTERNAL`，就可以直接消费这套内容。
