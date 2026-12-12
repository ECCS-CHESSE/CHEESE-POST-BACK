package eccs.com.modules.pos.cortes.controller;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.middleware.JsonParserMiddleware;
import eccs.com.modules.pos.cancelaciones.controller.FolioController;
import eccs.com.modules.pos.cancelaciones.service.FolioService;
import eccs.com.modules.pos.cortes.query.CortesQuery;
import eccs.com.modules.pos.cortes.service.CortesServiceImpl;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class CortesControllerTest {

    @Test
    void authUsaSuPropiaConsultaYConservaElEndpointDeCancelaciones() throws Exception {
        CortesQuery query = mock(CortesQuery.class);
        JsonParserMiddleware parser = mock(JsonParserMiddleware.class);
        FolioService folioService = mock(FolioService.class);
        List<Map<String, Object>> rows = List.of(Map.of("resultado", "ok"));
        when(query.authGerente("usuario", "clave", 1)).thenReturn(rows);
        when(parser.parseFunction(rows)).thenReturn(Map.of("resultado", "ok"));
        ResponseDto<Object> folioResponse = new ResponseDto<>();
        folioResponse.setSuccess(true);
        when(folioService.authGerente(any())).thenReturn(folioResponse);
        MockMvc mockMvc = MockMvcBuilders.standaloneSetup(
            new CortesController(new CortesServiceImpl(query, parser)),
            new FolioController(folioService)
        ).build();

        mockMvc.perform(post("/pos/cortes/auth")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"usuario\":\"usuario\",\"pass\":\"clave\",\"id\":1}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.success").value(true))
            .andExpect(jsonPath("$.mensaje").value("CONSULTA DE MANERA EXITOSA"))
            .andExpect(jsonPath("$.response.resultado").value("ok"));

        verify(query).authGerente("usuario", "clave", 1);
        verifyNoInteractions(folioService);
        mockMvc.perform(post("/pos/cancelaciones/auth")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"usuario\":\"usuario\",\"pass\":\"clave\",\"id\":1}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.success").value(true));
        verify(folioService).authGerente(any());
    }

    @Test
    void authConservaElMensajeDeCredencialesIncorrectas() throws Exception {
        CortesQuery query = mock(CortesQuery.class);
        when(query.authGerente("usuario", "clave", null)).thenThrow(new RuntimeException(
            "JDBC exception", new SQLException("ERROR: no se encontro empleado revisar su configuracion.", "P0001")));
        MockMvc mockMvc = MockMvcBuilders.standaloneSetup(
            new CortesController(new CortesServiceImpl(query, mock(JsonParserMiddleware.class)))
        ).build();

        mockMvc.perform(post("/pos/cortes/auth")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"usuario\":\"usuario\",\"pass\":\"clave\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.success").value(false))
            .andExpect(jsonPath("$.mensaje").value("Usuario o contraseña incorrecta"));
    }

    @Test
    void authRechazaCamposObligatoriosAusentes() throws Exception {
        CortesQuery query = mock(CortesQuery.class);
        MockMvc mockMvc = MockMvcBuilders.standaloneSetup(
            new CortesController(new CortesServiceImpl(query, mock(JsonParserMiddleware.class)))
        ).build();

        mockMvc.perform(post("/pos/cortes/auth")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"usuario\":\"usuario\"}"))
            .andExpect(status().isBadRequest());

        verifyNoInteractions(query);
    }
}
