"""Create a small reproducible delivery archive; never include the image dataset."""
import hashlib
import json
import shutil
import zipfile
from pathlib import Path

WORK = Path(__file__).resolve().parents[3]
SERIES = WORK / 'PneumoAI_Surumler/v04_derin_ogrenme/Kaggle_UcSinif'
SOURCE = SERIES / 'v2_1_hazirlik'
CHECKS = Path(__file__).parent
REAL = Path('C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_1_20261211')
ZIP = SERIES / 'TESLIM_ZIP/PneumoAI_Kaggle_V2_1_20261211.zip'


def digest(data):
    return hashlib.sha256(data).hexdigest()


def package():
    assert not ZIP.exists(), 'Refuse to replace an existing release.'
    assert (REAL / 'STATUS.txt').read_text().startswith('COMPLETED')
    assert json.loads((CHECKS / 'v21_independent_verification_20261211.json').read_text())['Passed']
    evidence = SOURCE / 'DOGRULAMA_KANITLARI'
    evidence.mkdir(exist_ok=False)
    for name in ('v21_tests_20261211_r2.log', 'v21_real_20261211.log',
                 'v21_independent_verification_20261211.json', 'v21_mlint_20261211.txt',
                 'v21_environment_20261211.log'):
        shutil.copy2(CHECKS / name, evidence / name)
    for name in ('test_summary.json', 'transformation_controls.csv'):
        shutil.copy2(CHECKS / 'v21_tests_20261211_r2' / name, evidence / name)
    shutil.copytree(REAL, SOURCE / 'GERCEK_V21_SONUCLARI')
    files = sorted(p for p in SOURCE.rglob('*') if p.is_file())
    assert sum(p.stat().st_size for p in files) < 20 * 1024**2, 'Unexpected dataset-sized release.'
    hashes = {p.relative_to(SOURCE).as_posix(): digest(p.read_bytes()) for p in files}
    (SOURCE / 'SHA256SUMS.json').write_text(json.dumps(hashes, indent=2), encoding='utf-8')
    files = sorted(p for p in SOURCE.rglob('*') if p.is_file())
    ZIP.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(ZIP, 'x', compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for path in files:
            archive.write(path, 'V2_1_GUNCEL/' + path.relative_to(SOURCE).as_posix())
    with zipfile.ZipFile(ZIP) as archive:
        assert archive.testzip() is None
        assert len(archive.namelist()) == len(files)
        for path in files:
            name = 'V2_1_GUNCEL/' + path.relative_to(SOURCE).as_posix()
            assert digest(archive.read(name)) == digest(path.read_bytes())
    result = dict(Zip=str(ZIP), Files=len(files), Bytes=ZIP.stat().st_size,
                  SHA256=digest(ZIP.read_bytes()), CRCAndMemberSHA256Verified=True,
                  ContainsRawDataset=False, ContainsFullPreprocessedDataset=False)
    (CHECKS / 'v21_package_verification_20261211.json').write_text(json.dumps(result, indent=2), encoding='utf-8')
    print(json.dumps(result, indent=2))


if __name__ == '__main__':
    package()
