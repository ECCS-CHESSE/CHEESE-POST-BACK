package eccs.com.modules.pos.tickets.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.tickets.dto.TicketsRequestDto;

public interface TicketsService {
    ResponseDto<Object> getTickets(TicketsRequestDto request);
}
