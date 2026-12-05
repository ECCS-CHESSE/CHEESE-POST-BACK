package eccs.com.modules.controlventas.cancelaciones.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.middleware.JsonParserMiddleware;
import eccs.com.modules.pos.cancelaciones.dto.CancelarRequestDTO;
import eccs.com.modules.pos.cancelaciones.query.FolioQuery;
import eccs.com.modules.pos.cancelaciones.service.FolioServiceImpl;

import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class FolioServiceImplTest {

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
