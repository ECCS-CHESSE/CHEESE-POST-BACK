package eccs.com.modules.jrxml.corteparcial.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.jrxml.corteparcial.dto.CorteParcialPdfRequestDto;

public interface CorteParcialPdfService {
    public ResponseDto<Object> corteParcialPdf(CorteParcialPdfRequestDto request);
}
