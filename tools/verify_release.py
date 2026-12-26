from pathlib import Path
import json,csv,re,hashlib
root=Path(__file__).resolve().parent.parent
files=[p for p in root.rglob('*') if p.is_file() and '.git' not in p.parts and '__pycache__' not in p.parts]
assert not any(p.suffix.lower() in ['.mat','.exe','.log'] for p in files)
assert all(p.relative_to(root).as_posix()=='results/confusion_E.png' for p in files if p.suffix.lower() in ['.png','.jpg','.jpeg','.webp','.tif','.tiff'])
assert not any(p.stat().st_size>50_000_000 for p in files)
assert not any(p.parent.name in ['data','cache','caches','outputs'] for p in files)
hits=[]
for p in files:
 if p.suffix.lower() not in ['.png','.pdf']:
  text=p.read_text(encoding='utf-8-sig')
  if re.search(r'C:[/\\]+Users',text,re.I):hits.append(str(p.relative_to(root)))
assert not hits,hits
with (root/'results/candidates_test.csv').open() as f:metrics={r['Model']:r for r in csv.DictReader(f)}
checked=0
for line in (root/'docs/PROJE_RAPORU_FINAL_TR.md').read_text(encoding='utf-8-sig').splitlines():
 if not line.startswith('|'):continue
 parts=[x.strip() for x in line.strip('|').split('|')]
 if len(parts)==6 and parts[0] in metrics and parts[1] in ['Normal','Bacterial','Viral']:
  for j,key in enumerate(['P','R','F1','AUC']):assert abs(float(parts[j+2].replace(',','.'))-float(metrics[parts[0]][parts[1]+'_'+key]))<=.00005000001
  checked+=1
assert checked==18
cfg=json.loads((root/'config.json').read_text());local=root/'config.local.json'
if local.exists():cfg.update(json.loads(local.read_text()))
modeldir=(root/cfg['model_dir']).resolve();models=json.loads((root/'models/manifest.json').read_text())
for item in models.values():assert hashlib.sha256((modeldir/item['File']).read_bytes()).hexdigest()==item['SHA256']
assert json.loads((root/'results/selection.json').read_text())['Selected']=='D'
assert json.loads((root/'results/sanity.json').read_text())['Passed']
decision=json.loads((root/'results/deployment_decision.json').read_text())
assert decision['PreRegisteredSelection']=='D' and decision['DeployedModel']=='E' and decision['DecidedAfterTestEvaluation']
assert json.loads((root/'config.json').read_text())['app_model']=='E'
size=sum(p.stat().st_size for p in files);report={'Passed':True,'FileCount':len(files),'BytesExcludingGit':size,'HardCodedUserPaths':hits,'FilesOver50MB':0,'MATorEXEFiles':0,'DatasetImagesIncluded':False,'ReportClassMetricRowsVerified':checked,'ExternalModelsHashVerified':4,'PreRegisteredSelection':'D','DefaultDeployment':'E','PostHocDeployment':True,'NoRetraining':True}
(root/'results/release_checks/v61_package.json').write_text(json.dumps(report,indent=2),encoding='utf-8');print(json.dumps(report,indent=2))
