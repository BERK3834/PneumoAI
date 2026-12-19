from pathlib import Path
import hashlib,json,zipfile
root=Path.cwd()
source=root/'PneumoAI_Surumler/v04_derin_ogrenme/Kaggle_UcSinif/v4_uygulama'
archive=source.parent/'TESLIM_ZIP/PneumoAI_Kaggle_V4_20261217.zip'
assert not archive.exists()
hashes={p.relative_to(source).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in source.rglob('*') if p.is_file() and p.name!='SHA256SUMS.json'}
(source/'SHA256SUMS.json').write_text(json.dumps(hashes,indent=2),encoding='utf-8')
with zipfile.ZipFile(archive,'w',compression=zipfile.ZIP_DEFLATED) as z:
    for p in source.rglob('*'):
        if p.is_file():
            assert p.suffix!='.mat' or p.relative_to(source).as_posix()=='models/selected_model.mat'
            z.write(p,p.relative_to(source).as_posix())
with zipfile.ZipFile(archive) as z:
    assert z.testzip() is None
    for name,h in hashes.items():assert hashlib.sha256(z.read(name)).hexdigest()==h
evidence={'Archive':str(archive),'Files':len(hashes)+1,'Bytes':archive.stat().st_size,'SHA256':hashlib.sha256(archive.read_bytes()).hexdigest(),'CRC':'PASS','Members':'PASS'}
(Path(__file__).parent/'v4_package_verification_20261217.json').write_text(json.dumps(evidence,indent=2),encoding='utf-8')
print(json.dumps(evidence))

