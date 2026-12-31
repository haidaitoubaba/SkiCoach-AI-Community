// Local bilingual retrieval. Ignore common question words, preserve phrases
// and reward specific terms that distinguish one help topic from another.
function buildManualSearch(rows) {
  const normal=value=>value.toLowerCase().normalize('NFKC').replace(/[^\p{L}\p{N}°]+/gu,' ').replace(/\s+/g,' ').trim()
  // Aligned paragraphs let a question in either language find the same
  // passage, even when the reader switches languages with Help open.
  const passages=rows.map(row=>[row.zh,row.en].flatMap(topic=>
    Object.entries(topic.find||{}).flatMap(([i,aliases])=>
      aliases.split(/\s+/).map(name=>[Number(i),normal(name)]))))
  const articles=rows.map(row=>[row.zh,row.en].map(t=>[
    normal(t.title),normal(t.keywords.replace(/\S*_\S*/g,'')),normal((t.tip||'')+' '+t.body.map(part=>part[1]).join(' ')),normal(t.section),
    t.keywords.split(/\s+/).filter(word=>word.includes('_')).map(normal)
  ]))
  const noise=new Set('我想 请问 为啥 怎么 哪个 什么 可以 能否 我的 如何 能不 为什么 怎么办 一下 怎么样 a an am are at need want would should one into through like really about something know get more there any much seen still also go used got enough did again please use using as by can could do does for from have how i in is it me my of on or that the this to was what when where which why will with you'.split(' '))
  const specific=articles.map(pair=>pair.map(([title,keys])=>' '+title+' '+keys+' '))
  const generic=new Set('video videos skier ski clip turn turns run runs use a b time one no different same my any it another person can analysis analyzing app open file view recorded files second other first last watch wrong read select today show day see right left camera'.split(' '))
  const han=word=>/[\u3400-\u9fff]/.test(word)
  function weight(word){
    const needle=han(word)?word:' '+word+' '
    const count=specific.filter(pair=>pair.some(s=>s.includes(needle))).length
    return (generic.has(word) ? .35 : 1)/Math.sqrt(Math.max(1,count))
  }
  // Correct a single mistyped or transposed letter in a distinctive
  // English keyword. Ambiguous corrections keep the original query.
  const vocabulary=new Set(articles.flat().flatMap(a=>a[1].split(' ')).filter(t=>/^[a-z]{5,}$/.test(t)))
  function typo(word){
    if(!/^[a-z]{5,}$/.test(word)||vocabulary.has(word))return null
    let hit=null
    for(const key of vocabulary){
      if(Math.abs(key.length-word.length)>1)continue
      let i=0
      while(i<Math.min(key.length,word.length)&&key[i]===word[i])i++
      const x=word.slice(i),y=key.slice(i)
      const near=x.length===y.length?
        x.slice(1)===y.slice(1)||x[0]===y[1]&&x[1]===y[0]&&x.slice(2)===y.slice(2):
        x.length>y.length?x.slice(1)===y:y.slice(1)===x
      if(near){
        if(hit)return null
        hit=key
      }
    }
    return hit
  }
  function relevance([title,keys,body,chapter],word){
    const contains=s=>han(word)?s.includes(word):(' '+s+' ').includes(' '+word+' ')
    if(keys.split(' ').includes(word))return 28
    if(contains(title))return 24
    if(contains(keys))return 24
    if(contains(chapter))return 5
    if(contains(body))return 4
    if(!han(word)&&word.length>=3){
      const prefix=' '+word
      if((' '+title).includes(prefix)||(' '+keys).includes(prefix))return 9
    }
    return 0
  }
  function terms(query){
    const words=new Map()
    for(const word of query.split(' ')){
      if(!word||noise.has(word))continue
      words.set(word,weight(word))
      if(!han(word)){
        const stem=word.replace(/(ing|ied|ed|ly|s)$/,'')
        if(stem!==word && stem.length>=4 && !words.has(stem))words.set(stem,.55*weight(stem))
        const fix=typo(word)
        if(fix&&!words.has(fix))words.set(fix,.62*weight(fix))
        continue
      }
      if(word.length<3)continue
      // Chinese questions rarely include word breaks. Prefer the longest
      // useful term at a given position. Ignore generic question fragments.
      for(let i=0;i<word.length-1;i++){
        for(let n=Math.min(6,word.length-i);n>=2;n--){
          const part=word.slice(i,i+n)
          if(noise.has(part)||!specific.some(pair=>pair.some(s=>s.includes(part))))continue
          if(!words.has(part))words.set(part,weight(part)*Math.min(.9,n*.18))
          i+=n-2
          break
        }
      }
      // Let an unusual quote from a help article surface too, without
      // swallowing the exact words of a shorter topic in the same query.
      if(words.size===1){
        for(let i=0;i<word.length-2;i++){
          const part=word.slice(i,i+3)
          if(!noise.has(part))words.set(part,.4)
        }
      }
    }
    return [...words]
  }
  // Context matters for multi-part questions. For example, a previous
  // exercise belongs to a saved practice; a new exercise belongs to Next run.
  // Keep cues separate from words shared across many help articles.
  function context(q){
    const topics=new Map()
    const when=(key,...patterns)=>{
      if(patterns.every(r=>r.test(q)))topics.set(key,56)
    }
    const prior=/最初|一开始|旧的|之前|上次|上个|上回|上周|上月|去年|上季|上赛季|上雪季|原来|先前|当时|昨天|前天|以前|前的|过去|早些|未完|一半|半截|忘|找回|接着|继续|\b(last|previous|prior|earlier|older|old|saved|past|yesterday|finish|forgot|resume|started|unfinished)\b/
    const drill=/练的|让我练|叫我练|练习|练啥|练什么|任务|建议|训练卡|提醒|作业|手位|手套|\b(practice|exercises?|assignments?|suggestions?|reminders?|hands?|goals?|drills?|advice|tips?|hand check|working on|tell me to do)\b/
    const timing=/时间|用时|时长|节奏|多久|长短|花了|\b(length|duration|timing|times?|faster|slower|divide|take|taking|takes|took|seconds|tempo|pace)\b/
    const sides=/左|右|两侧|哪边|哪侧|方向|两边|\b(left|right|sides?|directions?|ways?)\b/
    const angle=/斜|拿平|水平|没平|歪|旋转|几度|\b(angle|level|crooked|tilted|leaning|rotation|slanted)\b/
    const camera=/白线|竖杆|朋友|手机|相机|镜头|画面|地面|坡面|拍摄|视频|\b(camera|phone|horizon|snowline|tripod|filmed|held)\b/
    const saved=/记录里|保存过|录入|已经|保存后|存了|记了|记完|存完|存过|填完|填成|填错|\b(history|saved|saving|logged|previously|recorded|entered|log|stored)\b/
    const change=/重选|重新勾选|恢复到|错|改|修改|撤回|撤销|更正|调整|\b(incorrect|mistake|wrong|undo|change|correct|fix|replace|adjust|edit|update)\b/
    // Read a verb with its object. The same noun can name a filming
    // problem, a playback action, or a correction to a saved run.
    const turn=/弯|换向|\b(turns?|entry|exit|apex)\b/
    const file=/录像|视频|片子|手机|文件|\b(footage|clips?|videos?|movies?|files?|recordings?)\b/
    const archive=/档案|资料|记录|备份|存档|\b(log|backup|archive|entries|copy|format)\b/
    const people=/别人|几个人|个人|其他人|旁边|人群|\b(friend|crowd|people|skiers?|other person|kid)\b/
    const partial=/只想|只用|只取|只看|一小|中间.{0,3}截|多录|忘停|\b(part|middle|piece|section|skip|remove|trim|extra|cut)\b/
    const playback=/慢一|定住|再播|回到|重放|慢些|\b(pause|frame|replay|rewind|back to the start|slower)\b/
    const reference=/示范|样片|范例|对照片|\b(reference (video|run|clip)|sample|demo|model)\b/
    when('start',/不会用|刚装|入门|第一步|一上来|\b(new user|just installed|first time|first review|take it for a spin)\b/)
    when('setup',/费用|设备要求|\b(software|payable|requirement|installations?|platform|hardware)\b/)
    when('import',people,/跟别|选别|换回|一起|人多|选|跟|锁|\b(choose|select|point|picked|pick|wrong|instead)\b/)
    when('import',/手机|安卓|苹果|\b(iphone|android|drag|format|types?)\b/,/放到|放进|导进|导入|\b(clips?|videos?|movies?|drag|supported|supported files)\b/)
    when('film',/机位|录制|跟拍|全身|多远|哪里拍|\b(film|shot|tripod|follow|hold|distance|recording)\b/,/身体|怎么拍|手机|拍我|\b(phone|body|helmet|needs?|camera|far)\b/)
    when('import',/人|路人|外套|衣服|跟错|\b(people|friend|kid|person|skier|jacket|target)\b/,/跟着|跟错|不是|认错|换了|追着|\b(lost|instead|tracking|picked|someone|identify)\b/)
    when('excerpt',/前面|后面|开头|结尾|原片|原来视频|片头|片尾|截取|一段|\b(start|skip|begin|stop|first|last|cut|uncut)\b/,/部分|有用|几秒|分钟|十秒|秒钟|时间点|只保留|\b(seconds|minutes|middle|section|part)\b/)
    when('replay',/一格|重复|一帧|反复|放大|缩小|\b(zoom|loop|repeat|playing|enlarge)\b/,/帧|转弯|这个弯|一弯|自己|滑雪者|\b(turns?|picture|myself|skier|frame)\b/)
    when('missing',/不见了|少算|没算|没用|少了|漏了|不算|没.*计|不计|没被|未计|\b(ignored|didn t count|missing|uncounted|missed)\b/,/弯|片段|片尾|\b(last|first|one|turn|turns)\b/)
    when('film',/拍摄|拍到|拍进|\b(filming|shot|film|record)\b/,/取景|板子|雪板|\b(frame|skis|boots|body)\b/)
    when('excerpt',partial,/一小|开头|末尾|最后|一截|一段|中间|从.{0,5}秒|\b(beginning|first|last|starts?|middle|end|seconds?)\b/)
    when('excerpt',/\d\d? \d\d .{0,10}\d\d? \d\d/)
    when('replay',playback,/回|重|弯|慢一|一格|再看|\b(watch|run|see|turn|image|frame|back to)\b/)
    when('missing',/挡住|被.{0,6}遮|中间消失|\b(holes?|disappears?|obscured|occlusion)\b/)
    when('edit',turn,/不想|剔除|不算进|重选|画一|补上|\b(draw|manually|marked|uncheck|unchecked|exclude|deselect)\b/)
    when('tilt',/参照|标杆|竖线|\b(signpost|pole|upright|reference line)\b/,/清掉|错|重来|歪|不对|\b(leaning|redo|crooked|tilted)\b/)
    when('measures',/雪板|角度|线条|\b(skis|ski edge|bones)\b/,/显示|意思|角度|代表|看什么|\b(angles?|actual|colored)\b/)
    when('compare',reference,/挑|选人|几个人|对上|\b(point|added|align|choose|pick)\b/)
    when('compare',file,/对不齐|并排|左右放|摆一起|\b(side by side|align|synchronize)\b/)
    when('practice',/学一个|练点|练习提示|给个建议|\b(reminder|do next|try next|focus on)\b/)
    when('hands',/手|袖|\b(gloves?|hands?)\b/,/衣服|缝隙|空隙|袖口|\b(opening|space|glimpse|jacket)\b/)
    when('timing',/时长|时间|方向|分组|\b(time|timing|duration|lean)\b/,/除以|分组|平均|方向分|\b(divided|divide|groups|grouping)\b/)
    when('tilt',camera,angle)
    when('tilt',/白线|竖直物|三度|3°|\b(upright|plumb|horizon)\b/)
    when('setup',/会员|收费|付费|价钱|网络|没信号|网速|\b(costs?|fees?|payment|per clip|offline|wifi|windows|intel)\b/)
    when('film',/拍|录制|\b(filming|film|record)\b/,/同伴|朋友|正面|背后|前面|雪板|头盔|雪靴|横着|竖着|几个弯|\b(distance|entire|framing|boots|body|tall|how far)\b/)
    when('start',/体验|上手|演示一下|\b(try it|show me around|walk me through|give it a spin)\b/)
    when('excerpt',/片子|很长|太长|视频|录像|快进|\b(run|footage|video|movie|recording|lift|minutes)\b/,/只想看|只想分析|长了|只看|从.{0,5}秒|开始滑|跳过|截掉|\b(whole movie|whole clip|whole run|skip|part|ignore|trim|waiting|end only)\b/)
    when('replay',/逐格|慢一点|定格|从头再|\b(pause|slow motion|half speed|one instant|single frame)\b/)
    when('missing',/有效(?!果)|数目|数量|\b(only|fewer|count|left out|not timed)\b/,/只有|弯|次|\b(legs|turns?|obscured|run|hidden|detected)\b/)
    when('edit',/标错|勾选|勾上|转弯|弯的|\b(turn|timing|start|end|entry|exit|boundary)\b/,/取消|改|移|选错|\b(move|select|fix|adjust|correct|edit|accident|keep out|out of the log)\b/)
    when('measures',/骨架|关节|数字|颜色|\b(skeleton|measure|actual)\b/,/读数|意思|代表|\b(speed|weight|pressure|angle)\b/)
    when('measures',/线|关节|小腿|\b(lines|joints|angles|shin|bones)\b/,/画面|显示|身体|身上|意思|\b(body|drawn|show|represent|overlay|mean)\b/)
    when('compare',/高手|教练|示范|样片|并排|同时看|同步|参照|\b(instructor|reference|overlay|slot|coach|side by side)\b/,/差|弯|视频|录像|左右|滑行|对上|选错|\b(skiing|footage|two|clip|run|other|next|screen|phases)\b/)
    when('compare',/\b(play|match|align|synchroni[sz]e)\b/,/\b(two clips|other skier|other clip|reference|demo)\b/)
    when('practice',/滑完|下完|下一趟|刚滑|接下来|\b(next run|after this run|next time)\b/,/练|干|做|建议|\b(do|work|try|focus|practice)\b/)
    when('practice',drill,/卡片|存图|图片|图像|保存到|下载|存成|\b(picture|mobile|image|download|screenshot|phone)\b/)
    when('hands',/双手|手套|手臂|左手|右手|手腕|衣服和手|手是不是|\b(gloves?|wrists?|hands?|elbows?)\b/,/缩|分开|贴|遮|看不到|挡|\b(apart|close|hidden|behind|tucked|see|blocked)\b/)
    when('hands',/手套|双手|两只手|\b(hands?|gloves?|mittens?)\b/,/空隙|身后|袖子|\b(jacket|opening|see|space|body)\b/)
    when('timing',sides,timing)
    when('timing',sides,/快慢|差了|时间差|\b(slower|faster|difference)\b/)
    when('edit',turn,change,/开始|结束|起点|终点|换向|\b(start|end|split)\b/)
    when('timing',/百分数|百分号|两条柱|\b(bars|denominator|percent|percentage|divide)\b/,/差|时间|颜色|长短|\b(gap|number|sides?|two|faster|slower)\b/)
    when('retest',/两条|两次|两段|两个|练完|第一趟|\b(both|two|another|pair|compare)\b/,/上午|下午|早上|同日|一天|同个|今天|都.{0,4}拍的|存了|\b(today|same day|one day|one date|morning|afternoon|after lunch)\b/)
    when('progress',/雪场|练得|滑得|开季|雪季|趋势|\b(weekly|season|outings|winter|decision)\b/,/对比|不同|一样|变好|进步|好了|趋势|变化|\b(better|progress|trend|improved)\b/)
    when('save',/保留|只回放|只看回放|留在|电脑里|\b(diary|reuse|remember|next month|replay only)\b/,/存|记|结果|记录|\b(session|setup|footage|log|date)\b/)
    when('timing',/差|相差|差距|\b(gap|difference)\b/,/秒|百分比|百分数|\b(seconds?|percent|percentage)\b/)
    when('save',/条件|雪|坡|日期|回头|以后|下次|\b(slope|conditions|terrain|later|date|snow)\b/,/存|记不清|不记得|下次打开|\b(save|unsure|keep|remember|forget)\b/)
    if(!/同一天|今天|同日|练习前后|\b(today|this morning|same day|before and after)\b/.test(q))when('resume-practice',prior,drill)
    when('resume',/分析|报告|还没存|忘记保存|\b(analysis|report|reports)\b/,/关|退出|没保存|来不及|没存|忘了存|\b(unsaved|without|quit|never|closed|before|rerunning)\b/)
    // An unsaved report has no saved recommendation to look up.
    if(/没(有)?(来得及)?(保存|存下|存到|点保存|记入)|忘(了|记)保存|未保存|\b(unsaved|forgot to save|without saving|never saved)\b/.test(q)){
      topics.delete('resume-practice')
      topics.set('resume',80)
    }
    when('resume',/没点保存|还没记|忘了保存|\b(not logged|never logged|outside my log|unlogged|closed the window)\b/)
    when('correct',saved,change)
    when('correct',change,/勾错|条件|填成|日期|\b(log|date|snow|pitch|history)\b/)
    when('portable',/视频|数据|数值|资料|录像|\b(footage|recordings?|clips?|personal|information)\b/,/分享|交给|发给|发送|传给|\b(sent|share|anyone|someone|backup|upload|receive)\b/)
    when('portable',/换|带走|移到|搬|转移|拷|\b(move|moving|take|copy|transfer)\b/,/电脑|笔记本|硬盘|设备|\b(computer|drive|laptop|mac)\b/)
    when('restore',/录像|回放|报告|文件|备份|\b(backup|replay|archive)\b/,/丢|挪|缺失|删除|移走|不见|覆盖|\b(deleted|lost|moved|overwritten|missing|relocated)\b/)
    when('restore',/解压|还原|备份恢复|恢复备份|恢复回放|补回|\b(zip|unzip|restoring|restore|recover)\b/)
    when('portable',/备份|导出|转移|\b(backup|export|transfer)\b/,/记录|雪季|文件|\b(log|season|computer)\b/)
    when('progress',/条件|坡度|天气|雪况|拍摄方向|\b(conditions|snow|view|weather|pitch)\b/,/不同|不一样|一样吗|可比|\b(different|match|compare|same)\b/)
    when('duplicate',/录像|视频|记录|片子|两次|\b(clip|run|video|recording|exported)\b/,/相同|重复|不让|两遍|重复使用|\b(similar|twice|duplicate|identical|reencoded)\b/)
    when('missing',/没看清|\b(skip|exclude|omit)\b/,/片段|弯|\b(turn|it|one)\b/)
    when('duplicate',/重播|冲突|记过|存过了|重复使用|重命名|\b(already recorded|look alike|identical|renamed|duplicate|conflict)\b/)
    when('repair',/进度|按钮|视频|分析|程序|\b(movie|analysis|app|video|playback|progress)\b/,/不走|没动|一直|没往下|好久|卡在|转圈|\b(percent|frozen|won t play|t read|stuck|stays at|doesn t move)\b/)
    when('repair',/进度条|没反应|黑屏|\b(frozen|freeze|unresponsive|stuck|crashing|crashed)\b/)
    when('repair',/应用|软件|程序|\b(launch|app|program|application)\b/,/不了|没反应|报错|打不开|\b(failed|failure|won t|can t|cannot|nothing)\b/)
    when('edit',/标错|起点不对|弯尾不对|\b(exit times?|entry times?|adjust timing)\b/)
    when('save',/只想保存|想存下|存起来|\b(log for later|keep a replay)\b/)
    when('timing',/\bgap\b/,/\b(accurate|calculated|timed|range)\b/)
    when('portable',/\b(share|give|send|download)\b/,/\b(receive|whole|log|person|coach|anyone)\b/)
    when('duplicate',/记录|片子|导入|\b(file|import|record)\b/,/已经放|放过|不让|拒绝|\b(won t import|refused|rejected)\b/)
    when('progress',/有效果|变化趋势|改善了|\b(paid off|getting better|improving)\b/)
    when('progress',/两天|跨日|趋势图|折线|\b(graph|trend|chart|change)\b/,/线|重叠|方向|\b(lines|bars|mean|inconclusive|uncertain)\b/)
    when('retest',/上午|早上|同个日|同一天|\b(before|practice)\b/,/选|配|对比|能比|\b(retake|pair|same day|choose|link)\b/)
    when('resume-practice',prior,/让我做|训练提示|叮嘱|那条建议|\b(assigned|previous exercise|next drill)\b/)
    when('resume',/报告|退出|刚才|算好|没记|\b(reports?|analysis|results?|review)\b/,/没记|没存|没保存|忘存|\b(closed|forget|forgot|no entry|not saved)\b/)
    when('correct',/上次|记录|录入|存过|\b(prior|previous|saving|recorded)\b/,/更正|勾选|重选|改回|\b(revert|version|undo|changed|changes|fix)\b/)
    when('portable',archive,/带回|换一|复印|朋友|别人|发给|数字|\b(carry|with the footage|another mac|numbers|share)\b/)
    when('restore',/回放|备份|恢复|还原|\b(replay|backup|backed up|restore)\b/,/移到|保留|别处|找回|两次|\b(moved|lost|keep both|new app|put back|twice)\b/)
    when('duplicate',/原片|存过|两份|\b(copies|same file|two copies)\b/,/两趟|又|一遍|\b(count|same|twice)\b/)
    when('repair',/全黑|停止了|停下|停掉|\b(stop and|nothing moves|won t open)\b/)
    if(topics.has('edit')&&/手动|标注|画上|\b(draw|uncheck|manually|marked)\b/.test(q))topics.delete('missing')
    if(topics.has('progress')&&/重叠|两天|\b(graph|chart)\b/.test(q))topics.delete('measures')
    if(topics.has('resume')&&/没记|没存|\b(unsaved|not logged)\b/.test(q))topics.set('resume',98)
    if(topics.has('tilt')&&angle.test(q))topics.delete('film')
    if(topics.has('compare')&&reference.test(q))topics.delete('import')
    if(topics.has('resume-practice')&&!topics.has('resume'))topics.set('resume-practice',88)
    if(topics.has('correct')&&saved.test(q)&&change.test(q))topics.set('correct',86)
    if(topics.has('restore')&&/恢复|还原|备份|\b(backed up|restor\w+|recover\w*|overwrite)\b/.test(q))topics.set('restore',104)
    if(topics.has('repair')&&/停在|进度条|\b(stuck|stays at|won t play)\b/.test(q))topics.set('repair',98)
    // An obscured glove affects the hands check, not the timing count.
    if(topics.has('hands')&&/手套|手腕|\b(gloves?|wrists?|mittens?)\b/.test(q))topics.delete('missing')
    if(topics.has('missing'))topics.delete('excerpt')
    return topics
  }
  function passage(aliases,query){
    let answer=null,bonus=0
    const padded=' '+query+' '
    for(const [index,keyword] of aliases){
      const chinese=han(keyword)
      const exact=chinese?query.includes(keyword):padded.includes(' '+keyword+' ')
      let points=0
      if(exact)points=chinese?Math.min(40,keyword.length*9):keyword.includes(' ')?39:22
      else if(keyword.includes(' ') && keyword.split(' ').every(w=>padded.includes(' '+w+' ')))points=18
      if(points>bonus){bonus=points;answer=index}
    }
    return {answer,bonus}
  }
  return input=>{
    const query=normal(input.slice(0,120)).replace(/^(我想知道|请问|我想|为什么|为啥|想问)/,'').replace(/(我该怎么办|怎么办|怎么回事|咋办|可以吗|怎么弄)$/,'').trim()
    const spaced=query.replace(/([\u3400-\u9fff])([a-z0-9])/g,'$1 $2').replace(/([a-z0-9])([\u3400-\u9fff])/g,'$1 $2')
    const tokens=terms(spaced),hints=context(spaced)
    const score=article=>{
      if(query===article[0])return 10000
      const phrase=article[4].some(value=>(' '+query+' ').includes(' '+value+' '))
      return tokens.reduce((sum,[word,factor])=>sum+factor*relevance(article,word),0)
        +(query.includes(' ')?relevance(article,query)*1.1:0)+(phrase?46:0)
    }
    const hits=rows.map((row,i)=>{
      const {answer,bonus}=passage(passages[i],spaced)
      return {row,answer,score:query?Math.max(...articles[i].map(score))+(hints.get(row.key)||0)+bonus:1}
    }).filter(hit=>hit.score>0).sort((a,b)=>b.score-a.score)
    if(!query||!hits.length)return hits
    // A generic term in an unrelated paragraph should not turn the
    // results into a second copy of the whole table of contents.
    const threshold=Math.min(6,hits[0].score*.16)
    for(const hit of hits)hit.weak=hit.score<threshold
    return hits
  }
}
