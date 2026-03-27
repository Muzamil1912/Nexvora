const net = require('net');
const client = new net.Socket();
client.connect(4000, '127.0.0.1', () => {
    console.log('PORT_4000_OPEN');
    process.exit(0);
});
client.on('error', (err) => {
    console.log('PORT_4000_CLOSED: ' + err.message);
    process.exit(1);
});
setTimeout(() => {
    console.log('TIMEOUT');
    process.exit(2);
}, 2000);
