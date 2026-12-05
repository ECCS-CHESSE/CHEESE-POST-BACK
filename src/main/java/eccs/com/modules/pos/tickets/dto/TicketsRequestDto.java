package eccs.com.modules.pos.tickets.dto;


import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class TicketsRequestDto {
    @NotNull
    private Integer id_eccs_sucursal;
}
