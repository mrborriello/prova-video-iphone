const http=require('http'),fs=require('fs'),path=require('path');
fs.mkdirSync('risultati',{recursive:true});
const tipi={'.html':'text/html; charset=utf-8','.mjs':'text/javascript','.mp4':'video/mp4','.mov':'video/quicktime'};
http.createServer((q,r)=>{const u=new URL(q.url,'http://x');
 if(q.method==='POST'){const b=[];q.on('data',d=>b.push(d)).on('end',()=>{const dati=Buffer.concat(b);
  if(u.pathname==='/log'){fs.appendFileSync('risultati/log.txt',dati+'\n');console.log(String(dati))}
  else fs.writeFileSync('risultati/'+path.basename(u.searchParams.get('nome')),dati);r.end('ok')});return}
 const nome=path.basename(u.pathname);const f=[path.join('pagina',nome),path.join('video',nome)].find(x=>fs.existsSync(x));
 if(!f){r.statusCode=404;return r.end()}
 const s=fs.statSync(f).size,t=tipi[path.extname(f)]||'application/octet-stream',m=/bytes=(\d+)-(\d*)/.exec(q.headers.range||'');
 if(m){const a=+m[1],z=m[2]?+m[2]:s-1;r.writeHead(206,{'content-type':t,'content-range':`bytes ${a}-${z}/${s}`,'accept-ranges':'bytes','content-length':z-a+1});return fs.createReadStream(f,{start:a,end:z}).pipe(r)}
 r.writeHead(200,{'content-type':t,'content-length':s,'accept-ranges':'bytes','cache-control':'no-store'});fs.createReadStream(f).pipe(r)}).listen(8123,()=>console.log('pronto'));
