package eccs.com.modules.jrxml.corteparcial.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.services.ResponseService;
import eccs.com.modules.jrxml.corteparcial.dto.CorteParcialPdfRequestDto;
import eccs.com.modules.jrxml.corteparcial.query.CorteParcialPdfQuery;

import java.util.Base64;
import java.util.HashMap;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service("jrxmlCorteParcialService")
@RequiredArgsConstructor
public class CorteParcialPdfServiceImpl implements CorteParcialPdfService {

    private static final String TITULO = "ECCS - PDF - Corte Parcial";

    private final CorteParcialPdfQuery corteParcialPdfQuery;
    private final ObjectMapper objectMapper;
    private final ResponseService responseService;

    @Override
    public ResponseDto<Object> corteParcialPdf(CorteParcialPdfRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        response.setTitulo(TITULO);
        try {
            String resultado = corteParcialPdfQuery.getPdf();
            if (resultado == null || resultado.isBlank()) {
                throw new IllegalStateException("La funcion de pdf no devolvio una respuesta");
            }

            JsonNode datos = objectMapper.readTree(resultado);
            if (!datos.path("success").asBoolean(false)) {
                response.setSuccess(false);
                response.setMensaje(datos.path("mensaje").asText("No se encontro el corte parcial"));
                response.setResponse(null);
                return response;
            }

            String jrxml = datos.path("pdf").asText("");
            if (jrxml.isBlank()) {
                throw new IllegalStateException("El corte parcial no tiene JRXML");
            }

            Map<String, Object> parameters = new HashMap<>();
            parameters.put("ID_CORTE", request.getId_corte());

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
