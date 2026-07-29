/* WC v1 dApp harness for Pera E2E (Android). Host-side control surface for Robot.
 *   GET /uri     -> create a fresh WC v1 session on Pera's bridge, return { uri }
 *   GET /status  -> { connected, accounts }
 *   POST /sign   -> send an algo_signTxn request (opaque txn), return { pending:true }
 *   GET /sign-result -> { done, rejected } once the wallet responds
 * chainId 4160 (AlgorandChainId.all) is REQUIRED or the wallet errors "network doesn't match". */
const http = require('http')
const WCmod = require('@walletconnect/client'); const WalletConnect = WCmod.default || WCmod
const BRIDGE = 'https://wallet-connect-c.perawallet.app'
let connector=null, connected=false, accounts=[], signDone=false, signRejected=false
function newSession(cb){
  connector = new WalletConnect({ bridge: BRIDGE, clientMeta:{ name:'Pera E2E', description:'E2E harness', url:'https://perawallet.app', icons:[] } })
  connected=false; accounts=[]; signDone=false; signRejected=false
  connector.on('connect',(e,p)=>{ connected=true; accounts=p?.params?.[0]?.accounts||[] })
  connector.on('disconnect',()=>{ connected=false })
  connector.createSession({ chainId: 4160 }).then(()=>cb(connector.uri)).catch(err=>cb(null,err))
}
function readBody(req,cb){ let b=''; req.on('data',c=>b+=c); req.on('end',()=>cb(b)) }
http.createServer((req,res)=>{
  res.setHeader('content-type','application/json')
  if(req.url==='/uri'){ newSession((uri,err)=>res.end(JSON.stringify({uri:uri||null,err:err&&err.message}))) }
  else if(req.url==='/status'){ res.end(JSON.stringify({connected,accounts})) }
  else if(req.url==='/sign' && req.method==='POST'){
    readBody(req,(body)=>{
      const txn = body || 'AA=='  // opaque base64 stand-in; the wallet renders the request either way
      connector.sendCustomRequest({ method:'algo_signTxn', params:[[{ txn }]] })
        .then(()=>{ signDone=true }).catch(()=>{ signDone=true; signRejected=true })
      res.end(JSON.stringify({pending:true}))
    })
  }
  else if(req.url==='/sign-result'){ res.end(JSON.stringify({done:signDone, rejected:signRejected})) }
  else { res.statusCode=404; res.end('{}') }
}).listen(8899, ()=>console.log('HARNESS_UP :8899'))
