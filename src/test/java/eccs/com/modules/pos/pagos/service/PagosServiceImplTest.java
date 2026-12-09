package eccs.com.modules.pos.pagos.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.middleware.JsonParserMiddleware;
import eccs.com.modules.pos.pagos.dto.AuthNipDTO;
import eccs.com.modules.pos.pagos.query.PagosQuery;
import org.junit.jupiter.api.Test;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class PagosServiceImplTest {

    @Test
    void authNipConsultaYDevuelveElResultado() {
        PagosQuery query = mock(PagosQuery.class);
        JsonParserMiddleware parser = mock(JsonParserMiddleware.class);
        PagosServiceImpl service = new PagosServiceImpl(query, parser);
        AuthNipDTO request = new AuthNipDTO();
        request.setId(1);
        request.setNip("1234");
        List<Map<String, Object>> rows = List.of(Map.of("resultado", "ok"));
        Map<String, Object> result = Map.of("resultado", "ok");
        when(query.authNip(1, "1234")).thenReturn(rows);
        when(parser.parseFunction(rows)).thenReturn(result);

        ResponseDto<Object> response = service.authNip(request);

        assertTrue(response.isSuccess());
        assertEquals("ECCS - CONTROL INVENTARIOS - FOLIO", response.getTitulo());
        assertEquals("CONSULTA DE MANERA EXITOSA", response.getMensaje());
        assertEquals(result, response.getResponse());
    }

    @Test
    void authNipConservaElMensajeDeCredencialesIncorrectas() {
        PagosQuery query = mock(PagosQuery.class);
        PagosServiceImpl service = new PagosServiceImpl(query, mock(JsonParserMiddleware.class));
        AuthNipDTO request = new AuthNipDTO();
        request.setId(1);
        request.setNip("1234");
        SQLException sqlError = new SQLException(
            "ERROR: no se encontro la venta revisar  |Comprobante |Sucursal . (,,,,)", "P0001");
        when(query.authNip(1, "1234")).thenThrow(new RuntimeException("JDBC exception", sqlError));

        ResponseDto<Object> response = service.authNip(request);

        assertFalse(response.isSuccess());
        assertEquals("Usuario o contraseña incorrecta", response.getMensaje());
        assertNull(response.getResponse());
    }

    @Test
    void authNipConservaOtrosErrores() {
        PagosQuery query = mock(PagosQuery.class);
        PagosServiceImpl service = new PagosServiceImpl(query, mock(JsonParserMiddleware.class));
        AuthNipDTO request = new AuthNipDTO();
        request.setId(1);
        request.setNip("1234");
        when(query.authNip(1, "1234")).thenThrow(new RuntimeException("fallo de conexión"));

        ResponseDto<Object> response = service.authNip(request);

        assertFalse(response.isSuccess());
        assertEquals("Error: fallo de conexión", response.getMensaje());
        assertNull(response.getResponse());
    }
}
