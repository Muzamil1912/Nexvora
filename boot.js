import { spawn } from 'child_process';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

console.log('--- NOVACOIN UNIFIED BOOT SEQUENCE STARTING ---');

const spawnService = (name, cwd, command, args) => {
    console.log(`[BOOT] Synchronizing ${name} signal...`);
    const service = spawn(command, args, { cwd, shell: true, stdio: 'inherit' });
    
    service.on('error', (err) => console.error(`[ERROR] ${name} launch failure:`, err.message));
    service.on('exit', (code) => console.log(`[EXIT] ${name} decommissioned with code ${code}`));
    return service;
};

// Start Backend
const backend = spawnService('BACKEND', path.join(__dirname, 'backend'), 'node', ['src/index.js']);

// Wait for backend to stabilize before launching frontend
setTimeout(() => {
    console.log('[BOOT] Initializing FRONTEND UI Magnitude...');
    const frontend = spawnService('FRONTEND', path.join(__dirname, 'frontend'), 'npm', ['run', 'dev', '--', '-p', '3000']);
}, 10000);
