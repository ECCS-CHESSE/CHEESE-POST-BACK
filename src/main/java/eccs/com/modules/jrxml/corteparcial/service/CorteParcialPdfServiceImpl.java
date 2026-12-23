package eccs.com.modules.jrxml.corteparcial.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.services.ResponseService;
import eccs.com.modules.jrxml.corteparcial.dto.CorteParcialPdfRequestDto;
import eccs.com.modules.jrxml.corteparcial.dto.ImprimirCorteCerradoDto;
import eccs.com.modules.jrxml.corteparcial.query.CorteParcialPdfQuery;

import java.util.Base64;
import java.util.HashMap;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

@Slf4j
@Service("jrxmlCorteParcialService")
@RequiredArgsConstructor
public class CorteParcialPdfServiceImpl implements CorteParcialPdfService {

    private static final String TITULO = "ECCS - PDF - Corte Parcial";
    private static final String TITULO_CORTE_CERRADO = "ECCS - PDF - Corte Cerrado";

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
            parameters.put("id_corte", request.getId_corte());
            parameters.put("id_empleado", request.getId_empleado_genera());

            byte[] pdf = responseService.generatePdfFromJrxml(jrxml, parameters);

            Map<String, Object> data = new HashMap<>();
            String pdfBase64 = Base64.getEncoder().encodeToString(pdf);
            data.put("pdf", pdfBase64);
           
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
    @Override
    public ResponseDto<Object> corteCerradoPdf(ImprimirCorteCerradoDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        response.setTitulo(TITULO_CORTE_CERRADO);
        try {
            String resultado = corteParcialPdfQuery.getPdfCorteCerrado();
            if (resultado == null || resultado.isBlank()) {
                throw new IllegalStateException("La funcion de pdf no devolvio una respuesta");
            }

            JsonNode datos = objectMapper.readTree(resultado);
            if (!datos.path("success").asBoolean(false)) {
                response.setSuccess(false);
                response.setMensaje(datos.path("mensaje").asText("No se encontro el corte cerrado"));
                response.setResponse(null);
                return response;
            }

            String jrxml = datos.path("pdf").asText("");
            if (jrxml.isBlank()) {
                throw new IllegalStateException("El corte parcial no tiene JRXML");
            }

            Map<String, Object> parameters = new HashMap<>();
            parameters.put("id_corte", request.getId_corte());

            byte[] pdf = responseService.generatePdfFromJrxml(jrxml, parameters);

            Map<String, Object> data = new HashMap<>();
            String pdfBase64 = Base64.getEncoder().encodeToString(pdf);
            data.put("pdf", pdfBase64);
           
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
