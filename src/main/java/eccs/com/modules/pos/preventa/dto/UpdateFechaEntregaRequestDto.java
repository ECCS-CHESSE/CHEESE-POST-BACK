package eccs.com.modules.pos.preventa.dto;

import jakarta.validation.constraints.NotNull;
import java.time.LocalDateTime;
import lombok.Data;

@Data
public class UpdateFechaEntregaRequestDto {
    @NotNull
    private Integer id;

    @NotNull
    private LocalDateTime fecha_entrega;
}
