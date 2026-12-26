from pathlib import Path
import os,html,re,json
from reportlab.platypus import SimpleDocTemplate,Paragraph,Spacer,Table,TableStyle
from reportlab.lib.styles import getSampleStyleSheet
from reportlab.lib import colors
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from pypdf import PdfReader
root=Path(__file__).resolve().parent.parent
fonts=Path(os.environ.get('WINDIR','C:/Windows'))/'Fonts'
pdfmetrics.registerFont(TTFont('Arial',str(fonts/'arial.ttf')));pdfmetrics.registerFont(TTFont('ArialBold',str(fonts/'arialbd.ttf')))
styles=getSampleStyleSheet()
for s in styles.byName.values():s.fontName='Arial';s.leading=12
for n in ['Heading1','Heading2']:styles[n].fontName='ArialBold';styles[n].keepWithNext=True
styles['BodyText'].spaceBefore=3;styles['BodyText'].spaceAfter=3
lines=(root/'docs/PROJE_RAPORU_FINAL_TR.md').read_text(encoding='utf-8').splitlines();story=[];i=0
def p(s,style='BodyText'):
 s=re.sub(r'\*\*(.*?)\*\*',r'\1',s);s=s.replace('`','');return Paragraph(html.escape(s),styles[style])
while i<len(lines):
 line=lines[i]
 if line.startswith('|'):
  data=[]
  while i<len(lines) and lines[i].startswith('|'):
   if not re.match(r'^\|\s*:?-',lines[i]):data.append([p(x.strip()) for x in lines[i].strip('|').split('|')])
   i+=1
  t=Table(data,colWidths=[495/len(data[0])]*len(data[0]),repeatRows=1,hAlign='LEFT');t.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,0),colors.HexColor('#E8EDF3')),('GRID',(0,0),(-1,-1),.25,colors.lightgrey),('VALIGN',(0,0),(-1,-1),'TOP'),('BOTTOMPADDING',(0,0),(-1,-1),5)]));story += [t,Spacer(1,8)];continue
 if line:story.append(p(line.lstrip('# '),'Heading1' if line.startswith('# ') else 'Heading2' if line.startswith('## ') else 'BodyText'))
 else:
  if not (i>0 and lines[i-1].startswith('#')):story.append(Spacer(1,5))
 i+=1
pdf=root/'docs/PROJE_RAPORU_FINAL_TR.pdf';SimpleDocTemplate(str(pdf),pagesize=(595.28,841.89),leftMargin=45,rightMargin=45,topMargin=40,bottomMargin=40).build(story)
reader=PdfReader(pdf);text='\n'.join(p.extract_text() for p in reader.pages);assert 'PneumoAI' in text and '0,893' in text and '0,768' in text
print('PDF generated:',len(reader.pages),'pages; Turkish text extraction passed')
