package eccs.com.modules.jrxml.corteparcial.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.jrxml.corteparcial.dto.CorteParcialPdfRequestDto;
import eccs.com.modules.jrxml.corteparcial.dto.ImprimirCorteCerradoDto;

public interface CorteParcialPdfService {
    public ResponseDto<Object> corteParcialPdf(CorteParcialPdfRequestDto request);
    public ResponseDto<Object> corteCerradoPdf(ImprimirCorteCerradoDto request);
}
