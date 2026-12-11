package eccs.com.modules.controlventas.cancelaciones.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.middleware.JsonParserMiddleware;
import eccs.com.modules.pos.cancelaciones.dto.AuthRequestDTO;
import eccs.com.modules.pos.cancelaciones.dto.CancelarRequestDTO;
import eccs.com.modules.pos.cancelaciones.query.FolioQuery;
import eccs.com.modules.pos.cancelaciones.service.FolioServiceImpl;

import org.junit.jupiter.api.Test;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class FolioServiceImplTest {

    @Test
    void authGerente_devuelveMensajeParaCredencialesIncorrectas() {
        FolioQuery folioQuery = mock(FolioQuery.class);
        JsonParserMiddleware parser = mock(JsonParserMiddleware.class);
        FolioServiceImpl service = new FolioServiceImpl(folioQuery, parser);
        AuthRequestDTO request = new AuthRequestDTO();
        request.setUsuario("usuario");
        request.setPass("incorrecta");
        request.setId(1);
        SQLException sqlError = new SQLException(
            "ERROR: no se encontro la venta revisar  |Comprobante |Sucursal . (,,,,)\n"
                + "  Where: PL/pgSQL function pos.fn_auth_gerente line 26 at RAISE",
            "P0001");
        when(folioQuery.authGerente("usuario", "incorrecta", 1))
            .thenThrow(new RuntimeException("JDBC exception", sqlError));

        ResponseDto<Object> response = service.authGerente(request);

        assertFalse(response.isSuccess());
        assertEquals("Usuario o contraseña incorrecta", response.getMensaje());
        assertNull(response.getResponse());
    }

    @Test
    void authGerente_devuelveMensajeCuandoNoSeEncuentraEmpleado() {
        FolioQuery folioQuery = mock(FolioQuery.class);
        FolioServiceImpl service = new FolioServiceImpl(folioQuery, mock(JsonParserMiddleware.class));
        AuthRequestDTO request = new AuthRequestDTO();
        request.setUsuario("usuario");
        request.setPass("incorrecta");
        request.setId(1);
        SQLException sqlError = new SQLException(
            "ERROR: no se encontro empleado revisar su configuracion. (datos)\n"
                + "  Where: PL/pgSQL function pos.fn_auth_gerente(character varying,character varying,integer) line 30 at RAISE",
            "P0001");
        when(folioQuery.authGerente("usuario", "incorrecta", 1))
            .thenThrow(new RuntimeException("JDBC exception", sqlError));

        ResponseDto<Object> response = service.authGerente(request);

        assertFalse(response.isSuccess());
        assertEquals("Usuario o contraseña incorrecta", response.getMensaje());
        assertNull(response.getResponse());
    }

    @Test
    void authGerente_noConfundeOtrosErroresConEmpleadoNoEncontrado() {
        FolioQuery folioQuery = mock(FolioQuery.class);
        FolioServiceImpl service = new FolioServiceImpl(folioQuery, mock(JsonParserMiddleware.class));
        AuthRequestDTO request = new AuthRequestDTO();
        request.setUsuario("usuario");
        request.setPass("pass");
        request.setId(1);
        SQLException sqlError = new SQLException(
            "ERROR: no se encontro empleado revisar su configuracion.", "08006");
        when(folioQuery.authGerente("usuario", "pass", 1))
            .thenThrow(new RuntimeException("fallo de conexión", sqlError));

        ResponseDto<Object> response = service.authGerente(request);

        assertFalse(response.isSuccess());
        assertEquals("Error: fallo de conexión", response.getMensaje());
        assertNull(response.getResponse());
    }

    @Test
    void authGerente_conservaOtrosErroresDeBaseDeDatos() {
        FolioQuery folioQuery = mock(FolioQuery.class);
        FolioServiceImpl service = new FolioServiceImpl(folioQuery, mock(JsonParserMiddleware.class));
        AuthRequestDTO request = new AuthRequestDTO();
        request.setUsuario("usuario");
        request.setPass("pass");
        request.setId(1);
        when(folioQuery.authGerente("usuario", "pass", 1))
            .thenThrow(new RuntimeException("fallo de conexión", new SQLException("conexión perdida", "08006")));

        ResponseDto<Object> response = service.authGerente(request);

        assertFalse(response.isSuccess());
        assertEquals("Error: fallo de conexión", response.getMensaje());
        assertNull(response.getResponse());
    }

    @Test
    void authGerente_conservaRespuestaExitosa() {
        FolioQuery folioQuery = mock(FolioQuery.class);
        JsonParserMiddleware parser = mock(JsonParserMiddleware.class);
        FolioServiceImpl service = new FolioServiceImpl(folioQuery, parser);
        AuthRequestDTO request = new AuthRequestDTO();
        request.setUsuario("usuario");
        request.setPass("pass");
        request.setId(1);
        List<Map<String, Object>> rows = List.of(Map.of("resultado", "ok"));
        Map<String, Object> result = Map.of("resultado", "ok");
        when(folioQuery.authGerente("usuario", "pass", 1)).thenReturn(rows);
        when(parser.parseFunction(rows)).thenReturn(result);

        ResponseDto<Object> response = service.authGerente(request);

        assertTrue(response.isSuccess());
        assertEquals(result, response.getResponse());
    }

    @Test
    void cancelarFolio_delegaEnLaFuncionDeBaseYDevuelveRespuestaExitosa() {
        FolioQuery folioQuery = mock(FolioQuery.class);
        JsonParserMiddleware jsonParserMiddleware = mock(JsonParserMiddleware.class);
        FolioServiceImpl service = new FolioServiceImpl(folioQuery, jsonParserMiddleware);

        CancelarRequestDTO request = new CancelarRequestDTO();
        request.setMotivo_cancelacion("error");
        request.setId_empleado(1);
        request.setId_venta(123);

        when(folioQuery.cancelarVenta("error", false, 1, 123)).thenReturn(List.of(Map.of("result", "ok")));
        when(jsonParserMiddleware.parseFunction(anyList())).thenReturn(Map.of("result", "ok"));

        ResponseDto<Object> response = service.cancelarVenta(request);

        assertTrue(response.isSuccess());
        verify(folioQuery).cancelarVenta("error", false, 1, 123);
        verify(jsonParserMiddleware).parseFunction(anyList());
    }
}
