package eccs.com.modules.jrxml.ticket.controller;

import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.jrxml.ticket.dto.TicketpdfRequestDto;
import eccs.com.modules.jrxml.ticket.service.TicketService;
import jakarta.validation.Valid;

@RestController("jrxmlTicketController")
@RequestMapping("/pdfticket")
public class TicketController {

    private final TicketService ticketService;

    public TicketController(@Qualifier("jrxmlTicketService") TicketService ticketService) {
        this.ticketService = ticketService;
    }

    @PostMapping("/factura")
    public ResponseEntity<ResponseDto<Object>> factura(@Valid @RequestBody TicketpdfRequestDto request) {
        return ResponseEntity.ok(ticketService.TicketPdf(request));
    }

    @PostMapping("/cocina")
    public ResponseEntity<ResponseDto<Object>> cocina(@Valid @RequestBody TicketpdfRequestDto request) {
        return ResponseEntity.ok(ticketService.TicketCocinaPdf(request));
    }

}
