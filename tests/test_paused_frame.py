"""A slow answer must never put another skier over the current video."""
from pathlib import Path
import shutil
import subprocess
import unittest

SCRIPT = Path(__file__).resolve().parents[1]/'06_Analysis_Engine'/'paused_frame.tpl'


@unittest.skipUnless(shutil.which('node'), 'Node runs the paused frame controller')
class PausedFrame(unittest.TestCase):
    def test_out_of_order_decode_and_browser_fallback(self):
        subprocess.run(['node','-'],check=True,text=True,timeout=10,input=SCRIPT.read_text()+"""
const assert=require('node:assert/strict')
const rendered=[], requests=[]
const context={clearRect(){},drawImage(source){rendered.push(source.name)}}
global.document={createElement:()=>({getContext:()=>context,setAttribute(){}}),addEventListener(){}}
const video=Object.assign(new EventTarget(),{
 name:'browser',paused:true,seeking:false,readyState:3,currentTime:1,
 videoHeight:100,videoWidth:200,src:'A',after(){}
})
const notify=type=>video.dispatchEvent(new Event(type))
const next=()=>new Promise(ok=>setImmediate(ok))
async function check(){
 const layer=pausedFrame(video,()=>new Promise((ok,fail)=>requests.push({ok,fail})))
 notify('seeked')
 notify('canplay')
 assert.equal(requests.length,1)
 notify('seeking')
 video.currentTime=2
 notify('seeked')
 notify('seeking')
 video.currentTime=1
 notify('seeked')
 requests[2].ok({name:'new'})
 await next()
 assert.equal(layer.hidden,false)
 requests[1].ok({name:'wrong time'})
 requests[0].ok({name:'replaced'})
 await next()
 assert.deepEqual(rendered,['new'])
 video.currentTime=3
 notify('seeked')
 assert.equal(layer.hidden,true)
 notify('emptied')
 video.src='B'
 notify('loadeddata')
 requests[3].ok({name:'another skier'})
 requests[4].fail(new Error('decoder unavailable'))
 await next()
 assert.deepEqual(rendered,['new','browser'])
 notify('seeked')
 video.paused=false
 notify('play')
 requests[5].ok({name:'paused'})
 await next()
 assert.equal(layer.hidden,true)
 assert.deepEqual(rendered,['new','browser'])
}
check().catch(err=>{console.error(err);process.exitCode=1})
""")


if __name__=='__main__':
    unittest.main()
