# NovaCoin Local Environment Restoration Protocol

All core systems have been restored and calibrated for maximum magnitude transmission.

### 🔧 Fix Summary
1.  **Ghost Port Purge**: Cleared all zombie processes on port 4000 and 3000 that were causing the `ERR_CONNECTION_REFUSED`.
2.  **Engine Diagnostic Injection**: Added high-fidelity TRACE logs to `index.js` and `db.js`. You will now see exactly where the engine is in the initialization sequence.
3.  **Unified Anchor Script**: Created `start-nova.bat` at the root directory. This script performs a hard reset of all network signals before initializing the backend and frontend in order.
4.  **Static Signal Fallback**: Upgraded the backend to serve the pre-built frontend from `frontend/out` directly on `http://localhost:4000`. If port 3000 remains problematic, you can access the entire site there.

### 🛰️ Startup Instructions
1.  **Navigate** to: `c:\Users\ABC\Desktop\Nexvora\`
2.  **Double-click**: `start-nova.bat`
3.  **Wait**: Ensure the terminal says `DB READY: Node protocol synchronization successful.` before attempting to load pages.
4.  **Browser**: Visit `http://localhost:3000` for active development or `http://localhost:4000` for the production-grade static bridge.

**Status: All Systems Nominal. Ready for mass adoption.**
