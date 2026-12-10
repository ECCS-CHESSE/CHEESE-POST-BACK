package eccs.com.modules.pos.cancelaciones.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.time.LocalDate;

@Data
public class DataRequestDto {

    @NotNull
    private Integer id_eccs_sucursal;

    // Opcionales (formato yyyy-MM-dd). Si vienen null, no se filtra por fecha.
    private LocalDate fecha_inicio;

    private LocalDate fecha_fin;
}
