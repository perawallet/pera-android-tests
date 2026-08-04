/* WC v1 dApp harness for Pera E2E (Android). Host-side control surface for Robot.
 *   GET  /uri         -> create a fresh WC v1 session on Pera's bridge, return { uri }
 *   GET  /status      -> { connected, accounts }
 *   POST /sign        -> build an unsigned amount-0 SELF payment (from the connected account, on the
 *                        app's active network) and send algo_signTxn. Self + amount 0 + never
 *                        submitted => no transfer, no on-chain effect (safe; send-rule unaffected).
 *   GET  /sign-result -> { requested, done, rejected }
 * chainId 4160 (AlgorandChainId.all) is REQUIRED or the wallet errors "network doesn't match". */
const http = require('http')
const WCmod = require('@walletconnect/client'); const WalletConnect = WCmod.default || WCmod
const algosdk = require('algosdk')
const BRIDGE = 'https://wallet-connect-c.perawallet.app'
// Hardcoded suggested params per network (genesis id + hash). The txn is a self, amount-0, NEVER
// submitted payment — so the rounds are arbitrary and no live node is needed (avoids the flaky
// network + Pera's 403 nodes). The genesis hash just has to match the wallet's active network so it
// doesn't error "network doesn't match".
const GENESIS = {
  mainnet: { genesisID: 'mainnet-v1.0', genesisHash: 'wGHE2Pwdvd7S12BL5FaOP20EGYesN73ktiC1qzkkit8=' },
  testnet: { genesisID: 'testnet-v1.0', genesisHash: 'SGO1GKSzyE7IEPItTxCByw9x8FmnrCDexi9/cOUJOiI=' },
}
let connector=null, connected=false, accounts=[]
let signRequested=false, signDone=false, signRejected=false, signError=null
function newSession(cb){
  connector = new WalletConnect({ bridge: BRIDGE, clientMeta:{ name:'Pera E2E', description:'E2E harness', url:'https://perawallet.app', icons:[] } })
  connected=false; accounts=[]; signRequested=false; signDone=false; signRejected=false
  connector.on('connect',(e,p)=>{ connected=true; accounts=p?.params?.[0]?.accounts||[] })
  connector.on('disconnect',()=>{ connected=false })
  connector.createSession({ chainId: 4160 }).then(()=>cb(connector.uri)).catch(err=>cb(null,err))
}
function selfTxn(network, noteStr){
  const from = accounts[0]
  const g = GENESIS[network] || GENESIS.mainnet
  const sp = { fee: 1000, flatFee: true, firstValid: 1, lastValid: 1001, minFee: 1000,
               genesisID: g.genesisID, genesisHash: new Uint8Array(Buffer.from(g.genesisHash, 'base64')) }
  const extra = noteStr ? { note: new Uint8Array(Buffer.from(noteStr)) } : {}
  return algosdk.makePaymentTxnWithSuggestedParamsFromObject({ sender: from, receiver: from, amount: 0, suggestedParams: sp, ...extra })
}
function markStart(){ signRequested=true; signDone=false; signRejected=false; signError=null }
function markErr(e){ signDone=true; signError=(e&&e.message)||String(e); if(/reject/i.test(signError)) signRejected=true }

async function sendSignRequest(network){
  markStart()
  try {
    const b64 = Buffer.from(algosdk.encodeUnsignedTransaction(selfTxn(network))).toString('base64')
    await connector.sendCustomRequest({ method:'algo_signTxn', params:[[{ txn: b64 }]] })
    signDone=true
  } catch(e){ markErr(e) }
}
// Group signing: two self, amount-0 txns assigned a shared group id → algo_signTxn opens the
// group review (TransactionListScreen). Never submitted → no on-chain effect.
async function sendGroupRequest(network){
  markStart()
  try {
    const t1 = selfTxn(network), t2 = selfTxn(network, 'g2')
    algosdk.assignGroupID([t1, t2])
    const b1 = Buffer.from(algosdk.encodeUnsignedTransaction(t1)).toString('base64')
    const b2 = Buffer.from(algosdk.encodeUnsignedTransaction(t2)).toString('base64')
    await connector.sendCustomRequest({ method:'algo_signTxn', params:[[{ txn: b1 }, { txn: b2 }]] })
    signDone=true
  } catch(e){ markErr(e) }
}
// Arbitrary-data: algo_signData with an ARRAY of PeraArbitraryDataMessage → ArbitraryDataSigningScreen.
async function sendArbitraryRequest(){
  markStart()
  try {
    const signer = accounts[0]
    const data = Buffer.from('Pera E2E arbitrary-data test').toString('base64')
    await connector.sendCustomRequest({ method:'algo_signData', params:[{ signer, data, message:'Pera E2E', chainId: 4160 }] })
    signDone=true
  } catch(e){ markErr(e) }
}
// ARC-60: algo_signData with a single OBJECT carrying authenticatorData + metadata.scope → Arc60SigningScreen.
async function sendArc60Request(){
  markStart()
  try {
    const signer = accounts[0]
    const params = {
      data: Buffer.from('{"note":"Pera E2E ARC-60"}').toString('base64'),
      signer,
      domain: 'perawallet.app',
      authenticatorData: Buffer.from('pera-e2e-authenticator-data').toString('base64'),
      metadata: { scope: 1, encoding: 'base64' },
    }
    await connector.sendCustomRequest({ method:'algo_signData', params })
    signDone=true
  } catch(e){ markErr(e) }
}
function readBody(req,cb){ let b=''; req.on('data',c=>b+=c); req.on('end',()=>cb(b)) }
http.createServer((req,res)=>{
  res.setHeader('content-type','application/json')
  if(req.url==='/uri'){ newSession((uri,err)=>res.end(JSON.stringify({uri:uri||null,err:err&&err.message}))) }
  else if(req.url==='/status'){ res.end(JSON.stringify({connected,accounts})) }
  else if(req.url==='/sign' && req.method==='POST'){
    readBody(req,(b)=>{ const net=(b&&b.trim())||'mainnet'; sendSignRequest(net).catch(()=>{}); res.end(JSON.stringify({pending:true})) })
  }
  else if(req.url==='/sign-group' && req.method==='POST'){
    readBody(req,(b)=>{ const net=(b&&b.trim())||'mainnet'; sendGroupRequest(net).catch(()=>{}); res.end(JSON.stringify({pending:true})) })
  }
  else if(req.url==='/sign-arbitrary' && req.method==='POST'){
    sendArbitraryRequest().catch(()=>{}); res.end(JSON.stringify({pending:true}))
  }
  else if(req.url==='/sign-arc60' && req.method==='POST'){
    sendArc60Request().catch(()=>{}); res.end(JSON.stringify({pending:true}))
  }
  else if(req.url==='/sign-result'){ res.end(JSON.stringify({requested:signRequested, done:signDone, rejected:signRejected, error:signError})) }
  else { res.statusCode=404; res.end('{}') }
}).listen(8899, ()=>console.log('HARNESS_UP :8899'))
