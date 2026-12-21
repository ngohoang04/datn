const test=require('node:test')
const assert=require('node:assert/strict')
const app=require('../backend/app.cjs')
test('Express trả về trạng thái và phân biệt API chưa có',async t=>{
 const server=app.listen(0,'127.0.0.1')
 t.after(()=>server.close())
 await require('node:events').once(server,'listening')
 const base='http://127.0.0.1:'+server.address().port+'/api/v1'
 assert.deepEqual(await (await fetch(base+'/health')).json(),{status:'ok',mode:'starter'})
 assert.equal((await fetch(base+'/bookings')).status,404)
})
