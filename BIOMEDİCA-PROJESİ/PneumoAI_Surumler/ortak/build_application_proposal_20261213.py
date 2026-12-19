from pathlib import Path
import re, html, json, subprocess
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, PageBreak, Table, TableStyle
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from pypdf import PdfReader
from PIL import Image, ImageDraw

root=Path(__file__).resolve().parents[1]/'v04_derin_ogrenme'/'PROJE_RAPORLARI'
src=root/'PneumoAI_Uygulama_Odakli_Teknik_Proposal_TR.md'
out=src.with_suffix('.pdf')
check=root/'proposal_uygulama_kontrol_20261213'
check.mkdir(exist_ok=True)
text=src.read_text(encoding='utf-8')
pdfmetrics.registerFont(TTFont('TR','C:/Windows/Fonts/arial.ttf'))
pdfmetrics.registerFont(TTFont('TRB','C:/Windows/Fonts/arialbd.ttf'))
pdfmetrics.registerFontFamily('TR',normal='TR',bold='TRB',italic='TR',boldItalic='TRB')
styles=getSampleStyleSheet()
for st in styles.byName.values():st.fontName='TR'
styles['Normal'].fontSize=10.2;styles['Normal'].leading=14.7;styles['Normal'].spaceAfter=8
styles['Title'].fontName='TRB';styles['Title'].fontSize=26;styles['Title'].leading=31
styles['Heading1'].fontName='TRB';styles['Heading1'].fontSize=17;styles['Heading1'].leading=21;styles['Heading1'].textColor=colors.HexColor('#133C55')
styles['Heading2'].fontName='TRB';styles['Heading2'].fontSize=11.5;styles['Heading2'].leading=15;styles['Heading2'].spaceBefore=12
styles.add(ParagraphStyle('CellTR',fontName='TR',fontSize=8.5,leading=11.5,spaceAfter=0))
styles.add(ParagraphStyle('UrlTR',parent=styles['Normal'],fontSize=8.5,leading=12,splitLongWords=True,textColor=colors.HexColor('#126B82')))
def fmt(t):
    t=html.escape(t)
    t=re.sub(r'\*\*(.*?)\*\*',r'<b>\1</b>',t)
    if t.startswith('https://'):t=f'<link href="{t}">{t}</link>'
    return t
story=[]; htmlparts=[]
chapters=re.split(r'\n---\n',text)
for ci,ch in enumerate(chapters):
    if ci:story.append(PageBreak())
    if ci==1:
        story.append(Paragraph('İçindekiler',styles['Heading1']))
        for c in chapters[1:]:
            h=c.strip().splitlines()[0].lstrip('# ').strip()
            story.append(Paragraph(fmt(h),styles['Normal']))
        story.append(PageBreak())
    lines=ch.strip().splitlines();i=0
    while i<len(lines):
        line=lines[i].strip()
        if not line:i+=1;continue
        if line.startswith('|'):
            rows=[]
            while i<len(lines) and lines[i].strip().startswith('|'):
                cells=[v.strip() for v in lines[i].strip().strip('|').split('|')]
                if not all(re.fullmatch(r'[-: ]+',v) for v in cells):rows.append(cells)
                i+=1
            widths=[(A4[0]-100)/len(rows[0])]*len(rows[0])
            cells=[[Paragraph(fmt(v),styles['CellTR']) for v in row] for row in rows]
            tbl=Table(cells,colWidths=widths,repeatRows=1,hAlign='LEFT')
            tbl.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,0),colors.HexColor('#DCECF1')),('VALIGN',(0,0),(-1,-1),'TOP'),('GRID',(0,0),(-1,-1),.4,colors.HexColor('#B7C9D1')),('LEFTPADDING',(0,0),(-1,-1),7),('RIGHTPADDING',(0,0),(-1,-1),7),('TOPPADDING',(0,0),(-1,-1),7),('BOTTOMPADDING',(0,0),(-1,-1),7)]))
            story.extend([tbl,Spacer(1,10)])
            htmlparts.append('<table>'+''.join('<tr>'+''.join('<td>'+fmt(v)+'</td>' for v in row)+'</tr>' for row in rows)+'</table>')
            continue
        if line.startswith('# '):
            val=line[2:];style=styles['Title'] if ci==0 else styles['Heading1'];tag='h1'
        elif line.startswith('## '):val=line[3:];style=styles['Heading2'];tag='h2'
        elif line.startswith('- '):val='• '+line[2:];style=styles['Normal'];tag='p'
        else:val=line;style=styles['UrlTR'] if line.startswith('https://') else styles['Normal'];tag='p'
        story.append(Paragraph(fmt(val),style));htmlparts.append(f'<{tag}>{fmt(val)}</{tag}>');i+=1
def footer(c,doc):
    c.saveState();c.setStrokeColor(colors.HexColor('#C5D7DF'));c.line(50,40,A4[0]-50,40)
    c.setFont('TR',8);c.setFillColor(colors.HexColor('#426170'))
    c.drawString(50,27,'PneumoAI | Ayrıntılı proje önerisi ve teknik planlama')
    c.drawRightString(A4[0]-50,27,str(doc.page));c.restoreState()
SimpleDocTemplate(str(out),pagesize=A4,leftMargin=50,rightMargin=50,topMargin=43,bottomMargin=55,title='PneumoAI — Uygulama Odaklı Teknik Proposal',author='PneumoAI Proje Grubu').build(story,onFirstPage=footer,onLaterPages=footer)
src.with_suffix('.html').write_text('<!doctype html><html lang="tr"><meta charset="utf-8"><title>PneumoAI teknik planlama</title><style>body{max-width:900px;margin:45px auto;font:16px/1.6 Arial;color:#203341;padding:0 24px}h1{color:#133c55;margin-top:45px}h2{color:#155976}table{border-collapse:collapse;width:100%;font-size:14px}td{border:1px solid #bccdd5;padding:10px;vertical-align:top}tr:first-child{background:#dcecf1}a{overflow-wrap:anywhere}</style>'+''.join(htmlparts)+'</html>',encoding='utf-8')
r=PdfReader(out);full='\n'.join(p.extract_text() for p in r.pages)
for bad in ['0.528','5377','3805','V3','V2.1','tamamlandı','hipotez','ResNet-18','altı aday','üç kol']:
    assert not re.search(r'\b'+re.escape(bad)+r'\b',full),bad
for required in ['öğrenme','Segmentasyon','padding','makro F1','Grup iş planı','Kaynakça']:
    assert required.lower() in full.lower(),required
assert all(p.extract_text().strip() for p in r.pages)
subprocess.run(['pdftoppm','-scale-to','600','-png',str(out),str(check/'page')],check=True)
files=sorted(check.glob('page-*.png'))
for k in range(0,len(files),9):
    canvas=Image.new('RGB',(1050,1550),'#dddddd');d=ImageDraw.Draw(canvas)
    for j,f in enumerate(files[k:k+9]):
        im=Image.open(f).convert('RGB');im.thumbnail((330,485));x=(j%3)*350+10;y=(j//3)*515+22
        canvas.paste(im,(x,y));d.text((x,y-16),f.stem,fill='black')
    canvas.save(check/f'contact_{k//9+1}.png')
evidence={'pdf':str(out),'pages':len(r.pages),'words_approx':len(text.split()),'unicode_text_checks':'PASS','proposal_only_scope_checks':'PASS','rendered_pages':len(files),'size_bytes':out.stat().st_size}
(check/'validation.json').write_text(json.dumps(evidence,ensure_ascii=False,indent=2),encoding='utf-8')
print(json.dumps(evidence,ensure_ascii=True))

