#!/usr/bin/env python3
"""Build the paper PDF from paper/paper.md and actual verification evidence.

Requires ReportLab and DejaVu fonts. Optional --font-dir selects another
installation of the same font family. The certificate itself needs neither.
"""
from pathlib import Path
import argparse
import html
import json
import re
from reportlab.lib import colors
from reportlab.lib.enums import TA_LEFT, TA_CENTER, TA_JUSTIFY
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import (BaseDocTemplate, Frame, PageTemplate, Paragraph,
    Spacer, PageBreak, Table, TableStyle, Preformatted, HRFlowable, KeepTogether)
from reportlab.platypus.tableofcontents import TableOfContents

ROOT = Path(__file__).resolve().parents[1]
WIDTH, HEIGHT = A4
MARGIN = 49
CONTENT = WIDTH - 2*MARGIN
INK = colors.HexColor('#182838')
ACCENT = colors.HexColor('#225c84')
PALE = colors.HexColor('#edf3f7')
GRAY = colors.HexColor('#526272')


def fonts(directory):
    for family, files in {
        'Serif': ['DejaVuSerif.ttf','DejaVuSerif-Bold.ttf','DejaVuSerif-Italic.ttf','DejaVuSerif-BoldItalic.ttf'],
        'Sans': ['DejaVuSans.ttf','DejaVuSans-Bold.ttf','DejaVuSans-Oblique.ttf','DejaVuSans-BoldOblique.ttf'],
        'Mono': ['DejaVuSansMono.ttf','DejaVuSansMono-Bold.ttf','DejaVuSansMono-Oblique.ttf','DejaVuSansMono-BoldOblique.ttf'],
    }.items():
        names = [family, family+'-B', family+'-I', family+'-BI']
        for name, file in zip(names,files):
            pdfmetrics.registerFont(TTFont(name,str(directory/file)))
        pdfmetrics.registerFontFamily(family,normal=names[0],bold=names[1],italic=names[2],boldItalic=names[3])


def style_set():
    body = ParagraphStyle('Body',fontName='Serif',fontSize=10.3,leading=15.0,
                          textColor=INK,spaceAfter=8,alignment=TA_JUSTIFY,
                          splitLongWords=True,allowWidows=0,allowOrphans=0)
    return {
        'body':body,
        'title':ParagraphStyle('Title',fontName='Sans-B',fontSize=26,leading=32,textColor=INK,spaceAfter=21),
        'author':ParagraphStyle('Author',fontName='Sans',fontSize=12,leading=18,textColor=INK,spaceAfter=15),
        'h1':ParagraphStyle('H1',fontName='Sans-B',fontSize=15,leading=20,textColor=ACCENT,spaceBefore=20,spaceAfter=10,keepWithNext=True),
        'h2':ParagraphStyle('H2',fontName='Sans-B',fontSize=11,leading=15,textColor=INK,spaceBefore=12,spaceAfter=7,keepWithNext=True),
        'equation':ParagraphStyle('Equation',parent=body,fontName='Serif',fontSize=10.5,leading=18,alignment=TA_CENTER,spaceBefore=7,spaceAfter=12,backColor=PALE,borderPadding=9),
        'cell':ParagraphStyle('Cell',fontName='Sans',fontSize=8.0,leading=11.3,textColor=INK,spaceAfter=0,splitLongWords=True),
        'head':ParagraphStyle('Head',fontName='Sans-B',fontSize=8.0,leading=11.3,textColor=colors.white),
        'code':ParagraphStyle('Code',fontName='Mono',fontSize=8.0,leading=11,backColor=PALE,borderPadding=9,spaceBefore=6,spaceAfter=12),
        'toc':ParagraphStyle('ContentsEntry',fontName='Sans',fontSize=10.2,leading=15,spaceBefore=5,textColor=INK),
        'small':ParagraphStyle('Small',fontName='Sans',fontSize=8.5,leading=12,textColor=GRAY,spaceAfter=8),
    }


