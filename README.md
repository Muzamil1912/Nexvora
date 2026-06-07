# Nexvora / NovaCoin — Local Run Scripts

Helper scripts for running the NovaCoin platform locally (Next.js frontend +
Node/Express backend).

## Quick start (Windows)

1. Make sure your `frontend/` and `backend/` folders are present next to these
   scripts.
2. Double-click **`start-nova.bat`**.

`start-nova.bat` will:

1. **Free the ports** `3000`, `3005`, `4000`, `4005` by killing any process that
   is still listening on them (this is what prevents the recurring
   `EADDRINUSE: address already in use` error from a leftover/zombie server).
2. Install `backend/` dependencies if `node_modules` is missing.
3. Start the **backend** and then **poll `http://127.0.0.1:4000/api/health`**
   until it actually responds — instead of guessing with a fixed delay — so the
   frontend never starts before the DB is ready.
4. Install `frontend/` dependencies if needed, start the **frontend**, wait
   until the dev server is actually accepting connections, then open the
   browser at the correct port (auto-detects `3000` or `3005`).

To stop everything and release the ports, run **`stop-nova.bat`**.

## Configuring ports

Edit the variables at the top of `start-nova.bat`:

```bat
set "BACKEND_PORT=4000"
set "FRONTEND_PORT=3000"
set "PORTS_TO_CLEAR=3000 3005 4000 4005"
```

## Why the old launcher failed

The previous launcher only cleared ports `3000` and `4000`, but the servers had
also run on `3005`/`4005`. A leftover backend kept holding the port, so the new
backend died with `EADDRINUSE` and the browser then showed
`ERR_CONNECTION_REFUSED`. The launcher also waited a fixed 8 seconds before
starting the frontend, which was sometimes too short. The current scripts clear
every relevant port and wait on real health/port checks instead.
