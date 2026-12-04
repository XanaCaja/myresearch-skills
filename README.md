# My Research Skills

个人科研工作使用的 Codex Skills 仓库。

## 当前技能

| Skill | 状态 | 用途 |
|---|---|---|
| [convert-wdf-csv](convert-wdf-csv/SKILL.md) | 已建立 | 横河 DL350 WDF 转 CSV，剔除含无效值的整行 |
| [matlab-plot](matlab-plot/SKILL.md) | 已建立 | MATLAB 科研绘图规范 |
| [matlab-coding](matlab-coding/SKILL.md) | 占位 | 后续补充 MATLAB 编程规范 |
| [thesis-writing](thesis-writing/SKILL.md) | 占位 | 后续补充硕士学位论文写作规范 |

## 安装

将本仓库克隆到 Codex 的个人 Skills 目录：

```powershell
git clone https://github.com/XanaCaja/myresearch-skills.git "$HOME\.agents\skills"
```

如果该目录已经存在或已有其他 Skills，请先克隆到临时目录，再将需要的技能文件夹复制到 `$HOME\.agents\skills\`，不要覆盖已有内容。

安装后重启 Codex。使用时可以在提示词中明确指定：

```text
使用 $matlab-plot 技能，按论文单图标准绘制时域波形和 FFT 频谱。
```

## 更新

在仓库克隆目录执行：

```powershell
git pull
```

Codex Skills 官方说明：
https://developers.openai.com/codex/skills/