def inline(text):
    text=html.escape(text)
    text=re.sub(r'`([^`]+)`',r'<font name="Mono" size="8.6">\1</font>',text)
    text=re.sub(r'\*\*([^*]+)\*\*',r'<b>\1</b>',text)
    text=re.sub(r'(?<!\*)\*([^*]+)\*(?!\*)',r'<i>\1</i>',text)
    text=re.sub(r'(https://[^\s<]+)',r'<link href="\1" color="#225c84">\1</link>',text)
    return text


def footer(c,doc):
    c.saveState()
    c.setStrokeColor(colors.HexColor('#c4d2dc'))
    if doc.page>1:
        c.setLineWidth(0.5)
        c.line(MARGIN,HEIGHT-33,WIDTH-MARGIN,HEIGHT-33)
        c.setFont('Sans',8)
        c.setFillColor(GRAY)
        c.drawString(MARGIN,HEIGHT-25,'QUARTER-EXPONENT SEPARATION CERTIFICATE')
        c.drawRightString(WIDTH-MARGIN,HEIGHT-25,'Castorena | Thinking Sand Labs')
    c.line(MARGIN,35,WIDTH-MARGIN,35)
    c.setFont('Sans',8)
    c.setFillColor(GRAY)
    c.drawString(MARGIN,23,'Technical research report | v0.1.0 | November 28, 2026')
    c.drawRightString(WIDTH-MARGIN,23,str(doc.page))
    c.restoreState()


class PaperDoc(BaseDocTemplate):
    def afterFlowable(self,flowable):
        if isinstance(flowable,Paragraph) and flowable.style.name=='H1':
            label=flowable.getPlainText()
            key='sec-'+re.sub('[^a-zA-Z0-9]+','-',label)
            self.canv.bookmarkPage(key)
            self.canv.addOutlineEntry(label,key,level=0,closed=False)
            if label not in ['Abstract','Contents']:
                self.notify('TOCEntry',(0,label,self.page,key))


def table(rows,styles):
    n=len(rows[0])
    if n==7:
        widths=[CONTENT*x for x in [.13,.12,.12,.15,.15,.12,.21]]
        # Normalize the explicit proportions to avoid rounding/layout drift.
        widths=[x*CONTENT/sum(widths) for x in widths]
    elif n==4:
        widths=[CONTENT*x for x in [.10,.15,.375,.375]]
    elif n==3:
        widths=[CONTENT*x for x in [.32,.36,.32]]
    else:
        widths=[CONTENT*x for x in [.43,.57]]
    items=[]
    for i,row in enumerate(rows):
        items.append([Paragraph(inline(cell),styles['head' if i==0 else 'cell']) for cell in row])
    t=Table(items,colWidths=widths,repeatRows=1,hAlign='LEFT',spaceBefore=7,spaceAfter=13)
    t.setStyle(TableStyle([
        ('BACKGROUND',(0,0),(-1,0),ACCENT),
        ('ROWBACKGROUNDS',(0,1),(-1,-1),[colors.white,PALE]),
        ('VALIGN',(0,0),(-1,-1),'TOP'),
        ('LEFTPADDING',(0,0),(-1,-1),7),('RIGHTPADDING',(0,0),(-1,-1),7),
        ('TOPPADDING',(0,0),(-1,-1),7),('BOTTOMPADDING',(0,0),(-1,-1),7),
        ('LINEBELOW',(0,-1),(-1,-1),0.5,colors.HexColor('#b5c7d4')),
    ]))
    return t


def supplements(source):
    details=json.loads((ROOT/'results/analytic-details.json').read_text())
    rows=['| Class r | Merged count | Lowest endpoint units | Highest endpoint units |',
          '| --- | --- | --- | --- |']
    rows += [f"| {r['r']} | {r['count']} | {int(r['lower']):,} | {int(r['upper']):,} |" for r in details['classes']]
    rows += ['',f"The common far-gap separation is {int(details['farSeparationUnits']):,} units of 10⁻²⁰. Its strict positivity and its excess over the required 10¹⁴ units are checked by the reference and by the native analytic calculation."]
    source=source.replace('<!-- CLASS_TABLE -->','\n'.join(rows))
    record=json.loads((ROOT/'results/verification.json').read_text())
    lines=[f"Recorded Denver time: {record['time_denver']}. Overall status: **{record['status']}**.",'',
           '| Tool | Version |','| --- | --- |']
    lines += [f'| {k} | {v} |' for k,v in record['versions'].items()]
    lines += ['', '| Command group | Exit code | Observed seconds |','| --- | --- | --- |']
    lines += [f"| {x['label']} | {x['exit_code']} | {x['elapsed_seconds']:.3f} |" for x in record['checks']]
    return source.replace('<!-- RUN_TABLE -->','\n'.join(lines))


