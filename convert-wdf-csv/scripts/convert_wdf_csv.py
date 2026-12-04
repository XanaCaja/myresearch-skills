from pathlib import Path
import argparse
import csv
import struct
import numpy as np


def read_header(path):
    # 根据横河 DL350 官方说明读取数据块和通道信息
    with path.open('rb') as stream:
        header = stream.read(8)
        if header[:4] != b'%WDF':
            raise ValueError(f'{path.name}: 文件标识不正确')
        if len(header) != 8:
            raise ValueError(f'{path.name}: 文件头不完整')
        stream.seek(struct.unpack('>I', header[4:])[0])
        data_blocks = []
        while True:
            chunk = stream.read(12)
            if len(chunk) != 12:
                raise ValueError(f'{path.name}: 数据块头不完整')
            name, size = chunk[:4], struct.unpack('>Q', chunk[4:])[0]
            if stream.tell() + size + 4 > path.stat().st_size:
                raise ValueError(f'{path.name}: 数据块超出文件范围')
            if name == b'DrAW':
                data_blocks.append((stream.tell(), stream.tell() + size))
            if name == b'XHDR':
                content = stream.read(size).decode('latin1')
                break
            if name == b'FeND':
                raise ValueError(f'{path.name}: 缺少 XHDR')
            stream.seek(size + 4, 1)
    public, groups, private = {}, [], {}
    section = public
    for line in content.splitlines():
        values = line.split()
        if not values or line.startswith('//'):
            continue
        if values[0].startswith('$Group'):
            section = {}
            groups.append(section)
        elif values[0] == '$PrivateInfo':
            section = private
        elif not values[0].startswith('$'):
            section[values[0]] = values[1:]
    if public.get('Model') != ['DL350'] or public.get('DataFormat') != ['Trace']:
        raise ValueError(f'{path.name}: 当前脚本仅支持 DL350 Trace 格式')
    if not groups or not data_blocks:
        raise ValueError(f'{path.name}: 缺少通道说明或普通波形数据块')
    public['_data_blocks'] = data_blocks
    return public, groups, private


def convert(path, output, dry_run):
    public, groups, private = read_header(path)
    channels = []
    position = int(public['DataOffset'][0])
    if public['Endian'][0] not in ('Big', 'Little'):
        raise ValueError(f'{path.name}: 不支持的字节序')
    endian = '>' if public['Endian'][0] == 'Big' else '<'
    types = {'IS2': 'i2'}
    for group in groups:
        if int(group['BlockNumber'][0]) != 1:
            raise ValueError(f'{path.name}: 存在多段历史数据，需单独处理')
        for index, name in enumerate(group['TraceName']):
            count = int(group['BlockSize'][index])
            if group['VDataType'][index] not in types:
                raise ValueError(f'{path.name}: 当前脚本仅验证过 IS2 模拟通道')
            dtype = np.dtype(endian + types[group['VDataType'][index]])
            channel = {key: group[key][index] for key in ['VResolution', 'VOffset', 'VUnit', 'HResolution', 'HOffset', 'HUnit', 'VIllegalData']}
            channel.update(name=name, count=count, dtype=dtype, position=position)
            channels.append(channel)
            position += count * dtype.itemsize
    if not any(start <= int(public['DataOffset'][0]) < position <= end for start, end in public['_data_blocks']):
        raise ValueError(f'{path.name}: 数据范围不在单个普通波形数据块内')
    if len(channels) != int(public['TraceTotalNumber'][0]):
        raise ValueError(f'{path.name}: 通道数不一致')
    axes = {(c['count'], c['HResolution'], c['HOffset'], c['HUnit']) for c in channels}
    if len(axes) != 1:
        raise ValueError(f'{path.name}: 各通道时间轴不同，需单独处理')
    if any(float(x) != 0 for x in private.get('StartOffset1', ['0'])):
        raise ValueError(f'{path.name}: 通道存在采样相位偏移，需单独处理')
    count = channels[0]['count']
    if count <= 0 or channels[0]['HUnit'] != 's':
        raise ValueError(f'{path.name}: 点数或时间单位不支持')
    print(f'{path.name}: {count:,} 点，{len(channels)} 通道，采样间隔 {channels[0]["HResolution"]} s', flush=True)
    if dry_run:
        return
    target = output / (path.stem + '.csv')
    if target.exists():
        raise FileExistsError(f'目标文件已存在：{target}')
    output.mkdir(parents=True, exist_ok=True)
    partial = target.with_suffix('.csv.partial')
    arrays = [np.memmap(path, dtype=c['dtype'], mode='r', offset=c['position'], shape=(count,)) for c in channels]
    # 分块换算，只保留时间和全部通道均为有限值的完整行
    kept = 0
    with partial.open('x', encoding='utf-8-sig', newline='') as stream:
        csv.writer(stream).writerow(['Time_s'] + [f'{c["name"]}_{c["VUnit"]}' for c in channels])
        for start in range(0, count, 100000):
            end = min(start + 100000, count)
            data = np.empty((end - start, len(channels) + 1))
            data[:, 0] = np.arange(start, end) * float(channels[0]['HResolution']) + float(channels[0]['HOffset'])
            for index, (channel, raw) in enumerate(zip(channels, arrays)):
                values = raw[start:end]
                data[:, index + 1] = values.astype(float) * float(channel['VResolution']) + float(channel['VOffset'])
                if channel['VIllegalData'] != '?':
                    data[values == float(channel['VIllegalData']), index + 1] = np.nan
            valid = np.isfinite(data).all(axis=1)
            kept += int(valid.sum())
            np.savetxt(stream, data[valid], fmt='%.12g', delimiter=',')
    partial.rename(target)
    print(f'原始 {count:,} 行，删除 {count-kept:,} 行，保留 {kept:,} 行', flush=True)
    if kept == 0:
        print('没有有效采样点，CSV 仅包含表头', flush=True)
    print(f'已生成 {target.name}：{target.stat().st_size:,} 字节', flush=True)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--source', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--dry-run', action='store_true')
    args = parser.parse_args()
    files = [args.source] if args.source.is_file() else sorted(p for p in args.source.iterdir() if p.is_file() and p.suffix.lower() == '.wdf')
    if not files or any(p.suffix.lower() != '.wdf' for p in files):
        parser.error('未找到 WDF 文件')
    if not args.dry_run:
        # 先核对全部文件及同名目标，避免写出部分结果后才发现格式不支持
        for file in files:
            convert(file, args.output, True)
            if (args.output / (file.stem + '.csv')).exists() or (args.output / (file.stem + '.csv.partial')).exists():
                raise FileExistsError(f'{file.stem}: 目标文件或未完成文件已存在')
    for file in files:
        convert(file, args.output, args.dry_run)
