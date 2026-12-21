const mysql = require('mysql2/promise')
function connect() {
  const { DB_HOST,DB_PORT,DB_USER,DB_PASSWORD,DB_NAME } = process.env
  if (!DB_USER || !DB_NAME) throw Error('Thiếu cấu hình DB_USER hoặc DB_NAME')
  return mysql.createPool({host:DB_HOST||'127.0.0.1',port:Number(DB_PORT||3306),
    user:DB_USER,password:DB_PASSWORD,database:DB_NAME,dateStrings:true,connectionLimit:5})
}
if (require.main===module) {
  const pool=connect()
  pool.query('SELECT name, sport FROM courts ORDER BY id').then(([r])=>console.table(r))
    .catch(e=>{console.error(e.code); process.exitCode=1}).finally(()=>pool.end())
}
module.exports=connect