def build(args):
    fonts(args.font_dir)
    styles=style_set()
    source=supplements((ROOT/'paper/paper.md').read_text())
    lines=source.splitlines()
    story=[]
    index=0
    while index<len(lines):
        line=lines[index].strip()
        if not line:
            index+=1;continue
        if line=='<!-- TOC -->':
            story += [PageBreak(),Paragraph('Contents',styles['h1'])]
            toc=TableOfContents();toc.levelStyles=[styles['toc']]
            story += [toc,PageBreak()]
            index+=1;continue
        if line.startswith(':::math'):
            index+=1;parts=[]
            while lines[index].strip()!=':::':
                parts.append(lines[index]);index+=1
            story.append(Paragraph(' '.join(parts),styles['equation']))
            index+=1;continue
        if line.startswith('```'):
            index+=1;parts=[]
            while not lines[index].startswith('```'):
                parts.append(lines[index]);index+=1
            story.append(Preformatted('\n'.join(parts),styles['code']))
            index+=1;continue
        if line.startswith('|'):
            rows=[]
            while index<len(lines) and lines[index].strip().startswith('|'):
                cells=[x.strip() for x in lines[index].strip().strip('|').split('|')]
                if not all(re.fullmatch(r'[:\- ]+',cell) for cell in cells):rows.append(cells)
                index+=1
            t = table(rows,styles)
            story.append(KeepTogether([t]) if len(rows)<=9 else t);continue
        if line.startswith('# '):
            story += [Spacer(1,25),Paragraph(inline(line[2:]),styles['title'])]
            index+=1;continue
        if line.startswith('## '):
            title=line[3:]
            if title.startswith(('Appendix A.', 'Appendix B.', 'Appendix D.', 'Appendix E.', '15. ')):
                story.append(PageBreak())
            story.append(Paragraph(inline(title),styles['h1']))
            index+=1;continue
        if line.startswith('### '):
            story.append(Paragraph(inline(line[4:]),styles['h2']))
            index+=1;continue
        parts=[line];index+=1
        while index<len(lines) and lines[index].strip() and not lines[index].startswith(('#','|','```',':::','<!--')):
            parts.append(lines[index].strip());index+=1
        text=' '.join(parts)
        if text.startswith('Jared Castorena Thinking Sand Labs'):
            story.append(Paragraph('Jared Castorena<br/><b>Thinking Sand Labs</b><br/><font size="9">Technical research report · Version 0.1.0 · November 28, 2026</font>',styles['author']))
            story.append(HRFlowable(width='100%',thickness=1.5,color=ACCENT,spaceAfter=11))
        else:
            story.append(Paragraph(inline(text),styles['body']))
    args.output.parent.mkdir(parents=True,exist_ok=True)
    doc=PaperDoc(str(args.output),pagesize=A4,leftMargin=MARGIN,rightMargin=MARGIN,
                 topMargin=48,bottomMargin=49,title='A Quarter-Exponent Separation Certificate for a Signed Prime Residual',
                 author='Jared Castorena - Thinking Sand Labs',
                 subject='Reproducible Bend2 certificate, mathematical reduction, results, and attribution')
    frame=Frame(MARGIN,49,CONTENT,HEIGHT-97,leftPadding=0,rightPadding=0,topPadding=0,bottomPadding=0)
    doc.addPageTemplates(PageTemplate(id='paper',frames=[frame],onPage=footer))
    doc.multiBuild(story)
    print(args.output)


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--font-dir',type=Path,default=Path('/usr/share/fonts/truetype/dejavu'))
    parser.add_argument('--output',type=Path,default=ROOT/'paper/Cloitre-Quarter-Exponent-Certificate.pdf')
    build(parser.parse_args())
