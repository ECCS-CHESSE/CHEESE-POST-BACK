package eccs.com.modules.jrxml.ticket.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.jrxml.ticket.dto.TicketpdfRequestDto;

public interface TicketService {
   public ResponseDto<Object> TicketPdf(TicketpdfRequestDto request);

   public ResponseDto<Object> TicketCocinaPdf(TicketpdfRequestDto request);
}
