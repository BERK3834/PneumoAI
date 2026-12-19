"""Read metadata only; do not follow junctions or open file contents."""
import os, stat, heapq, json, time, shutil
from pathlib import Path

dest=Path(__file__).resolve().parent
roots=[Path('C:/Users/ASUS'),Path('C:/Program Files'),Path('C:/Program Files (x86)'),Path('C:/ProgramData')]
roots += [Path('C:/')/n for n in ['Riot Games','XboxGames','Autodesk','ClaudeBackup','ncs','ST','src','_ide','temp','$Recycle.Bin','MSOCache']]
roots += [Path('C:/Windows')/n for n in ['Temp','SoftwareDistribution/Download','Installer','Logs','Minidump','LiveKernelReports']]
folders=[];big=[];errors=[];skipped=0;files=0
def scan(path):
    global skipped,files
    total=0;count=0
    try:
        entries=list(os.scandir(path))
    except OSError as e:
        errors.append({'path':str(path),'error':type(e).__name__});return 0,0
    for entry in entries:
        try:
            info=entry.stat(follow_symlinks=False)
            if getattr(info,'st_file_attributes',0)&stat.FILE_ATTRIBUTE_REPARSE_POINT:
                skipped+=1;continue
            if entry.is_dir(follow_symlinks=False):
                size,n=scan(Path(entry.path));total+=size;count+=n
            elif entry.is_file(follow_symlinks=False):
                total+=info.st_size;count+=1;files+=1
                item=(info.st_size,entry.path,info.st_mtime)
                if len(big)<100:heapq.heappush(big,item)
                elif item>big[0]:heapq.heapreplace(big,item)
        except OSError as e:errors.append({'path':entry.path,'error':type(e).__name__})
    if total>=20*1024**2:folders.append({'path':str(path),'bytes':total,'files':count})
    return total,count
totals=[]
for root in roots:
    if root.exists():
        size,n=scan(root);totals.append({'path':str(root),'bytes':size,'files':n})
        print(json.dumps(totals[-1]),flush=True)
result={'root_totals':totals,'folders':sorted(folders,key=lambda r:r['bytes'],reverse=True),
        'largest_files':[dict(bytes=x[0],path=x[1],modified=x[2]) for x in sorted(big,reverse=True)],
        'errors':errors,'skipped_reparse_points':skipped,'files_scanned':files,
        'disk':dict(zip(['total','used','free'],shutil.disk_usage('C:/'))),
        'note':'Logical file lengths; overlapping parent/child totals, hardlinks/compression may differ from physical disk usage. Metadata only; no last-use inference.'}
(dest/'disk_taramasi.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8')
print('DONE files='+str(files)+' denied='+str(len(errors))+' skipped='+str(skipped),flush=True)
