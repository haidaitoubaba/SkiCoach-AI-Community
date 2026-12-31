"""Cross-language manual integrity and offline rendering contracts."""
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import unittest

ENGINE=Path(__file__).resolve().parents[1]/'06_Analysis_Engine'
sys.path.insert(0,str(ENGINE))
import experience


class ManualTests(unittest.TestCase):
    def test_search_content_and_context_links_exist_in_both_languages(self):
        topics=experience.chapters()
        slugs=[row['key'] for row in topics]
        for source in ['launch','quick','season','cycles']:
            for key in re.findall('data-guide="([a-z-]+)"',experience.load(source)):
                self.assertIn(key,slugs)
        for row in topics:
            self.assertRegex(row['zh']['title'],'[一-龥]')
            self.assertNotRegex(row['en']['title'],'[一-龥]')
            for language in ['zh','en']:
                self.assertTrue(row[language]['tip'])
                self.assertTrue(row[language]['body'])
                self.assertTrue(row[language]['keywords'])
                for _,value in row[language]['body']:
                    self.assertNotIn('<!--',value)
        with self.assertRaises(ValueError):
            experience.assemble('<button data-guide="unknown"></button>','start')

    @unittest.skipUnless(shutil.which('node'),'Node runs the offline manual search')
    def test_search_by_problem_without_knowing_a_feature_name(self):
        questions = {
            '这个弯为什么没有计入': 'missing', '没有声音': 'repair',
            '镜头歪了': 'tilt', '跟到别人了': 'import',
            '练习前后怎么选': 'retest', '保存在哪': 'save',
            'not counted': 'missing', 'where are my runs': 'save',
            'the drill is too hard': 'practice', 'where should I stand': 'film',
            'backup': 'portable', 'side by side': 'compare',
            'two runs this morning': 'retest', 'no audio': 'repair',
            '框到路人': 'import', '没放平': 'tilt', '忘记点保存就退出': 'resume',
            '填错日期': 'correct', 'lost analysis': 'resume',
            '左边的用时算得更长': 'timing', '去年的练习卡': 'resume-practice',
            '解压后原来备份还能恢复吗': 'restore', '上次练习做完没有保存': 'resume',
            'choose a backup ZIP': 'restore', 'saved the wrong conditions': 'correct',
            'the last drill I was working on': 'resume-practice',
            'next exericse': 'practice', 'wrong date': 'correct',
        }
        code=experience.load('guide_search')+"""
const assert = require('node:assert/strict')
const pages=%s
const search = buildManualSearch(pages)
for(const row of pages)for(const lang of ['zh','en']){
  assert.equal(search(row[lang].title)[0].row.key,row.key)
}
for(const [question,topic] of Object.entries(%s)){
  assert.equal(search(question)[0]?.row.key, topic, question)
}
// A correct article with the wrong paragraph is still a poor answer.
for(const [term,topic,zh,en] of [
 ['我能知道哪只脚用劲多吗','measures','足底压力','foot pressure'],
 ['stop analysis','repair','停止分析','Stop analysis'],
 ['举例子','timing','3.30','3.30'],
 ['pick demo skier','compare','选这个人','Use this skier'],
 ['只存回放','save','只存回放','replay only']
]){
 const {row,answer}=search(term)[0]
 assert.equal(row.key,topic)
 assert.ok(Number.isInteger(answer))
 assert.ok(row.zh.body[answer][1].includes(zh), term)
 assert.ok(row.en.body[answer][1].toLowerCase().includes(en.toLowerCase()),term)
}
assert.equal(search('zzzzzzunknown').length,0)
assert.deepEqual(search(' ＭＯＶ ？ '), search('mov'))
""" % (json.dumps(experience.chapters()),json.dumps(questions))
        subprocess.run(['node'],input=code,text=True,check=True)

    def test_downloadable_manual_has_its_own_data_and_no_report_payload(self):
        for lang in ('zh-CN','en'):
            manual=experience.manual(lang)
            self.assertIn(f'<html lang="{lang}">',manual)
            self.assertIn('<main id="scGuide"',manual)
            self.assertNotIn('<video',manual)
            self.assertNotIn('data:video/',manual)
            self.assertNotIn('@@data@@',manual)
            self.assertNotIn('fetch(',manual)
            self.assertNotRegex(manual,r'<(?:link|script) [^>]*(?:href|src)="http')
            data=manual.split('id="sc-guide-data">',1)[1].split('</script>',1)[0]
            self.assertEqual(json.loads(data),experience.chapters())

    def test_typo_or_duplicate_topic_does_not_silently_replace_a_question(self):
        with tempfile.TemporaryDirectory() as tmp:
            path=Path(tmp)/'test.md'
            for line in ['### Missing key\nText','### Duplicate\n<!-- one | x -->\nText','### Empty\n<!-- two | y -->']:
                path.write_text('## Chapter\n### First\n<!-- one | hint -->\nAnswer\n'+line)
                with self.assertRaises(ValueError):
                    experience.read_topics(path)

    @unittest.skipUnless(shutil.which('node'),'Node checks the assembled scripts')
    def test_all_inline_programs_parse_including_help(self):
        for page in [experience.launcher(),experience.manual(),experience.load('level')]:
            for script in re.findall(r'<script(?: id="[^"]*")?>(.*?)</script>',page,flags=re.S):
                subprocess.run(['node','--check'],input=script,check=True,text=True)
