package eccs.com.modules.jrxml.ticket.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class TicketpdfRequestDto {

    @NotNull(message = "id_venta es requerido")
    private Integer id_venta;
}
