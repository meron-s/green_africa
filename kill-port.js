const { execSync } = require('child_process');

const port = process.argv[2];
if (!port) {
  console.log('No port specified to check.');
  process.exit(0);
}

try {
  const output = execSync('netstat -ano -p tcp', { encoding: 'utf8' });
  const lines = output.split('\n');
  const pids = new Set();

  for (const line of lines) {
    if (line.includes('LISTENING') && (line.includes(`:${port} `) || line.includes(`:${port}\r`))) {
      const parts = line.trim().split(/\s+/);
      const pid = parts[parts.length - 1];
      if (pid && pid !== '0' && !isNaN(Number(pid))) {
        pids.add(pid);
      }
    }
  }

  if (pids.size > 0) {
    pids.forEach((pid) => {
      try {
        console.log(`Port ${port} is currently in use by process PID ${pid}. Killing process...`);
        execSync(`taskkill /F /PID ${pid}`, { stdio: 'ignore' });
        console.log(`Killed PID ${pid}.`);
      } catch (err) {
        console.warn(`Could not kill PID ${pid}: ${err.message}`);
      }
    });
    console.log(`Port ${port} is now free.`);
  } else {
    console.log(`Port ${port} is free.`);
  }
} catch (err) {
  console.log(`Port check completed.`);
}
