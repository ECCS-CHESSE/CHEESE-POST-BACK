package eccs.com.modules.pos.pagos.controller;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.cancelaciones.controller.FolioController;
import eccs.com.modules.pos.cancelaciones.service.FolioService;
import eccs.com.modules.pos.pagos.dto.AuthNipDTO;
import eccs.com.modules.pos.pagos.service.PagosService;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.mockito.ArgumentCaptor.forClass;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class PagosControllerTest {

    @Test
    void nipSeAtiendeEnPagosYDelegaEnElServicioExistente() throws Exception {
        PagosService pagosService = mock(PagosService.class);
        ResponseDto<Object> response = new ResponseDto<>();
        response.setSuccess(true);
        response.setMensaje("Autenticado");
        when(pagosService.authNip(any(AuthNipDTO.class))).thenReturn(response);
        MockMvc mockMvc = MockMvcBuilders.standaloneSetup(
            new PagosController(pagosService),
            new FolioController(mock(FolioService.class))
        ).build();

        mockMvc.perform(post("/pos/nip")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"id\":1,\"nip\":\"1234\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.success").value(true))
            .andExpect(jsonPath("$.mensaje").value("Autenticado"));

        var request = forClass(AuthNipDTO.class);
        verify(pagosService).authNip(request.capture());
        assertEquals(1, request.getValue().getId());
        assertEquals("1234", request.getValue().getNip());

        mockMvc.perform(post("/pos/cancelaciones/nip")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"id\":1,\"nip\":\"1234\"}"))
            .andExpect(status().isNotFound());
    }
}
