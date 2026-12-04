from pathlib import Path
import contextlib
import csv
import io
import struct
import sys
import tempfile
import unittest

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'scripts'))
from convert_wdf_csv import convert


@contextlib.contextmanager
def test_workspace():
    # 测试产物留在当前工作目录，遵守不批量删除文件的项目约定
    yield tempfile.mkdtemp(prefix='wdf-test-', dir=Path.cwd())


def make_wdf(path, first, second, endian='Big', history=1):
    # 人工构造已知整数、倍率、偏移及时间轴，避免依赖实验数据
    def chunk(name, data):
        return name + struct.pack('>Q', len(data)) + data + b'\xff' * 4

    dtype = '>i2' if endian == 'Big' else '<i2'
    raw = np.array([first, second], dtype=dtype).tobytes()
    text = f'''$PublicInfo
Model DL350
Endian {endian}
DataFormat Trace
TraceTotalNumber 2
DataOffset 20
$Group1
BlockNumber {history}
TraceName CH1 CH2
BlockSize {len(first)} {len(second)}
VResolution 0.5 2
VOffset 1 -1
VDataType IS2 IS2
VUnit V A
VIllegalData -32768 -32768
HResolution 0.25 0.25
HOffset -1 -1
HUnit s s
$PrivateInfo
StartOffset1 0 0
'''
    path.write_bytes(b'%WDF' + struct.pack('>I', 8) + chunk(b'DrAW', raw) + chunk(b'XHDR', text.encode()) + chunk(b'FeND', b''))


class ConversionTests(unittest.TestCase):
    def test_filter_alignment_and_zero_values(self):
        for endian in ('Big', 'Little'):
            with self.subTest(endian=endian), test_workspace() as folder:
                path = Path(folder) / 'sample.WDF'
                make_wdf(path, [-32768, 0, 2, 4, 6], [1, 0, -32768, 3, 4], endian)
                with contextlib.redirect_stdout(io.StringIO()) as log:
                    convert(path, Path(folder) / 'csv', False)
                with (Path(folder) / 'csv/sample.csv').open(encoding='utf-8-sig') as stream:
                    rows = list(csv.reader(stream))
                self.assertEqual(rows[0], ['Time_s', 'CH1_V', 'CH2_A'])
                # 起始缺失和中间任一通道缺失均删除整行，零值及负时间保留
                np.testing.assert_allclose(np.array(rows[1:], float), [[-0.75, 1, -1], [-0.25, 3, 5], [0, 4, 7]])
                self.assertIn('删除 2 行，保留 3 行', log.getvalue())
                self.assertFalse((Path(folder) / 'csv/sample.csv.partial').exists())
                with self.assertRaises(FileExistsError):
                    convert(path, Path(folder) / 'csv', False)

    def test_all_invalid_and_dry_run(self):
        with test_workspace() as folder:
            path = Path(folder) / 'empty.WDF'
            output = Path(folder) / 'csv'
            make_wdf(path, [-32768, -32768], [0, 1])
            convert(path, output, True)
            self.assertFalse(output.exists())
            convert(path, output, False)
            self.assertEqual(len((output / 'empty.csv').read_text(encoding='utf-8-sig').splitlines()), 1)

    def test_unsupported_history_and_truncated_file(self):
        with test_workspace() as folder:
            path = Path(folder) / 'bad.WDF'
            output = Path(folder) / 'csv'
            make_wdf(path, [1, 2], [3, 4], history=2)
            with self.assertRaises(ValueError):
                convert(path, output, False)
            path.write_bytes(b'%WDF' + struct.pack('>I', 8) + b'XHDR')
            with self.assertRaises(ValueError):
                convert(path, output, False)
            self.assertFalse(output.exists())


if __name__ == '__main__':
    unittest.main()
