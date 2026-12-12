const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs/promises');
const os = require('node:os');
const path = require('node:path');
const { once } = require('node:events');
const { crearServidor } = require('./agente.cjs');

test('catálogo, persistencia, validación de impresoras y acceso por origen', async t => {
  const directorio = await fs.mkdtemp(path.join(os.tmpdir(), 'cheese-impresoras-'));
  const archivo = path.join(directorio, 'impresoras.json');
  let catalogo = [{ nombre: 'Térmica Caja', sinConexion: false }, { nombre: 'Cocina USB', sinConexion: true }];
  let fallaWindows = false;
  const servidor = crearServidor({
    origenes: ['https://pos.example.com'], archivo,
    listar: async () => { if (fallaWindows) throw new Error('WMI no disponible'); return catalogo; },
  });
  servidor.listen(0, '127.0.0.1');
  await once(servidor, 'listening');
  t.after(async () => {
    await new Promise(resolve => servidor.close(resolve));
    // directorio es el resultado absoluto de mkdtemp dentro de os.tmpdir().
    await fs.rm(directorio, { recursive: true, force: true });
  });
  const base = 'http://127.0.0.1:' + servidor.address().port;
  const solicitar = (ruta, opciones = {}) => fetch(base + ruta, {
    ...opciones, headers: { Origin: 'https://pos.example.com', ...opciones.headers },
  });
  const guardar = data => solicitar('/configuration', {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data),
  });

  await t.test('rechaza sitios ajenos y solicitudes sin origen', async () => {
    assert.equal((await solicitar('/printers', { headers: { Origin: 'https://ajeno.example' } })).status, 403);
    assert.equal((await fetch(base + '/printers')).status, 403);
  });
  await t.test('autoriza preflight solo al origen configurado', async () => {
    const res = await solicitar('/configuration', { method: 'OPTIONS' });
    assert.equal(res.status, 204);
    assert.equal(res.headers.get('access-control-allow-origin'), 'https://pos.example.com');
    assert.equal(res.headers.get('access-control-allow-private-network'), 'true');
  });
  await t.test('lista Unicode y conserva estado sin conexión; configuración inicial vacía', async () => {
    assert.deepEqual(await (await solicitar('/printers')).json(), catalogo);
    assert.deepEqual(await (await solicitar('/configuration')).json(), { caja: '', cocina: '' });
  });
  const configuracion = { caja: 'Térmica Caja', cocina: 'Cocina USB' };
  await t.test('guarda en disco y recupera las dos asignaciones', async () => {
    assert.equal((await guardar(configuracion)).status, 200);
    assert.deepEqual(JSON.parse(await fs.readFile(archivo, 'utf8')), configuracion);
    assert.deepEqual(await (await solicitar('/configuration')).json(), configuracion);
  });
  await t.test('rechaza destinos vacíos, inventados o desinstalados sin borrar el guardado', async () => {
    assert.equal((await guardar(null)).status, 400);
    assert.equal((await guardar({ caja: '', cocina: 'Cocina USB' })).status, 400);
    assert.equal((await guardar({ caja: 'Inexistente', cocina: 'Cocina USB' })).status, 400);
    catalogo = catalogo.slice(0, 1);
    assert.equal((await guardar(configuracion)).status, 400);
    assert.deepEqual(await (await solicitar('/configuration')).json(), configuracion);
  });
  await t.test('maneja fallos de Windows sin simular una lista exitosa', async () => {
    fallaWindows = true;
    assert.equal((await solicitar('/printers')).status, 500);
    fallaWindows = false;
  });
  await t.test('rechaza JSON inválido y tipos de contenido inesperados', async () => {
    assert.equal((await solicitar('/configuration', { method: 'POST', body: '{}' })).status, 415);
    assert.equal((await solicitar('/configuration', {
      method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{',
    })).status, 400);
  });
});
