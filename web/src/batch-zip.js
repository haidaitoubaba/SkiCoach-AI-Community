// Stored ZIP. Paths are generated locally and never derived from user filenames.
const table=Uint32Array.from({length:256},(_,x)=>{
  for(let i=0;i<8;i++)x=(x>>>1)^((x&1)?0xedb88320:0)
  return x
})
function record(length,fields){
  const data=new Uint8Array(length),v=new DataView(data.buffer)
  for(const [k,x,size] of fields)size===4?v.setUint32(k,x,true):v.setUint16(k,x,true)
  return data
}
export function batchZip(){
  const parts=[],index=[],utf=new TextEncoder()
  let pos=0,central=0,count=0
  return {
    add(path,text){
      if(!/^[A-Za-z0-9_.-]+(?:\/[A-Za-z0-9_.-]+)*$/.test(path)||path.includes('..'))throw Error('path')
      const name=utf.encode(path),body=utf.encode(text),n=body.length
      if(count>=65534||name.length>65535||pos+central+2*name.length+n+120>0xffffffff)throw Error('zip size')
      let crc=0xffffffff
      for(const x of body)crc=table[(crc^x)&255]^(crc>>>8)
      crc^=0xffffffff
      const header=record(30,[[0,0x04034b50,4],[4,20],[12,33],[14,crc,4],[18,n,4],[22,n,4],[26,name.length]])
      const entry=record(46,[[0,0x02014b50,4],[4,20],[42,pos,4]])
      entry.set(header.subarray(4),6)
      parts.push(new Blob([header,name,body]))
      index.push(entry,name)
      central+=46+name.length
      pos+=30+name.length+n
      count++
    },
    file(){
      const end=record(22,[[0,0x06054b50,4],[8,count],[10,count],[12,central,4],[16,pos,4]])
      return new File([...parts,...index,end],'TurnPeek-Batch.zip',{type:'application/zip'})
    }
  }
}
