---
name: matlab-plot
description: MATLAB 科研绘图规范。用于时域波形图、频谱图、FFT 单边幅值谱、功率谱密度图、系统辨识结果图、算法对比图，以及硕士毕业论文和答辩 PPT 中的 MATLAB 绘图任务。用户要求新建、修改、统一或检查 MATLAB 图形格式时使用。
---

# MATLAB 科研绘图规范

执行 MATLAB 绘图任务时，必须遵循本技能中的规范。详细参数见 [references/figure-standard.md](references/figure-standard.md) 和 [references/subplot-standard.md](references/subplot-standard.md)。通用绘图函数见 `assets/figure_standard.m`；论文上下排列多坐标系布局函数见 `assets/subplot_standard.m`。

## 一、现有绘图格式总览

表中曲线线宽为未指定图形类型时的后备值；PSD、ASD、时域信号及 Bode 图统一使用 1 pt。

### 1. 单坐标系图片格式

| 模式 | 典型用途 | 图片尺寸（宽×高，cm） | 字号（pt） | 曲线线宽（pt） |
|---|---|---:|---:|---:|
| 普通分析图 | 日常调试、数据检查 | 12×7.5 | 12 | 1.5 |
| 论文单图 | 论文中一行一张图 | 12×7.5 | 10.5 | 1.5 |
| 论文双图 | 论文中一行两张并排图，每张图 | 7.5×5.5 | 10.5 | 1.2 |
| PPT 单图 | 答辩或汇报中单张图 | 22×12 | 18 | 2 |
| PPT 双图 | 答辩或汇报中并排两张图，每张图 | 14.5×10 | 18 | 2 |

### 2. 论文上下排列的多坐标系格式

该类格式适用于 Bode 图、幅值与相位谱、多通道时域响应、不同变量随时间变化的对比图等。坐标系沿竖直方向排列，左右边界对齐。

| 模式 | 坐标系数量 | 典型用途 | 图片尺寸（宽×高，cm） | 每个坐标系刻度/标签字号（pt） | 曲线线宽（pt） |
|---|---:|---|---:|---:|---:|
| PaperStack1 | 1 | 单通道波形、单个频谱 | 12×7.5 | 10.5 | 1.5 |
| PaperStack2 | 2 | Bode 图、幅频与相频响应 | 12×8.5 | 10.5 | 1.5 |
| PaperStack3 | 3 | 三通道波形、三变量响应 | 12×10.5 | 10.5 | 1.5 |

对应的坐标轴归一化位置：

| 模式 | 坐标系 | Position = [Left, Bottom, Width, Height] |
|---|---|---|
| PaperStack1 | 上/唯一 | [0.16, 0.16, 0.80, 0.78] |
| PaperStack2 | 上 | [0.16, 0.56, 0.80, 0.32] |
| PaperStack2 | 下 | [0.16, 0.15, 0.80, 0.32] |
| PaperStack3 | 上 | [0.16, 0.67, 0.80, 0.23] |
| PaperStack3 | 中 | [0.16, 0.385, 0.80, 0.23] |
| PaperStack3 | 下 | [0.16, 0.10, 0.80, 0.23] |

其中 Position 是相对于整个 Figure 的归一化位置，不是厘米。Left 和 Width 在各坐标系中保持一致，保证纵向排列的绘图区左右对齐。

## 图形类型专用规范（优先于布局默认线宽和网格）

| 类型 | 曲线线宽 (pt) | 主网格 | 次网格 | 坐标尺度 |
|---|---:|---|---|---|
| PSD | 1 | 开 | 开 | 正频率、正线性密度优先 log-log；dB 密度用线性纵轴 |
| ASD | 1 | 开 | 开 | 正频率、正线性密度优先 log-log |
| 时域信号 | 1 | 开 | 关 | 双线性 |
| Bode 幅频/相频 | 1 | 开 | 开 | 对数频率，线性 dB/角度纵轴 |

所有 Figure 必须设置有意义的 Name，NumberTitle=off；所有坐标轴不得使用 title，整图不得使用 sgtitle。论文图题由 Word 管理。中文宋体，英文和数字 Times New Roman。布局尺寸、字号和坐标轴线宽保持原规范；上表曲线线宽覆盖所有用途的布局默认值。其他图形仍按原布局默认值，除非用户指定。

绘图结束后，对目标坐标轴调用 `plot_style(ax, 'psd')`、`plot_style(ax, 'asd')`、`plot_style(ax, 'time')` 或 `plot_style(ax, 'bode')`。函数只设置样式，不改变数据、坐标尺度或单位。应显式指定坐标轴句柄，避免 grid minor 的切换行为。详细规则见 [references/plot-type-standard.md](references/plot-type-standard.md)。

## 二、使用流程

1. 判断用途和结构：普通分析、论文单图、论文双图、PPT 单图、PPT 双图，或论文上下排列 1/2/3 个坐标系。
2. 单坐标系图片优先调用 `assets/figure_standard.m`。
3. 论文上下排列 1/2/3 个坐标系时，优先调用 `assets/subplot_standard.m`，例如 `[fig, ax] = subplot_standard(2)`。
4. 按照图形含义在各坐标系中绘制数据；需要共用横坐标时使用 `linkaxes(ax, 'x')`，并明确设置相同的横坐标范围。
5. 多坐标系图通常只在最下方坐标系显示横坐标标签；上方坐标系可隐藏横坐标刻度文字，但不要隐藏刻度线。
6. 完成后检查图片尺寸、坐标轴位置、上下间距、字体、字号、线宽、标签单位和曲线可辨识度。

## 三、默认模式

- 论文单图：`figure_standard(1)`。
- 论文双图：`figure_standard(2)`。
- PPT 单图：`figure_standard(3)`。
- PPT 双图：`figure_standard(4)`。
- 未指定用途：`figure_standard(0)`，普通分析图字号 12 pt。
- 论文上下排列 1/2/3 个坐标系：分别使用 `subplot_standard(1)`、`subplot_standard(2)`、`subplot_standard(3)`。

## 四、字体与文字

- 中文字体：宋体（Windows 字体名通常为 `SimSun`）。
- 英文、数字和物理单位：Times New Roman。
- 注释全部使用中文。
- 图窗名称、坐标轴标签、图例等中文内容使用中文。
- 中英文混排时，可使用 MATLAB TeX 解释器显式切换字体，例如：
  `xlabel('\fontname{SimSun}时间 \fontname{Times New Roman}(s)')`。
- 所有图均不使用 title 或 sgtitle；图窗通过 Name 命名，论文图题由 Word 添加。

## 五、文件与输出约束

- 所有图形使用 `figure` 显示。
- 不自动保存 PNG、PDF、FIG 或其他图片文件。
- 不使用 .m 文件写入结果文件或生成报告。
- 数值计算结果打印到 MATLAB 命令行。
- 用户明确要求保存图片或文件时，才按用户指定方式执行；不得自行增加保存操作。

## 六、重要说明

推荐尺寸是针对 A4 单栏 Word 和 16:9 PPT 的通用起点，不是学校强制标准。用户所在学校的论文模板、学院规范和最终版心宽度优先。Word 中缩放图片会同比缩放图中文字，尽量让 MATLAB 图窗尺寸与 Word 中最终插入尺寸一致。