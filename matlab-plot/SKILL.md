---
name: matlab-plot
description: MATLAB 科研绘图规范。用于时域波形图、频谱图、FFT 单边幅值谱、功率谱密度图、系统辨识结果图、算法对比图，以及硕士毕业论文和答辩 PPT 中的 MATLAB 绘图任务。用户要求新建、修改、统一或检查 MATLAB 图形格式时使用。
---

# MATLAB 科研绘图规范

执行 MATLAB 绘图任务时，必须遵循本技能中的规范。详细参数见 [references/figure-standard.md](references/figure-standard.md)，通用绘图函数见 [assets/figure_standard.m](assets/figure_standard.m)。

## 使用流程

1. 判断用途：普通分析、论文单图、论文双图、PPT 单图或 PPT 双图。
2. 优先调用本技能提供的 `assets/figure_standard.m`，不要在每个脚本中重复定义整套图形默认参数。
3. 如果项目中没有该函数，将其复制到项目可访问的 MATLAB 路径，或在代码中按规范设置参数。
4. 根据图形内容设置坐标轴范围、标签、图例和曲线，不要为了套用模板而改变数据含义。
5. 完成后检查尺寸、字体、字号、线宽、图例、坐标轴单位和曲线可辨识度。

## 默认模式

- 用户明确说用于论文单图时，使用 `figure_standard(1)`。
- 用户明确说用于论文双图时，使用 `figure_standard(2)`。
- 用户明确说用于 PPT 单图时，使用 `figure_standard(3)`。
- 用户明确说用于 PPT 双图时，使用 `figure_standard(4)`。
- 未指定用途时，使用普通分析模式 `figure_standard(0)`，字号 12 pt。

## 字体与文字

- 中文字体：宋体（Windows 字体名通常为 `SimSun`）。
- 英文、数字和物理单位：Times New Roman。
- 注释全部使用中文。
- 图题、坐标轴标签、图例等中文内容使用中文。
- 中英文混排时，可使用 MATLAB TeX 解释器显式切换字体，例如：
  `xlabel('\\fontname{SimSun}时间 \\fontname{Times New Roman}(s)')`。
- 论文图默认不在图内添加标题，图题由 Word 文档统一添加。

## 文件与输出约束

- 所有图形使用 `figure` 显示。
- 不自动保存 PNG、PDF、FIG 或其他图片文件。
- 不使用 .m 文件写入结果文件或生成报告。
- 数值计算结果打印到 MATLAB 命令行。
- 用户明确要求保存图片或文件时，才按用户指定方式执行；不得自行增加保存操作。

## 重要说明

推荐尺寸是针对 A4 单栏 Word 和 16:9 PPT 的通用起点，不是学校强制标准。用户所在学校的论文模板、学院规范和最终版心宽度优先。Word 中缩放图片会同比缩放图中文字，尽量让 MATLAB 导出或显示尺寸与 Word 中最终插入尺寸一致。