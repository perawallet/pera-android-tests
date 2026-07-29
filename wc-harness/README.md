# Pera WC v1 dApp harness (E2E)

Host-side WalletConnect **v1** dApp client used by `Tests/WalletConnectTest.robot`. It opens sessions
on Pera's self-hosted bridge (`wallet-connect-c.perawallet.app`) and exposes an HTTP control surface
on `localhost:8899` (`/uri`, `/status`, `/sign`, `/sign-result`). chainId **4160** (AlgorandChainId.all)
is required so the wallet's network check passes on any network.

Setup: `cd wc-harness && npm i`  (node_modules gitignored). The Robot suite starts/stops it automatically.
