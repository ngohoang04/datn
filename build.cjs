const esbuild = require('esbuild')
const fs = require('node:fs')
fs.mkdirSync('dist', {recursive:true})
esbuild.buildSync({
  entryPoints: ['frontend/main.jsx'], bundle: true,
  outfile: 'dist/app.js', minify: true
})
fs.writeFileSync('dist/index.html', '<!doctype html><html lang="vi"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Quản lý sân thể thao</title></head><body><div id="root"></div><script src="/app.js"></script></body></html>')
