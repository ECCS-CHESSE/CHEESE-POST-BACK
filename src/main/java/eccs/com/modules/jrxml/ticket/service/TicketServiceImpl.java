package eccs.com.modules.jrxml.ticket.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.services.ResponseService;
import eccs.com.modules.jrxml.ticket.dto.TicketpdfRequestDto;
import eccs.com.modules.jrxml.ticket.query.TicketQuery;

import java.util.Base64;
import java.util.HashMap;
import java.util.Map;
import java.util.function.Supplier;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service("jrxmlTicketService")
@RequiredArgsConstructor
public class TicketServiceImpl implements TicketService {

    private static final String TITULO = "ECCS - PDF - Ticket";
    private static final String TITULO_COCINA = "ECCS - PDF - Ticket Cocina";

    private final TicketQuery ticketQuery;
    private final ObjectMapper objectMapper;
    private final ResponseService responseService;

    @Override
    public ResponseDto<Object> TicketPdf(TicketpdfRequestDto request) {
        return generarPdf(TITULO, "ticket", ticketQuery::getPdf, request);
    }

    @Override
    public ResponseDto<Object> TicketCocinaPdf(TicketpdfRequestDto request) {
        return generarPdf(TITULO_COCINA, "ticket de cocina", ticketQuery::getPdfCocina, request);
    }

    private ResponseDto<Object> generarPdf(String titulo, String nombre, Supplier<String> jrxmlProvider,
            TicketpdfRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        response.setTitulo(titulo);
        try {
            String resultado = jrxmlProvider.get();
            if (resultado == null || resultado.isBlank()) {
                throw new IllegalStateException("La funcion de pdf no devolvio una respuesta");
            }

            JsonNode datos = objectMapper.readTree(resultado);
            if (!datos.path("success").asBoolean(false)) {
                response.setSuccess(false);
                response.setMensaje(datos.path("mensaje").asText("No se encontro el " + nombre));
                response.setResponse(null);
                return response;
            }

            String jrxml = datos.path("pdf").asText("");
            if (jrxml.isBlank()) {
                throw new IllegalStateException("El " + nombre + " no tiene JRXML");
            }

            Map<String, Object> parameters = new HashMap<>();
            parameters.put("ID_VENTA", request.getId_venta());

            byte[] pdf = responseService.generatePdfFromJrxml(jrxml, parameters);

            Map<String, Object> data = new HashMap<>();
            data.put("pdf", Base64.getEncoder().encodeToString(pdf));

            response.setSuccess(true);
            response.setMensaje("PDF GENERADO DE MANERA EXITOSA");
            response.setResponse(data);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }
}
