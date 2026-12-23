package eccs.com.modules.jrxml.corteparcial.controller;

import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.jrxml.corteparcial.dto.CorteParcialPdfRequestDto;
import eccs.com.modules.jrxml.corteparcial.dto.ImprimirCorteCerradoDto;
import eccs.com.modules.jrxml.corteparcial.service.CorteParcialPdfService;
import jakarta.validation.Valid;

@RestController("jrxmlCorteParcialController")
@RequestMapping("/corte")
public class CorteParcialPdfController {

    private final CorteParcialPdfService corteParcialPdfService;

    public CorteParcialPdfController(@Qualifier("jrxmlCorteParcialService") CorteParcialPdfService corteParcialPdfService) {
        this.corteParcialPdfService = corteParcialPdfService;
    }

    @PostMapping("/corteparcial/resumen")
    public ResponseEntity<ResponseDto<Object>> corteParcial(@Valid @RequestBody CorteParcialPdfRequestDto request) {
        return ResponseEntity.ok(corteParcialPdfService.corteParcialPdf(request));
    }

    @PostMapping("/cortecerrado/resumen")
    public ResponseEntity<ResponseDto<Object>> corteCerrado(
            @Valid @RequestBody ImprimirCorteCerradoDto request) {
        return ResponseEntity.ok(corteParcialPdfService.corteCerradoPdf(request));
    }
}
