# LibreOffice 6.4.7.2 aarch64 离线安装包

针对 **麒麟 Linux V10 (aarch64)** 较老版本的 LibreOffice 离线部署方案，无需 root 权限，无需网络连接。

## 适用环境

| 项目 | 说明 |
|------|------|
| 目标系统 | 麒麟 Linux Advanced Server V10 |
| 架构 | aarch64 |
| glibc 版本 | 2.28 |
| root 权限 | 不需要 |
| 网络 | 不需要 |

## 快速安装

```bash
# 1. 拷贝到目标机器
scp -r libreoffice-aarch64/ user@kylin-host:~/

# 2. 执行安装
cd ~/libreoffice-aarch64
chmod +x install-noroot.sh
./install-noroot.sh

# 3. 验证安装
~/libreoffice/libreoffice.sh --version
```

## 常用命令

```bash
# DOC 转 DOCX
~/libreoffice/doc2docx.sh 文件名.doc

# 批量转换
~/libreoffice/doc2docx.sh *.doc

# 转 PDF
~/libreoffice/libreoffice.sh --headless --convert-to pdf 文件名.docx
```

## 安装方式

| 脚本 | 说明 |
|------|------|
| `install.sh` | 需要 root 权限，系统级安装 |
| `install-noroot.sh` | 无需 root，安装到 `~/libreoffice/` |

## 包信息

- **LibreOffice 版本**: 6.4.7.2
- **RPM 来源**: AlmaLinux 8.10 AppStream
- **LibreOffice RPMs**: 13 个
- **依赖库 RPMs**: 164 个

## 常见问题

**运行时报 "cannot open shared object file"**

确保使用 `libreoffice.sh` 启动，不要直接运行 `soffice`。

**中文乱码**

将 Windows 字体（如 `simsun.ttc`）拷贝到 `~/libreoffice/usr/share/fonts/`，然后执行：
```bash
fc-cache -f ~/libreoffice/usr/share/fonts/
```

**卸载**

```bash
rm -rf ~/libreoffice
```

## License

本仓库仅包含从 AlmaLinux 官方源下载的 RPM 包及安装脚本。LibreOffice 采用 [MPL 2.0](https://www.mozilla.org/en-US/MPL/2.0/) 许可证。
