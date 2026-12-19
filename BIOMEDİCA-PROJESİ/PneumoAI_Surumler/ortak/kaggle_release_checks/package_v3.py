"""Package code and evidence only; never ship a synthetic model as pneumonia model."""
from pathlib import Path
import hashlib
import json
import shutil
import zipfile
from html import escape

WORK = Path(__file__).resolve().parents[3]
CHECKS = Path(__file__).parent
SERIES = WORK / 'PneumoAI_Surumler/v04_derin_ogrenme/Kaggle_UcSinif'
REPORTS = WORK / 'PneumoAI_Surumler/v04_derin_ogrenme/PROJE_RAPORLARI'
SOURCE = SERIES / 'v3_egitim'
ZIP = SERIES / 'TESLIM_ZIP/PneumoAI_Kaggle_V3_20261211.zip'


def sha(data):
    return hashlib.sha256(data).hexdigest()


def main():
    assert not ZIP.exists()
    test = json.loads((CHECKS / 'v3_tests_20261211_r2/test_summary.json').read_text(encoding='utf-8-sig'))
    preflight = json.loads((CHECKS / 'v3_preflight_20261211_r2/preflight.json').read_text(encoding='utf-8-sig'))
    assert test['Passed'] and test['SyntheticTrainingPerformed'] and not test['PneumoniaModelTrained']
    assert preflight['Accepted'] == 5377 and preflight['OriginalTest'] == 624 and preflight['DeduplicatedTest'] == 618
    assert preflight['CPUReady'] is False and preflight['GPUReady'] is False
    assert all(not r['PretrainedWeightsLoaded'] for r in preflight['Networks'])
    assert 'PASS production guard' in (CHECKS / 'v3_setup_guard_20261211.log').read_text(encoding='utf-8', errors='replace')
    evidence = SOURCE / 'DOGRULAMA_KANITLARI'
    evidence.mkdir(exist_ok=False)
    for name in ['v3_tests_20261211_r2.log', 'v3_preflight_20261211_r2.log',
                 'v3_setup_guard_20261211.log', 'v3_report_check_20261211.log', 'v3_mlint_20261211.txt']:
        shutil.copy2(CHECKS / name, evidence / name)
    shutil.copy2(CHECKS / 'v3_tests_20261211_r2/test_summary.json', evidence / 'test_summary.json')
    shutil.copy2(CHECKS / 'v3_preflight_20261211_r2/preflight.json', evidence / 'preflight.json')
    shutil.copy2(CHECKS / 'v3_setup_guard_20261211/environment.json', evidence / 'environment_final.json')
    guide = REPORTS / 'TEKNIK_GEREKCE_VE_SAVUNMA_REHBERI_TR.md'
    shutil.copy2(guide, SOURCE / 'GENEL_TEKNIK_SAVUNMA_REHBERI_TR.md')
    # Refresh the existing reading copy, using only escaped local document text.
    blocks = []
    for line in guide.read_text(encoding='utf-8').splitlines():
        if line.startswith('#'):
            level = len(line) - len(line.lstrip('#'))
            blocks.append(f'<h{level}>{escape(line[level:].strip())}</h{level}>')
        elif line.strip():
            blocks.append('<p>' + escape(line) + '</p>')
    html = '<!doctype html><html lang="tr"><meta charset="UTF-8"><title>PneumoAI teknik rehber</title><style>body{font:17px/1.6 system-ui;max-width:980px;margin:40px auto;padding:20px}h2{border-top:1px solid #bbb;padding-top:20px}p{overflow-wrap:anywhere}</style>' + ''.join(blocks) + '</html>'
    guide.with_suffix('.html').write_text(html, encoding='utf-8')
    files = sorted(p for p in SOURCE.rglob('*') if p.is_file())
    assert not any(p.suffix.lower() == '.mat' for p in files)
    assert sum(p.stat().st_size for p in files) < 5 * 1024**2
    hashes = {p.relative_to(SOURCE).as_posix(): sha(p.read_bytes()) for p in files}
    (SOURCE / 'SHA256SUMS.json').write_text(json.dumps(hashes, indent=2), encoding='utf-8')
    files = sorted(p for p in SOURCE.rglob('*') if p.is_file())
    with zipfile.ZipFile(ZIP, 'x', zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for p in files:
            archive.write(p, 'V3_GUNCEL/' + p.relative_to(SOURCE).as_posix())
    with zipfile.ZipFile(ZIP) as archive:
        assert archive.testzip() is None
        for p in files:
            assert sha(archive.read('V3_GUNCEL/' + p.relative_to(SOURCE).as_posix())) == sha(p.read_bytes())
    result = dict(Passed=True, Files=len(files), Bytes=ZIP.stat().st_size,
                  SHA256=sha(ZIP.read_bytes()), RawDataIncluded=False,
                  TrainedPneumoniaModelIncluded=False, SyntheticModelIncluded=False,
                  CRCAndMemberHashesVerified=True)
    (CHECKS / 'v3_package_verification_20261211.json').write_text(json.dumps(result, indent=2), encoding='utf-8')
    print(json.dumps(result, indent=2))


if __name__ == '__main__':
    main()
