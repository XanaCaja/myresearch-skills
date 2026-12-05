function [fig, ax] = subplot_standard(n, figName, shape)
% 创建论文中上下排列的1、2或3个坐标系
% n = 1：单坐标系，默认长方形12 cm × 7.5 cm
% shape = '5:4'：仅用于 n = 1，固定5:4坐标区，Figure 12 × 9.5 cm
% 旧参数 'square' 兼容映射到5:4格式
% shape = 'rectangle'：长方形坐标区
% n = 2：上下两个坐标系，图片尺寸12 cm × 8.5 cm
% n = 3：上下三个坐标系，图片尺寸12 cm × 10.5 cm
% 返回的ax按照从上到下的顺序排列
% 本函数只显示图窗，不自动保存图片或写入文件

if nargin < 1
    n = 2;
end

if nargin < 2 || isempty(figName)
    figName = '论文多坐标系图';
end

% 单坐标系复用统一图窗格式
if nargin < 3 || isempty(shape)
    shape = 'rectangle';
end
if n == 1
    if strcmpi(shape, '5:4') || strcmpi(shape, 'square')
        fig = figure_standard(5, figName);
    elseif strcmpi(shape, 'rectangle')
        fig = figure_standard(1, figName);
    else
        error('单坐标系形状必须为 5:4 或 rectangle。');
    end
    ax = axes('Parent', fig);
    return;
end
if ~strcmpi(shape, 'rectangle')
    error('形状参数仅用于单坐标系。');
end

% 根据坐标系数量设置图窗尺寸和坐标轴位置
switch n
    case 2
        W = 12;
        H = 8.5;
        pos = [
            0.12, 0.54, 0.84, 0.36;
            0.12, 0.10, 0.84, 0.36
        ];

    case 3
        W = 12;
        H = 10.5;
        pos = [
            0.12, 0.69, 0.84, 0.22;
            0.12, 0.39, 0.84, 0.22;
            0.12, 0.09, 0.84, 0.22
        ];

    otherwise
        error('坐标系数量必须为1、2或3。');
end

% 创建白色背景图窗
fig = figure('Units', 'centimeters', ...
    'Position', [5, 5, W, H], ...
    'Color', 'w', 'Name', figName, 'NumberTitle', 'off');
set(fig, 'DefaultAxesLabelFontSizeMultiplier', 1, ...
    'DefaultAxesFontName', 'Times New Roman', ...
    'DefaultLegendFontName', 'Times New Roman', ...
    'DefaultTextFontName', 'SimSun', ...
    'DefaultLegendFontSize', 12, ...
    'DefaultTextFontSize', 12, ...
    'DefaultColorbarFontSize', 12, ...
    'DefaultLegendBox', 'off');

% 设置统一曲线颜色
colors = [
      0, 114, 189;
    217,  83,  25;
    237, 177,  32;
    126,  47, 142;
    119, 172,  48;
      0,   0,   0
] / 255;

% 按从上到下的顺序创建坐标系
ax = gobjects(n, 1);

for i = 1:n
    ax(i) = subplot(n, 1, i);

end

% 所有坐标系创建后再统一设置位置，避免 subplot 重叠删除
for i = 1:n
    set(ax(i), ...
        'Units', 'normalized', 'Color', 'w', ...
        'Position', pos(i, :), ...
        'FontName', 'Times New Roman', ...
        'FontSize', 12, ...
        'FontWeight', 'normal', ...
        'LineWidth', 0.75, ...
        'TickDir', 'in', ...
        'Box', 'on', ...
        'ColorOrder', colors, ...
        'XGrid', 'off', ...
        'YGrid', 'off');
end

% 设置当前图窗的默认曲线线宽
set(fig, 'DefaultLineLineWidth', 1.5);

end
