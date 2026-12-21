const express = require('express')
const path = require('node:path')
const app = express()
app.disable('x-powered-by')
app.get('/api/v1/health', (req,res)=>res.json({status:'ok', mode:'starter'}))
app.use(express.static(path.join(__dirname,'../dist')))
app.use((req,res)=>res.status(404).json({code:'NOT_IMPLEMENTED',message:'Chưa triển khai đường dẫn này.'}))
if (require.main===module) app.listen(Number(process.env.PORT||3000),'127.0.0.1',function(){
  console.log('Mở http://127.0.0.1:'+this.address().port)
})
module.exports=app
