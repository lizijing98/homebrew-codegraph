# homebrew-codegraph

[English](README.md)

这是 [CodeGraph](https://github.com/colbymchenry/codegraph) 的个人 Homebrew tap。Formula 安装上游发布的预编译包，其中包含 Node.js 运行时和 CodeGraph，无需在系统中另装 Node.js 或 npm，也无需本地构建。支持 macOS 和 Linux 的 ARM64 和 x64 架构。

## 安装

```bash
brew tap lizijing98/codegraph
brew install lizijing98/codegraph/codegraph
codegraph --version
```

### 第三方 tap 信任

使用完整名称安装时，Homebrew 仅信任这一个 Formula。如果使用短名称 `brew install codegraph` 时遇到 `untrusted tap` 错误，可以先运行 `brew trust --formula lizijing98/codegraph/codegraph`。

`brew trust lizijing98/codegraph` 会信任整个 tap，包括以后新增的条目。信任记录按机器和用户保存，可用 `brew trust` 查看。 [Homebrew 信任机制](https://docs.brew.sh/Tap-Trust)

## 版本管理

```bash
brew update                                  # 刷新 tap
brew outdated lizijing98/codegraph/codegraph   # 查看是否有更新
brew upgrade lizijing98/codegraph/codegraph    # 升级 CodeGraph
brew pin codegraph                            # 锁定本机已安装版本
brew unpin codegraph                          # 解除锁定
brew uninstall codegraph                      # 卸载 CodeGraph
```

通过 Homebrew 安装后，请使用 `brew upgrade` 更新，避免 CodeGraph 的内置更新器绕过 Homebrew 的版本管理。

## 自动同步上游版本

[GitHub Actions 工作流](.github/workflows/bump.yml) 每 6 小时检查一次上游版本，也可以在仓库的 **Actions** 页面手动触发。留空 `tag` 时同步最新 Release，也可以填写指定的上游标签。

1. 同步脚本通过 GitHub 的 `/releases/latest` 重定向获取最新发布标签，或使用手动指定的标签。
2. 下载该 Release 的 `SHA256SUMS`，读取四个平台的归档校验和。
3. 根据 `# CODEGRAPH_*` 标记更新 Formula 的版本号和四个 SHA-256 校验和。 [同步脚本](scripts/bump-formula.rb) · [Formula](Formula/codegraph.rb)
4. 工作流检查 Formula 的 Ruby 语法，并在 Formula 有变化时提交和推送。

在仓库根目录也可以运行同步脚本。重复同步同一版本时，如果校验和相同，Formula 不会产生变更。

```bash
ruby scripts/bump-formula.rb           # 同步最新版本
ruby scripts/bump-formula.rb v1.2.3    # 同步指定标签
```

### 启用自动同步

1. 确认仓库已启用 GitHub Actions，并允许工作流使用 `contents: write` 权限推送更新。工作流已声明该权限。
2. 等待定时任务，或在 **Actions → Bump codegraph formula** 手动触发。

## 常见问题

- **上游已经发布新版本**。先确认 tap 的同步任务已更新 Formula，再运行 `brew update && brew outdated lizijing98/codegraph/codegraph`。如果设置了 `HOMEBREW_NO_AUTO_UPDATE=1`，需手动运行 `brew update`。
- **本机已锁定版本**。需要升级时，先运行 `brew unpin codegraph`，再运行 `brew upgrade lizijing98/codegraph/codegraph`。
- **同步脚本找不到归档或校验和**。检查上游是否修改了发布文件名或 `SHA256SUMS` 格式，并相应调整[同步脚本](scripts/bump-formula.rb)。
