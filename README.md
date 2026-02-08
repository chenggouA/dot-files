# Dotfiles

个人 dotfiles 配置，使用 Git 子模块管理插件和主题。

## 包含内容

- **Zsh 配置**: `.zshrc` 配置文件
- **Powerlevel10k 配置**: `.p10k.zsh` - 预配置的终端主题样式（无需重新配置）
- **Oh My Zsh 插件**:
  - [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) - 命令自动建议
  - [zsh-completions](https://github.com/zsh-users/zsh-completions) - 额外的补全定义
  - [fast-syntax-highlighting](https://github.com/zdharma-continuum/fast-syntax-highlighting) - 语法高亮
  - [you-should-use](https://github.com/MichaelAquilina/zsh-you-should-use) - 别名提醒
- **Powerlevel10k 主题**: [romkatv/powerlevel10k](https://github.com/romkatv/powerlevel10k)
- **Neovim 配置**: [neovim-config](https://github.com/chenggouA/neovim-config)

## 快速开始

### 全新安装

```bash
# 先手动安装 Zsh（脚本不会安装 zsh）
# Ubuntu/Debian: sudo apt-get install -y zsh
# Fedora:        sudo dnf install -y zsh
# Arch:          sudo pacman -S zsh
# macOS:         brew install zsh

# 克隆仓库
git clone --recursive https://github.com/chenggouA/dotfiles.git ~/dotfiles

# 进入目录
cd ~/dotfiles

# 运行安装脚本
./install.sh
```

### 更新配置

从远程仓库拉取最新配置并同步到本地：

```bash
cd ~/dotfiles
./update.sh
```

这个脚本会：
- 从 GitHub 拉取最新的配置文件
- 更新所有插件（子模块）到最新版本
- 自动同步到你的家目录

### 修改配置

**重要**：直接在 `~/dotfiles/` 中修改配置文件，而不是在 `~/` 中修改

```bash
cd ~/dotfiles

# 修改配置文件
vim .zshrc        # 或 vim .p10k.zsh

# 测试配置（可选）
cp .zshrc ~/.zshrc && source ~/.zshrc

# 提交并推送
git add .zshrc
git commit -m "Update zsh configuration"
git push
```

在其他机器上运行 `./update.sh` 即可自动获取这些更改

## 安装脚本功能

`install.sh` 脚本会自动完成以下操作：

1. 更新 dotfiles 仓库
2. 初始化并更新所有 Git 子模块
3. 创建必要的目录
4. 备份现有配置文件（如果存在）
5. 安装 Oh My Zsh（如果未安装）
6. 尝试将默认 shell 切换为 zsh（前提是已安装 zsh）
7. 同步 `.zshrc` 到主目录
8. 创建插件和主题的符号链接到 Oh My Zsh
9. 创建 Neovim 配置的符号链接到 `~/.config/nvim`
10. 同步 Powerlevel10k 主题配置（`.p10k.zsh`）到主目录

## 手动安装

如果你想手动操作：

### 1. 克隆仓库并初始化子模块

```bash
git clone <your-dotfiles-repo-url> ~/dotfiles
cd ~/dotfiles
git submodule init
git submodule update --recursive
```

### 2. 安装 Oh My Zsh

```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

### 3. 创建符号链接

```bash
# Zsh 配置
cp ~/dotfiles/.zshrc ~/.zshrc

# Oh My Zsh 插件
ln -s ~/dotfiles/custom/plugins/* ~/.oh-my-zsh/custom/plugins/

# Powerlevel10k 主题
ln -s ~/dotfiles/custom/themes/powerlevel10k ~/.oh-my-zsh/custom/themes/powerlevel10k

# Neovim 配置
ln -s ~/dotfiles/nvim ~/.config/nvim
```

### 4. 重新加载 shell

```bash
source ~/.zshrc
```

## 管理子模块

### 更新所有子模块到最新版本

```bash
git submodule update --remote --recursive
```

### 更新特定子模块

```bash
git submodule update --remote custom/plugins/zsh-autosuggestions
```

### 添加新的子模块

```bash
git submodule add <repository-url> <path>
```

例如：
```bash
git submodule add https://github.com/some/plugin custom/plugins/new-plugin
```

## 目录结构

```
dotfiles/
├── .gitignore
├── .gitmodules          # 子模块配置
├── .p10k.zsh            # Powerlevel10k 主题配置
├── .zshrc               # Zsh 配置文件
├── README.md
├── install.sh           # 自动安装脚本
├── custom/
│   ├── example.zsh
│   ├── plugins/
│   │   ├── fast-syntax-highlighting/  (子模块)
│   │   ├── you-should-use/            (子模块)
│   │   ├── zsh-autosuggestions/       (子模块)
│   │   └── zsh-completions/           (子模块)
│   └── themes/
│       └── powerlevel10k/             (子模块)
└── nvim/                              (子模块)
```

## 依赖项

- Git
- Zsh
- Curl (用于安装 Oh My Zsh)
- Neovim (可选，如果使用 nvim 配置)

### Zsh 必须手动安装

本仓库依赖 Zsh，但不会自动安装 Zsh。本安装脚本只会尝试把默认 shell 切换为 zsh，
前提是系统已经安装了 zsh。

```bash
# 安装示例（任选其一）
# Ubuntu/Debian: sudo apt-get install -y zsh
# Fedora:        sudo dnf install -y zsh
# Arch:          sudo pacman -S zsh
# macOS:         brew install zsh
```

## Powerlevel10k 配置

本 dotfiles 已经包含了预配置的 Powerlevel10k 主题样式（`.p10k.zsh`），安装脚本会自动同步到 `~/.p10k.zsh`。

如果你想自定义主题外观，可以运行：

```bash
p10k configure
```

配置完成后，如果想将新配置同步到其他机器：

```bash
cd ~/dotfiles
cp ~/.p10k.zsh .p10k.zsh  # 复制配置到 dotfiles 仓库
git add .p10k.zsh
git commit -m "Update p10k configuration"
git push

# 在其他机器上
cd ~/dotfiles
./update.sh  # 自动拉取并应用新配置
```

## 故障排除

### 子模块为空

如果克隆后子模块目录是空的：

```bash
git submodule update --init --recursive
```

### 符号链接失败

如果符号链接创建失败，确保目标目录存在：

```bash
mkdir -p ~/.oh-my-zsh/custom/plugins
mkdir -p ~/.oh-my-zsh/custom/themes
mkdir -p ~/.config
```

### 权限问题

如果安装脚本无法执行：

```bash
chmod +x install.sh
```

### Bash 中 source ~/.zshrc 报错

`.zshrc` 和 `.p10k.zsh` 使用了 Zsh 语法，不能在 Bash 中 `source`。
请先进入 zsh 再加载：

```bash
zsh
source ~/.zshrc
```

## 自定义

你可以在 `custom/` 目录下添加自己的 `.zsh` 文件，它们会被 Oh My Zsh 自动加载。

例如：
- `custom/aliases.zsh` - 自定义别名
- `custom/exports.zsh` - 环境变量
- `custom/functions.zsh` - 自定义函数

## 贡献

这是个人配置仓库，但欢迎提出建议和改进！

## 许可

MIT
