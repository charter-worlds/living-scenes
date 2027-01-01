import assert from 'node:assert/strict'
import {test} from 'node:test'
import {readFileSync} from 'node:fs'
import {createHash} from 'node:crypto'
test('The shared finish keeps its verified material set without model or project dependencies',()=>{
  const path='godot/finish/'
  const fields=JSON.parse(readFileSync(path+'manifest.json'))
  assert.deepEqual(Object.keys(fields).sort(),['bronze','iron','slate','wood'])
  for(const [key,digest] of Object.entries(fields)){
    const data=readFileSync(path+key+'.png')
    assert.equal(createHash('sha256').update(data).digest('hex'),digest)
    assert.equal(data.readUInt32BE(16),736)
  }
  for(const name of ['last_post/timber.gdshader','sounding_house/wash.gdshader','lamp.gd']){
    assert.match(readFileSync('godot/'+name,'utf8'),/finish\//)
  }
})
