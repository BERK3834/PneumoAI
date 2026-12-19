from pathlib import Path
import hashlib, shutil, zipfile, json, csv

checks=Path(__file__).resolve().parent
base=checks.parents[1]/'v04_derin_ogrenme/Kaggle_UcSinif'
v1=base/'v1_veri'; v2=base/'v2_onisleme'
result=checks/'v1_1_real_20261202_b'
assert (result/'STATUS.txt').read_text().startswith('COMPLETED')
s=json.loads((result/'summary.json').read_text(encoding='utf-8-sig'))
assert (s['SourceImages'],s['Accepted'],s['Excluded'],s['OriginalTest'])==(5856,5377,479,624)
assert s['DeduplicatedTest']<=624
rows=list(csv.DictReader((result/'class_retention.csv').open(encoding='utf-8-sig')))
assert sum(int(r['Original']) for r in rows)==5856
assert sum(int(r['Accepted']) for r in rows)==5377
assert sum(int(r['Test']) for r in rows)==624
target=v1/'GERCEK_V1_1_SONUCLARI';target.mkdir(exist_ok=True)
for f in result.iterdir():
    if f.is_file():shutil.copy2(f,target/f.name)
shutil.copy2(checks/'v1_1_tests.log',v1/'TEST_SONUCU.log')
shutil.copy2(checks/'v1_1_tests.log',v2/'TEST_SONUCU.log')
archive_sha='F569FE885B0F921E836F3D6BCC8D7B3442F5E0CA4DB4533D06B8CF25D2114EA1'
(v1/'DATASET_ARCHIVE_SHA256.txt').write_text(archive_sha+'  C:/Users/ASUS/Desktop/archive.zip\n',encoding='utf-8')
for version,p in [('v1_veri',v1),('v2_onisleme',v2)]:
    (p/'SHA256SUMS.txt').write_text(''.join(hashlib.sha256(f.read_bytes()).hexdigest()+'  '+f.relative_to(p).as_posix()+'\n'
        for f in sorted(p.rglob('*')) if f.is_file() and f.name!='SHA256SUMS.txt' and not f.name.endswith('.bak')),encoding='utf-8')
    path=base/'TESLIM_ZIP'/('PneumoAI_Kaggle_'+version+'.zip')
    if path.exists() and not path.with_suffix('.zip.pre_v1_1.bak').exists():shutil.copy2(path,path.with_suffix('.zip.pre_v1_1.bak'))
    with zipfile.ZipFile(path,'w',zipfile.ZIP_DEFLATED) as z:
        for f in sorted(p.rglob('*')):
            if f.is_file() and not f.name.endswith('.bak'):z.write(f,version+'/'+f.relative_to(p).as_posix())
    with zipfile.ZipFile(path) as z:
        assert z.testzip() is None
        for line in z.read(version+'/SHA256SUMS.txt').decode().splitlines():
            h,n=line.split('  ',1);assert hashlib.sha256(z.read(version+'/'+n)).hexdigest()==h
    path.with_suffix('.zip.sha256').write_text(hashlib.sha256(path.read_bytes()).hexdigest()+'  '+path.name+'\n')
zip_path=base/'TESLIM_ZIP/PneumoAI_Kaggle_V1_1.zip'
with zipfile.ZipFile(zip_path,'w',zipfile.ZIP_DEFLATED) as z:
    for f in sorted(v1.rglob('*')):
        if f.is_file() and not f.name.endswith('.bak'):z.write(f,'PneumoAI_Kaggle_V1_1/'+f.relative_to(v1).as_posix())
    for relative in ['+cxr/label.m','+cxr/pipeline.m','+cxr/preprocess.m','run_tests.m']:
        z.write(v2/relative,'PneumoAI_Kaggle_V1_1/V2_ORTAK_KOD/'+relative)
with zipfile.ZipFile(zip_path) as z:
    assert z.testzip() is None
    for line in z.read('PneumoAI_Kaggle_V1_1/SHA256SUMS.txt').decode().splitlines():
        h,n=line.split('  ',1);assert hashlib.sha256(z.read('PneumoAI_Kaggle_V1_1/'+n)).hexdigest()==h
zip_path.with_suffix('.zip.sha256').write_text(hashlib.sha256(zip_path.read_bytes()).hexdigest()+'  '+zip_path.name+'\n')
print(json.dumps({'zip':str(zip_path),'summary':s,'classes':rows},ensure_ascii=False,indent=2))
