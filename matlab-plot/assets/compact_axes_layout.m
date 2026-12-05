function compact_axes_layout(ax)
% 根据坐标轴文字的实际占用空间，紧凑排列并对齐绘图区
% 应在曲线、标签、刻度、图例和色条设置完成后调用
% 多坐标轴共用相同的绘图区左右边界
% 不改变图窗尺寸、字体、字号、数据或坐标范围

ax = ax(:);
n = numel(ax);

if n == 0
    return;
end

% 单图形状由创建图窗时的模式决定
fig = ancestor(ax(1), 'figure');
shape = '';
if n == 1 && isappdata(fig, 'PaperAxesShape')
    shape = getappdata(fig, 'PaperAxesShape');
end
if strcmp(shape, '5:4')
    pbaspect(ax(1), [5, 4, 1]);
end

% 更新刻度和文字尺寸
drawnow;

% 获取所有坐标轴的文字边距
inset = zeros(n, 4);

for i = 1:n
    set(ax(i), 'Units', 'normalized');
    inset(i, :) = ax(i).TightInset;
end

% 以所有坐标轴中最大的文字边距作为公共边距
outerMargin = 0.015;
leftMargin = max(inset(:, 1)) + outerMargin;
bottomMargin = max(inset(:, 2)) + outerMargin;
rightMargin = max(inset(:, 3)) + outerMargin;
topMargin = max(inset(:, 4)) + outerMargin;

% 计算可用绘图区
plotWidth = 1 - leftMargin - rightMargin;
plotHeight = 1 - bottomMargin - topMargin;

if plotWidth <= 0 || plotHeight <= 0
    warning('坐标轴标签占用空间过大，无法自动紧凑布局。');
    return;
end

% 单图按实际物理尺寸约束绘图区形状
if ~isempty(shape)
    oldUnits = fig.Units;
    fig.Units = 'centimeters';
    figSize = fig.Position(3:4);
    fig.Units = oldUnits;
    availableW = plotWidth * figSize(1);
    availableH = plotHeight * figSize(2);
    if strcmp(shape, '5:4')
        ratio = 5/4;
        height = min(availableH, availableW / ratio);
        w = height * ratio / figSize(1);
        h = height / figSize(2);
    else
        % 保留横向长方形；有足够空间时不人为限制比例
        w = plotWidth;
        h = min(availableH, availableW / 1.05) / figSize(2);
    end
    ax(1).Position = [leftMargin + (plotWidth-w)/2, ...
        bottomMargin + (plotHeight-h)/2, w, h];
    if strcmp(shape, '5:4')
        pbaspect(ax(1), [5, 4, 1]);
    else
        pbaspect(ax(1), 'auto');
    end
    drawnow;
    return;
end

% 根据坐标系数量设置尽可能小的间距
if n == 1
    gap = 0;
else
    gap = min(0.025, plotHeight * 0.04 / (n - 1));
end

axesHeight = (plotHeight - gap * (n - 1)) / n;

% 按从上到下顺序设置坐标轴位置
for i = 1:n
    bottom = 1 - topMargin - i * axesHeight - (i - 1) * gap;

    set(ax(i), 'Position', ...
        [leftMargin, bottom, plotWidth, axesHeight]);
end

drawnow;

end
