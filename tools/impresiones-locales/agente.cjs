const http = require('node:http');
const { execFile } = require('node:child_process');
const { promisify } = require('node:util');
const fs = require('node:fs/promises');
const path = require('node:path');
const execFileAsync = promisify(execFile);

async function listarImpresorasWindows() {
  if (process.platform !== 'win32') throw new Error('Este agente requiere Windows.');
  // Script fijo: los nombres enviados por el navegador nunca se ejecutan en PowerShell.
  const script = "$ErrorActionPreference='Stop'; [Console]::OutputEncoding=[System.Text.UTF8Encoding]::new($false); $p=@(Get-CimInstance -ClassName Win32_Printer | Select-Object Name,WorkOffline,PrinterStatus); ConvertTo-Json -InputObject $p -Compress";
  const powershell = path.join(process.env.SystemRoot || 'C:\\Windows', 'System32', 'WindowsPowerShell', 'v1.0', 'powershell.exe');
  const { stdout } = await execFileAsync(powershell, ['-NoProfile', '-NonInteractive', '-Command', script], {
    windowsHide: true, timeout: 15000, maxBuffer: 1024 * 1024, encoding: 'utf8',
  });
  const printers = JSON.parse(stdout.replace(/^\uFEFF/, '').trim());
  return printers.map(p => ({
    nombre: p.Name,
    sinConexion: p.WorkOffline === true || p.PrinterStatus === 7,
  })).sort((a, b) => a.nombre.localeCompare(b.nombre));
}

function crearServidor({ origenes, archivo, listar = listarImpresorasWindows }) {
  const permitidos = new Set(origenes);
  let guardando = false;
  return http.createServer(async (req, res) => {
    const responder = (status, data) => {
      res.writeHead(status, { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' });
      res.end(JSON.stringify(data));
    };
    // Evita acceso desde otras máquinas y hostnames usados para DNS rebinding.
    if (!/^127\.0\.0\.1:\d+$/.test(req.headers.host ?? '')) {
      return responder(403, { error: 'Host no permitido.' });
    }
    const origin = req.headers.origin;
    if (!origin || !permitidos.has(origin)) {
      return responder(403, { error: 'Origen no autorizado en el agente local.' });
    }
    res.setHeader('Access-Control-Allow-Origin', origin);
    res.setHeader('Vary', 'Origin');
    res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
    res.setHeader('Access-Control-Allow-Private-Network', 'true');
    if (req.method === 'OPTIONS') { res.writeHead(204); return res.end(); }

    try {
      if (req.method === 'GET' && req.url === '/printers') {
        return responder(200, await listar());
      }
      if (req.method === 'GET' && req.url === '/configuration') {
        let configuracion;
        try { configuracion = JSON.parse(await fs.readFile(archivo, 'utf8')); }
        catch (error) {
          if (error.code !== 'ENOENT') throw error;
          configuracion = { caja: '', cocina: '' };
        }
        return responder(200, configuracion);
      }
      if (req.method === 'POST' && req.url === '/configuration') {
        if (req.headers['content-type']?.split(';')[0].trim() !== 'application/json') {
          return responder(415, { error: 'Se requiere application/json.' });
        }
        const chunks = [];
        let size = 0;
        for await (const chunk of req) {
          size += chunk.length;
          if (size > 8192) { return responder(413, { error: 'Solicitud demasiado grande.' }); }
          chunks.push(chunk);
        }
        let data;
        try { data = JSON.parse(Buffer.concat(chunks).toString('utf8')); }
        catch { return responder(400, { error: 'JSON inválido.' }); }
        if (!data || typeof data.caja !== 'string' || !data.caja ||
            typeof data.cocina !== 'string' || !data.cocina) {
          return responder(400, { error: 'Selecciona una impresora para Caja y otra para Cocina.' });
        }
        if (guardando) return responder(409, { error: 'Hay otro guardado en curso. Intenta de nuevo.' });
        guardando = true;
        try {
          const printers = await listar();
          if (![data.caja, data.cocina].every(name => printers.some(p => p.nombre === name))) {
            return responder(400, { error: 'Una impresora seleccionada ya no está instalada. Actualiza la lista.' });
          }
          const configuracion = { caja: data.caja, cocina: data.cocina };
          await fs.mkdir(path.dirname(archivo), { recursive: true });
          await fs.writeFile(archivo + '.tmp', JSON.stringify(configuracion, null, 2), 'utf8');
          await fs.rename(archivo + '.tmp', archivo);
          return responder(200, configuracion);
        } finally { guardando = false; }
      }
      return responder(404, { error: 'Ruta no encontrada.' });
    } catch (error) {
      console.error('Agente de impresoras:', error.message);
      return responder(500, { error: 'No se pudo consultar Windows o guardar la configuración. Revisa la consola del agente y el servicio de impresión de Windows.' });
    }
  });
}

if (require.main === module) {
  const origenes = (process.env.IMPRESORAS_ORIGENES || 'http://localhost:4200,http://127.0.0.1:4200')
    .split(',').map(s => s.trim()).filter(Boolean);
  for (const origin of origenes) {
    const url = new URL(origin);
    if (url.origin !== origin || (!['http://localhost:4200', 'http://127.0.0.1:4200'].includes(origin) && url.protocol !== 'https:')) {
      throw new Error('Configura orígenes HTTPS exactos, sin rutas ni barra final.');
    }
  }
  const archivo = path.join(process.env.LOCALAPPDATA || __dirname, 'CheesePizza', 'impresoras.json');
  const servidor = crearServidor({ origenes, archivo });
  servidor.on('error', error => { console.error('No se pudo iniciar el agente:', error.message); process.exitCode = 1; });
  servidor.listen(17891, '127.0.0.1', () => {
    console.log('Agente local de impresoras: http://127.0.0.1:17891');
    console.log('Orígenes permitidos:', origenes.join(', '));
    console.log('Configuración:', archivo);
  });
}

module.exports = { crearServidor, listarImpresorasWindows };
