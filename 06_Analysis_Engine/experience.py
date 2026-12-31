"""Build the offline launcher, report help and standalone bilingual manual."""
import argparse
import html
import json
from pathlib import Path
import re

ENGINE=Path(__file__).resolve().parent
DOCS=ENGINE.parent/'docs'


def read_topics(path):
    """Read the small Markdown subset used by the two manuals. No raw HTML."""
    topics: dict[str,dict]={}
    section=''
    title=''
    current: dict | None=None
    for line in path.read_text(encoding='utf-8').splitlines():
        line=line.strip()
        if not line or line.startswith('# '):
            continue
        if line.startswith('## '):
            section=line[3:]
            current=None
        elif line.startswith('### '):
            title=line[4:]
            current=None
        elif line.startswith('<!--'):
            tag=re.fullmatch(r'<!-- ([a-z-]+) [|] (.+) -->',line)
            if not tag or not section or not title or tag[1] in topics:
                raise ValueError(f'Invalid topic in {path.name}: {line}')
            current=dict(section=section,title=title,keywords=tag[2],body=[])
            topics[tag[1]]=current
            title=''
        else:
            if current is None:
                raise ValueError(f'Missing topic ID before {line}')
            # Short everyday phrases can point directly to the paragraph
            # that answers a question, without duplicating the answer in JS.
            if ' <!-- find |' in line:
                ref=re.fullmatch(r'(.+) <!-- find [|] ([^<>]+) -->',line)
                if not ref or line.startswith('> ') or not ref[2].strip():
                    raise ValueError(f'Invalid paragraph search terms in {path.name}')
                line=ref[1]
                current.setdefault('find',{})[str(len(current['body']))]=ref[2]
            if line.startswith('> '):
                if current['body'] or 'tip' in current:
                    raise ValueError(f'Unexpected summary in {path.name}: {line}')
                current['tip']=line[2:]
            elif line.startswith('- '):
                current['body'].append(['li',line[2:]])
            elif re.match(r'^\d+\. ',line):
                current['body'].append(['step',line.split('. ',1)[1]])
            else:
                current['body'].append(['p',line])
    if not topics or any(not x['body'] for x in topics.values()) or title:
        raise ValueError(f'Incomplete manual {path}')
    return topics


def chapters():
    zh=read_topics(DOCS/'user-manual-zh.md')
    en=read_topics(DOCS/'user-manual.md')
    if list(zh)!=list(en):
        raise ValueError('User manual chapters differ between Chinese and English')
    for key,topic in zh.items():
        if (list(topic.get('find',{}))!=list(en[key].get('find',{})) or
                [row[0] for row in topic['body']]!=[row[0] for row in en[key]['body']]):
            raise ValueError(f'Chinese and English help paragraphs differ in {key}')
    return [{'key':key,'zh':zh[key],'en':en[key]} for key in zh]


def load(name):
    return (ENGINE/(name+'.tpl')).read_text(encoding='utf-8')


def text_pair(zh,en):
    return f'<span data-sc-zh>{html.escape(zh)}</span><span data-sc-en>{html.escape(en)}</span>'


def help_html(topic,standalone=False):
    items=chapters()
    if topic not in {row['key'] for row in items}:
        raise ValueError('Unknown help topic')
    data=json.dumps(items,ensure_ascii=False,separators=(',',':')).replace('<',r'\u003c')
    tag='main' if standalone else 'dialog'
    return (load('guide').replace('@@tag@@',tag).replace('@@start@@',topic)
            .replace('<!--brand-->',load('brand')).replace('@@data@@',data)
            .replace('<!--guide-search-->',load('guide_search'))
            .replace('<!--guide-routes-->',load('guide_routes')))


def manual(language='zh-CN'):
    if language not in ('zh-CN','en'):
        raise ValueError('Unsupported language')
    return ('<!doctype html><html lang="'+language+'"><head><meta charset="utf-8">'
            '<meta name="viewport" content="width=device-width,initial-scale=1">'
            '<title>SkiCoach · User Manual</title>'+load('design')+'</head>'
            '<body style="margin:0;background:var(--paper)">'+help_html('start',True)+'</body></html>')


def assemble(source,topic):
    action=('<button type="button" data-guide="'+topic+'"><svg class="sc-icon" viewBox="0 0 24 24" '
            'aria-hidden="true"><circle cx="12" cy="12" r="9.6"/><path d="M9.3 9a2.8 2.8 0 1 1 4.5 2.25C12.3 12.3 12 12.7 12 14m0 2.8v.1"/></svg>'
            +text_pair('帮助','Help')+'</button>')
    ui=(source.replace('<!--design-->',load('design')).replace('<!--brand-->',load('brand'))
        .replace('<!--paused-frame-->',load('paused_frame'))
        .replace('<!--help-action-->',action).replace('<!--guide-->',help_html(topic)))
    ids={row['key'] for row in chapters()}
    for key in re.findall(r'data-guide="([a-z-]+)"',ui):
        if key not in ids:
            raise ValueError(f'Unknown help topic {key}')
    return ui


def unavailable(sample=False):
    """Explain how to recover without exposing filesystem details."""
    title='暂时无法打开示例' if sample else '无法打开这份报告'
    reason=('请回到首页重试。也可以直接选择自己的视频。' if sample else
            '报告可能已移动、改动或不在本次会话内。请回到「我的雪季」重新打开，或从原片重新分析。')
    english=('The example is unavailable. Try again or choose your own video.' if sample else
             'Report moved, changed or expired. Open it again in My season or analyze the original video.')
    return ('<!doctype html><html lang="zh-CN"><meta charset="utf-8">'
            '<meta name="viewport" content="width=device-width,initial-scale=1"><title>SkiCoach</title>'
            +load('design')+'<main style="max-width:34rem;margin:10vh auto;padding:20px">'
            +load('brand')+'<h1>'+title+'</h1><p>'+reason+'</p><p lang="en">'+english+'</p>'
            '<a href="./">回到首页 · Home</a>　<a href="manual.html">用户手册 · Manual</a></main></html>')


def launcher():
    source=load('launch').replace('<!--mountains-->',load('mountains'))
    source=source.replace('<!--season-history-->',load('season_history'))
    scripts=('season_rules','practice_copy','season_backup','history_plot','library')
    source=source.replace('<!--library-->','\n'.join(load(lib) for lib in scripts))
    editor=load('boundary_editor').replace('<!--excerpt-code-->',load('excerpt'))
    return assemble(source.replace('<!--editor-->',editor),'start')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('output',type=Path)
    parser.add_argument('--language',choices=['zh-CN','en'],default='zh-CN')
    args=parser.parse_args()
    with args.output.open('x',encoding='utf-8') as file:
        file.write(manual(args.language))
